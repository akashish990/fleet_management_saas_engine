package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	pkgauth "fleet-management/pkg/auth"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"
)

// ============================================================
// EXPENSE HANDLER
// ============================================================

type ExpenseHandler struct{}

func NewExpenseHandler() *ExpenseHandler { return &ExpenseHandler{} }

func (h *ExpenseHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}

	query := db.Preload("Vehicle").Preload("Driver").Preload("Category").Preload("Vendor").
		Where("user_id = ?", userID)

	if vehicleID := c.Query("vehicle_id"); vehicleID != "" {
		query = query.Where("vehicle_id = ?", vehicleID)
	}
	if catID := c.Query("category_id"); catID != "" {
		query = query.Where("category_id = ?", catID)
	}
	if catName := c.Query("category_name"); catName != "" {
		query = query.Joins("JOIN expense_categories ec ON ec.id = expenses.category_id").
			Where("ec.name = ?", catName)
	}
	if dateFrom := c.Query("date_from"); dateFrom != "" {
		query = query.Where("expense_date >= ?", dateFrom)
	}
	if dateTo := c.Query("date_to"); dateTo != "" {
		query = query.Where("expense_date <= ?", dateTo)
	}

	var total int64
	query.Model(&models.Expense{}).Count(&total)

	var expenses []models.Expense
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("expense_date DESC").Find(&expenses)

	// Populate DocCount for each expense via a single subquery
	if len(expenses) > 0 {
		type docCount struct {
			ExpenseID uint  `gorm:"column:expense_id"`
			Count     int64 `gorm:"column:count"`
		}
		ids := make([]uint, len(expenses))
		for i, e := range expenses {
			ids[i] = e.ID
		}
		var counts []docCount
		db.Raw("SELECT expense_id, COUNT(*) as count FROM expense_documents WHERE expense_id IN ? GROUP BY expense_id", ids).Scan(&counts)
		countMap := make(map[uint]int64)
		for _, dc := range counts {
			countMap[dc.ExpenseID] = dc.Count
		}
		for i := range expenses {
			expenses[i].DocCount = countMap[expenses[i].ID]
		}
	}

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data: expenses, Total: total, Page: page, PageSize: pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *ExpenseHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var expense models.Expense
	if err := c.ShouldBindJSON(&expense); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	expense.UserID = userID
	db := database.GetDB()
	if err := db.Create(&expense).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create expense"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(expense))
}

func (h *ExpenseHandler) Update(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var expense models.Expense
	if err := db.Where("id = ? AND user_id = ?", id, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Expense not found"))
		return
	}

	if err := c.ShouldBindJSON(&expense); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}
	if err := db.Save(&expense).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update expense"))
		return
	}
	c.JSON(http.StatusOK, models.SuccessResponse(expense))
}

func (h *ExpenseHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	db.Where("id = ? AND user_id = ?", id, userID).Delete(&models.Expense{})
	c.JSON(http.StatusOK, models.MessageResponse("Expense deleted"))
}

func (h *ExpenseHandler) GetCategories(c *gin.Context) {
	db := database.GetDB()
	var cats []models.ExpenseCategory
	db.Where("is_active = ?", true).Find(&cats)
	c.JSON(http.StatusOK, models.SuccessResponse(cats))
}

func (h *ExpenseHandler) GetSummary(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	rangeParam := c.DefaultQuery("range", "30d")

	var groupFmt, labelFmt string
	var since time.Time
	now := time.Now().UTC()

	switch rangeParam {
	case "7d":
		since = now.AddDate(0, 0, -7)
		groupFmt = "YYYY-MM-DD"
		labelFmt = "DD Mon"
	case "3m":
		since = now.AddDate(0, -3, 0)
		groupFmt = "YYYY-MM-DD"
		labelFmt = "DD Mon"
	case "6m":
		since = now.AddDate(0, -6, 0)
		groupFmt = "YYYY-MM"
		labelFmt = "Mon YYYY"
	case "1y":
		since = now.AddDate(-1, 0, 0)
		groupFmt = "YYYY-MM"
		labelFmt = "Mon YYYY"
	default: // 30d
		since = now.AddDate(0, 0, -30)
		groupFmt = "YYYY-MM-DD"
		labelFmt = "DD Mon"
	}

	type SeriesPoint struct {
		Period string  `gorm:"column:period" json:"period"`
		Label  string  `gorm:"column:label" json:"label"`
		Total  float64 `gorm:"column:total" json:"total"`
	}
	var series []SeriesPoint
	db.Raw(`SELECT TO_CHAR(expense_date, ?) as period,
				TO_CHAR(expense_date, ?) as label,
				SUM(amount) as total
			FROM expenses
			WHERE user_id = ? AND expense_date >= ?
			GROUP BY period, label ORDER BY period`,
		groupFmt, labelFmt, userID, since).Scan(&series)

	type TotalRow struct {
		Total float64 `gorm:"column:total"`
		Count int64   `gorm:"column:count"`
	}
	var totals TotalRow
	db.Raw(`SELECT COALESCE(SUM(amount),0) as total, COUNT(*) as count
		FROM expenses WHERE user_id = ? AND expense_date >= ?`,
		userID, since).Scan(&totals)

	type TypeBreakdown struct {
		ExpenseType string  `gorm:"column:expense_type" json:"expense_type"`
		Total       float64 `gorm:"column:total" json:"total"`
	}
	var byType []TypeBreakdown
	db.Raw(`SELECT COALESCE(NULLIF(expense_type,''), 'Others') as expense_type, SUM(amount) as total
		FROM expenses WHERE user_id = ? AND expense_date >= ?
		GROUP BY expense_type ORDER BY total DESC`,
		userID, since).Scan(&byType)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"total_amount": totals.Total,
		"count":        totals.Count,
		"series":       series,
		"by_type":      byType,
		"range":        rangeParam,
	}))
}

func (h *ExpenseHandler) GetDocuments(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var expense models.Expense
	if err := db.Where("id = ? AND user_id = ?", id, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Expense not found"))
		return
	}

	var docs []models.ExpenseDocument
	db.Where("expense_id = ?", expense.ID).Order("uploaded_at DESC").Find(&docs)
	c.JSON(http.StatusOK, models.SuccessResponse(docs))
}

func (h *ExpenseHandler) UploadDocument(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var expense models.Expense
	if err := db.Where("id = ? AND user_id = ?", id, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Expense not found"))
		return
	}

	file, header, err := c.Request.FormFile("file")
	if err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("No file provided"))
		return
	}
	defer file.Close()

	ext := strings.ToLower(filepath.Ext(header.Filename))
	if !isAllowedExpenseFileType(ext) {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Only PDF, JPG, PNG, GIF, WebP, and HEIC files are allowed"))
		return
	}
	if header.Size > 20<<20 {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("File too large (max 20 MB)"))
		return
	}

	fileData, err := io.ReadAll(file)
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to read file"))
		return
	}

	doc := models.ExpenseDocument{
		ExpenseID:  expense.ID,
		FileName:   header.Filename,
		FilePath:   "",
		FileSize:   header.Size,
		FileData:   fileData,
		UploadedAt: time.Now().UTC(),
	}
	if err := db.Create(&doc).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to save document"))
		return
	}
	c.JSON(http.StatusCreated, models.SuccessResponse(doc))
}

func (h *ExpenseHandler) DeleteDocument(c *gin.Context) {
	docID := c.Param("doc_id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var doc models.ExpenseDocument
	if err := db.Where("id = ?", docID).First(&doc).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Document not found"))
		return
	}

	var expense models.Expense
	if err := db.Where("id = ? AND user_id = ?", doc.ExpenseID, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusForbidden, models.ErrorResponse("Access denied"))
		return
	}

	if doc.FilePath != "" {
		os.Remove(strings.TrimPrefix(doc.FilePath, "/"))
	}
	db.Delete(&doc)
	c.JSON(http.StatusOK, models.MessageResponse("Document deleted"))
}

func (h *ExpenseHandler) ViewDocument(c *gin.Context) {
	docID := c.Param("doc_id")
	db := database.GetDB()

	// Support token via query param so the browser can open the URL directly
	// (avoids blob URL issues). Fall back to the context user set by AuthMiddleware.
	userID := middleware.GetUserID(c)
	if userID == 0 {
		if tokenStr := c.Query("token"); tokenStr != "" {
			if claims, err := pkgauth.ValidateToken(tokenStr); err == nil {
				userID = claims.UserID
			}
		}
		if userID == 0 {
			c.JSON(http.StatusUnauthorized, models.ErrorResponse("Unauthorized"))
			return
		}
	}

	var doc models.ExpenseDocument
	if err := db.Where("id = ?", docID).First(&doc).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Document not found"))
		return
	}

	var expense models.Expense
	if err := db.Where("id = ? AND user_id = ?", doc.ExpenseID, userID).First(&expense).Error; err != nil {
		c.JSON(http.StatusForbidden, models.ErrorResponse("Access denied"))
		return
	}

	// Decide inline vs attachment
	disposition := "inline"
	if c.Query("download") == "1" {
		disposition = "attachment"
	}

	if len(doc.FileData) > 0 {
		mimeType := mimeTypeForFileExt(strings.ToLower(filepath.Ext(doc.FileName)))
		log.Printf("[ViewDocument] doc %s: serving %d bytes from DB mime=%s", docID, len(doc.FileData), mimeType)
		c.Header("Content-Disposition", fmt.Sprintf(`%s; filename="%s"`, disposition, doc.FileName))
		c.Header("Content-Length", fmt.Sprintf("%d", len(doc.FileData)))
		c.Data(http.StatusOK, mimeType, doc.FileData)
		return
	}

	// Fallback: serve from disk (documents uploaded before DB storage was enabled)
	if doc.FilePath == "" {
		c.JSON(http.StatusNotFound, models.ErrorResponse("No file data found — please re-upload this document"))
		return
	}
	relPath := filepath.FromSlash(strings.TrimPrefix(doc.FilePath, "/"))
	absPath, err := filepath.Abs(relPath)
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Path error"))
		return
	}
	data, err := os.ReadFile(absPath)
	if err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("File not found on disk — please re-upload this document"))
		return
	}
	mimeType := mimeTypeForFileExt(strings.ToLower(filepath.Ext(doc.FileName)))
	c.Header("Content-Disposition", fmt.Sprintf(`%s; filename="%s"`, disposition, doc.FileName))
	c.Data(http.StatusOK, mimeType, data)
}

// isAllowedExpenseFileType returns true for PDF and common image extensions.
func isAllowedExpenseFileType(ext string) bool {
	switch ext {
	case ".pdf", ".jpg", ".jpeg", ".png", ".gif", ".webp", ".heic", ".heif", ".bmp", ".tiff":
		return true
	}
	return false
}

// mimeTypeForFileExt maps a lowercase file extension to its MIME type.
func mimeTypeForFileExt(ext string) string {
	switch ext {
	case ".pdf":
		return "application/pdf"
	case ".jpg", ".jpeg":
		return "image/jpeg"
	case ".png":
		return "image/png"
	case ".gif":
		return "image/gif"
	case ".webp":
		return "image/webp"
	case ".heic", ".heif":
		return "image/heif"
	case ".bmp":
		return "image/bmp"
	case ".tiff":
		return "image/tiff"
	default:
		return "application/octet-stream"
	}
}

// ============================================================
// DOCUMENT HANDLER
// ============================================================

type DocumentHandler struct{}

func NewDocumentHandler() *DocumentHandler { return &DocumentHandler{} }

func (h *DocumentHandler) List(c *gin.Context) {
	db := database.GetDB()
	entityType := c.Query("entity_type")
	entityID := c.Query("entity_id")

	query := db.Where("is_active = ?", true)
	if entityType != "" {
		query = query.Where("entity_type = ?", entityType)
	}
	if entityID != "" {
		query = query.Where("entity_id = ?", entityID)
	}

	var docs []models.Document
	query.Order("created_at DESC").Find(&docs)
	c.JSON(http.StatusOK, models.SuccessResponse(docs))
}

func (h *DocumentHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var doc models.Document
	if err := c.ShouldBindJSON(&doc); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	doc.UserID = userID
	db := database.GetDB()
	if err := db.Create(&doc).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create document"))
		return
	}
	c.JSON(http.StatusCreated, models.SuccessResponse(doc))
}

func (h *DocumentHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()
	db.Where("id = ?", id).Delete(&models.Document{})
	c.JSON(http.StatusOK, models.MessageResponse("Document deleted"))
}

func (h *DocumentHandler) GetExpiring(c *gin.Context) {
	db := database.GetDB()
	var docs []models.Document
	db.Where("expiry_date <= CURRENT_DATE + INTERVAL '30 days' AND expiry_date >= CURRENT_DATE AND is_active = ?", true).
		Order("expiry_date ASC").Find(&docs)
	c.JSON(http.StatusOK, models.SuccessResponse(docs))
}

// ============================================================
// VENDOR HANDLER
// ============================================================

type VendorHandler struct{}

func NewVendorHandler() *VendorHandler { return &VendorHandler{} }

func (h *VendorHandler) List(c *gin.Context) {
	db := database.GetDB()
	query := db.Where("is_active = ?", true)

	if vType := c.Query("type"); vType != "" {
		query = query.Where("vendor_type = ?", vType)
	}
	if search := c.Query("search"); search != "" {
		query = query.Where("name LIKE ?", "%"+search+"%")
	}

	var vendors []models.Vendor
	query.Order("name ASC").Find(&vendors)
	c.JSON(http.StatusOK, models.SuccessResponse(vendors))
}

func (h *VendorHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var vendor models.Vendor
	if err := c.ShouldBindJSON(&vendor); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	vendor.CreatedBy = &userID
	db := database.GetDB()
	if err := db.Create(&vendor).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create vendor"))
		return
	}
	c.JSON(http.StatusCreated, models.SuccessResponse(vendor))
}

func (h *VendorHandler) Update(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var vendor models.Vendor
	if err := db.Where("id = ?", id).First(&vendor).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vendor not found"))
		return
	}

	if err := c.ShouldBindJSON(&vendor); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}
	if err := db.Save(&vendor).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update vendor"))
		return
	}
	c.JSON(http.StatusOK, models.SuccessResponse(vendor))
}

func (h *VendorHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()
	db.Model(&models.Vendor{}).Where("id = ?", id).Update("is_active", false)
	c.JSON(http.StatusOK, models.MessageResponse("Vendor deactivated"))
}

// ============================================================
// SUPPORT HANDLER
// ============================================================

type SupportHandler struct{}

func NewSupportHandler() *SupportHandler { return &SupportHandler{} }

func (h *SupportHandler) ListTickets(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Preload("User")

	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if status := c.Query("status"); status != "" {
		query = query.Where("status = ?", status)
	}

	var tickets []models.SupportTicket
	query.Order("created_at DESC").Find(&tickets)
	c.JSON(http.StatusOK, models.SuccessResponse(tickets))
}

func (h *SupportHandler) CreateTicket(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var ticket models.SupportTicket
	if err := c.ShouldBindJSON(&ticket); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	ticket.UUID = uuid.New().String()
	ticket.UserID = userID
	ticket.Status = "open"

	db := database.GetDB()
	if err := db.Create(&ticket).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create ticket"))
		return
	}
	c.JSON(http.StatusCreated, models.SuccessResponse(ticket))
}

func (h *SupportHandler) GetTicket(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var ticket models.SupportTicket
	if err := db.Preload("User").Preload("Replies.User").Where("id = ?", id).First(&ticket).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Ticket not found"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(ticket))
}

func (h *SupportHandler) UpdateTicketStatus(c *gin.Context) {
	id := c.Param("id")

	var req struct {
		Status string `json:"status" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	updates := map[string]interface{}{"status": req.Status}
	if req.Status == "resolved" {
		now := time.Now().UTC()
		updates["resolved_at"] = now
	}

	db.Model(&models.SupportTicket{}).Where("id = ?", id).Updates(updates)
	c.JSON(http.StatusOK, models.MessageResponse("Ticket updated"))
}

func (h *SupportHandler) AddReply(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	var reply models.SupportTicketReply
	if err := c.ShouldBindJSON(&reply); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	reply.TicketID = uintFromString(id)
	reply.UserID = userID

	db := database.GetDB()
	if err := db.Create(&reply).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to add reply"))
		return
	}
	c.JSON(http.StatusCreated, models.SuccessResponse(reply))
}

// ============================================================
// SUBSCRIPTION HANDLER
// ============================================================

type SubscriptionHandler struct{}

func NewSubscriptionHandler() *SubscriptionHandler { return &SubscriptionHandler{} }

func (h *SubscriptionHandler) ListPlans(c *gin.Context) {
	db := database.GetDB()
	var plans []models.SubscriptionPlan
	db.Order("price_monthly ASC").Find(&plans)

	if len(plans) == 0 {
		seedPlans := []models.SubscriptionPlan{
			{Name: "Starter", Description: "Perfect for small fleets", PriceMonthly: 29.99, PriceYearly: 299.99, MaxVehicles: 5, MaxUsers: 2, MaxDrivers: 10, Features: models.JSON(`["live_tracking","basic_reports","alerts","geofence"]`), IsActive: true},
			{Name: "Professional", Description: "For growing businesses", PriceMonthly: 99.99, PriceYearly: 999.99, MaxVehicles: 25, MaxUsers: 10, MaxDrivers: 50, Features: models.JSON(`["live_tracking","advanced_reports","alerts","geofence","ai_insights","maintenance","expenses"]`), IsActive: true},
			{Name: "Enterprise", Description: "Full-featured fleet management", PriceMonthly: 299.99, PriceYearly: 2999.99, MaxVehicles: 100, MaxUsers: 50, MaxDrivers: 200, Features: models.JSON(`["live_tracking","advanced_reports","alerts","geofence","ai_insights","maintenance","expenses","api_access","white_label","dedicated_support"]`), IsActive: true},
			{Name: "Unlimited", Description: "No limits", PriceMonthly: 599.99, PriceYearly: 5999.99, MaxVehicles: -1, MaxUsers: -1, MaxDrivers: -1, Features: models.JSON(`["everything"]`), IsActive: true},
		}
		db.Create(&seedPlans)
		plans = seedPlans
	}

	c.JSON(http.StatusOK, models.SuccessResponse(plans))
}

// GetCurrent returns the user's active or trial subscription
func (h *SubscriptionHandler) GetCurrent(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var sub models.UserSubscription
	if err := db.Preload("Plan").Preload("AssignedByUser").
		Where("user_id = ? AND status IN ('active','trial')", userID).
		Order("created_at DESC").First(&sub).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("No active subscription"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(sub))
}

// GetMyPayments returns all payment requests submitted by the current user
func (h *SubscriptionHandler) GetMyPayments(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var payments []models.SubscriptionPayment
	db.Preload("Plan").Preload("ConfirmedByUser").
		Where("user_id = ?", userID).
		Order("created_at DESC").Find(&payments)

	c.JSON(http.StatusOK, models.SuccessResponse(payments))
}

// RequestPayment — user submits a bank-transfer payment request for a plan.
// Creates a SubscriptionPayment with status=pending.
// Admin must confirm it before the subscription is activated.
func (h *SubscriptionHandler) RequestPayment(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var req struct {
		PlanID        uint   `json:"plan_id" binding:"required"`
		BillingCycle  string `json:"billing_cycle"`
		TransactionID string `json:"transaction_id" binding:"required"`
		PaymentMethod string `json:"payment_method"`
		PaymentDate   string `json:"payment_date"`
		Notes         string `json:"notes"`
		ReceiptURL    string `json:"receipt_url"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if req.BillingCycle == "" {
		req.BillingCycle = "monthly"
	}
	if req.PaymentMethod == "" {
		req.PaymentMethod = "bank_transfer"
	}

	db := database.GetDB()

	var plan models.SubscriptionPlan
	if err := db.Where("id = ? AND is_active = ?", req.PlanID, true).First(&plan).Error; err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Invalid or inactive plan"))
		return
	}

	// Block if user already has a pending payment for this plan
	var existing models.SubscriptionPayment
	if err := db.Where("user_id = ? AND plan_id = ? AND status = 'pending'", userID, req.PlanID).
		First(&existing).Error; err == nil {
		c.JSON(http.StatusConflict, models.ErrorResponse("You already have a pending payment request for this plan. Please wait for admin review."))
		return
	}

	amount := plan.PriceMonthly
	if req.BillingCycle == "yearly" {
		amount = plan.PriceYearly
	}

	var paymentDate *time.Time
	if req.PaymentDate != "" {
		if pd, err := time.Parse("2006-01-02", req.PaymentDate); err == nil {
			paymentDate = &pd
		}
	}

	// Use raw SQL INSERT so status='pending' is always stored explicitly
	now := time.Now().UTC()
	if err := db.Exec(
		`INSERT INTO subscription_payments (user_id, plan_id, amount, currency, billing_cycle, payment_method, transaction_id, receipt_url, notes, status, payment_date, created_at, updated_at)
		 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?, ?)`,
		userID, req.PlanID, amount, plan.Currency, req.BillingCycle, req.PaymentMethod,
		req.TransactionID, req.ReceiptURL, req.Notes, paymentDate, now, now,
	).Error; err != nil {
		fmt.Printf("[ERROR] RequestPayment insert failed: %v\n", err)
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to submit payment request: "+err.Error()))
		return
	}

	// Load the newly created payment with plan info
	payment := models.SubscriptionPayment{}
	db.Preload("Plan").Where("user_id = ? AND transaction_id = ?", userID, req.TransactionID).
		Order("created_at DESC").First(&payment)
	c.JSON(http.StatusCreated, models.SuccessResponse(payment))
}

// ── ADMIN ENDPOINTS ──────────────────────────────────────────────────────────

// AdminListPayments — admin views all payment requests (filter by status)
func (h *SubscriptionHandler) AdminListPayments(c *gin.Context) {
	db := database.GetDB()
	status := c.Query("status") // pending | confirmed | rejected | "" (all)

	q := db.Preload("User").Preload("Plan").Order("created_at DESC")
	if status != "" {
		q = q.Where("status = ?", status)
	}

	var payments []models.SubscriptionPayment
	if err := q.Find(&payments).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to fetch payments: "+err.Error()))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(payments))
}

// AdminConfirmPayment — confirms a pending payment and activates the subscription
func (h *SubscriptionHandler) AdminConfirmPayment(c *gin.Context) {
	paymentID := c.Param("id")
	adminID := middleware.GetUserID(c)

	var req struct {
		Notes string `json:"notes"`
	}
	c.ShouldBindJSON(&req)

	db := database.GetDB()

	var payment models.SubscriptionPayment
	if err := db.Preload("Plan").Where("id = ?", paymentID).First(&payment).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Payment not found"))
		return
	}
	if payment.Status != "pending" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Payment is not in pending status"))
		return
	}

	now := time.Now().UTC()

	// Cancel any existing active subscription for this user
	db.Model(&models.UserSubscription{}).
		Where("user_id = ? AND status = 'active'", payment.UserID).
		Update("status", "cancelled")

	// Compute dates
	var endDate time.Time
	if payment.BillingCycle == "yearly" {
		endDate = now.AddDate(1, 0, 0)
	} else {
		endDate = now.AddDate(0, 1, 0)
	}

	licenseKey := generateLicenseKey(payment.UserID, payment.PlanID)

	sub := models.UserSubscription{
		UserID:           payment.UserID,
		PlanID:           payment.PlanID,
		BillingCycle:     payment.BillingCycle,
		StartDate:        now,
		EndDate:          &endDate,
		Status:           "active",
		PaymentMethod:    payment.PaymentMethod,
		LastBilledAt:     &now,
		NextBillingAt:    &endDate,
		AmountPaid:       payment.Amount,
		Notes:            req.Notes,
		LicenseKey:       licenseKey,
		LicenseExpiresAt: &endDate,
		PaymentID:        &payment.ID,
		IsTestMode:       false,
	}

	if err := db.Create(&sub).Error; err != nil {
		fmt.Printf("[ERROR] AdminConfirmPayment db.Create(sub) failed: %v\n", err)
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create subscription: "+err.Error()))
		return
	}

	// Update payment status to confirmed
	if err := db.Exec(
		`UPDATE subscription_payments SET status='confirmed', confirmed_by=?, confirmed_at=?, updated_at=? WHERE id=?`,
		adminID, now, now, payment.ID,
	).Error; err != nil {
		fmt.Printf("[ERROR] AdminConfirmPayment: failed to update payment status: %v\n", err)
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Subscription created but failed to update payment status: "+err.Error()))
		return
	}

	db.Preload("Plan").Preload("AssignedByUser").First(&sub, sub.ID)
	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"message":      "Payment confirmed and subscription activated",
		"subscription": sub,
	}))
}

// AdminRejectPayment — rejects a pending payment with a reason
func (h *SubscriptionHandler) AdminRejectPayment(c *gin.Context) {
	paymentID := c.Param("id")
	adminID := middleware.GetUserID(c)

	var req struct {
		Reason string `json:"reason" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Rejection reason is required"))
		return
	}

	db := database.GetDB()

	var payment models.SubscriptionPayment
	if err := db.Where("id = ?", paymentID).First(&payment).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Payment not found"))
		return
	}
	if payment.Status != "pending" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Payment is not in pending status"))
		return
	}

	now := time.Now().UTC()
	if err := db.Exec(
		`UPDATE subscription_payments SET status='rejected', confirmed_by=?, confirmed_at=?, rejection_reason=?, updated_at=? WHERE id=?`,
		adminID, now, req.Reason, now, payment.ID,
	).Error; err != nil {
		fmt.Printf("[ERROR] AdminRejectPayment: failed to update payment status: %v\n", err)
	}

	c.JSON(http.StatusOK, models.MessageResponse("Payment rejected"))
}

// AdminDirectAssign — admin bypasses payment and directly activates a subscription.
// Used in local/testing environments where no real payment is needed.
func (h *SubscriptionHandler) AdminDirectAssign(c *gin.Context) {
	adminID := middleware.GetUserID(c)

	var req struct {
		UserID       uint   `json:"user_id" binding:"required"`
		PlanID       uint   `json:"plan_id" binding:"required"`
		BillingCycle string `json:"billing_cycle"`
		Notes        string `json:"notes"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if req.BillingCycle == "" {
		req.BillingCycle = "monthly"
	}

	db := database.GetDB()

	var plan models.SubscriptionPlan
	if err := db.Where("id = ? AND is_active = ?", req.PlanID, true).First(&plan).Error; err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Invalid or inactive plan"))
		return
	}

	// Verify user exists
	var user models.User
	if err := db.Where("id = ?", req.UserID).First(&user).Error; err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("User not found"))
		return
	}

	now := time.Now().UTC()
	var endDate time.Time
	if req.BillingCycle == "yearly" {
		endDate = now.AddDate(1, 0, 0)
	} else {
		endDate = now.AddDate(0, 1, 0)
	}

	amount := plan.PriceMonthly
	if req.BillingCycle == "yearly" {
		amount = plan.PriceYearly
	}

	// Cancel any existing active subscription
	db.Model(&models.UserSubscription{}).
		Where("user_id = ? AND status = 'active'", req.UserID).
		Update("status", "cancelled")

	licenseKey := generateLicenseKey(req.UserID, req.PlanID)

	sub := models.UserSubscription{
		UserID:           req.UserID,
		PlanID:           req.PlanID,
		BillingCycle:     req.BillingCycle,
		StartDate:        now,
		EndDate:          &endDate,
		Status:           "active",
		PaymentMethod:    "direct_assign",
		LastBilledAt:     &now,
		NextBillingAt:    &endDate,
		AmountPaid:       amount,
		Notes:            req.Notes,
		LicenseKey:       licenseKey,
		LicenseExpiresAt: &endDate,
		AssignedBy:       &adminID,
		IsTestMode:       true,
	}

	if err := db.Create(&sub).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to assign subscription"))
		return
	}

	db.Preload("Plan").Preload("AssignedByUser").First(&sub, sub.ID)
	c.JSON(http.StatusCreated, models.SuccessResponse(gin.H{
		"message":      "Subscription assigned directly (test mode)",
		"subscription": sub,
	}))
}

// AdminListSubscriptions — admin views all subscriptions across all users
func (h *SubscriptionHandler) AdminListSubscriptions(c *gin.Context) {
	db := database.GetDB()
	status := c.Query("status")

	q := db.Model(&models.UserSubscription{}).Preload("User").Preload("Plan").Order("created_at DESC")
	if status != "" {
		q = q.Where("status = ?", status)
	}

	var subs []models.UserSubscription
	if err := q.Find(&subs).Error; err != nil {
		fmt.Printf("[ERROR] AdminListSubscriptions: %v\n", err)
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to fetch subscriptions: "+err.Error()))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(subs))
}

// generateLicenseKey produces a formatted license key for a subscription
func generateLicenseKey(userID, planID uint) string {
	raw := uuid.New().String()
	// Format: FIQ-XXXX-XXXX-XXXX (FleetIQ license)
	return fmt.Sprintf("FIQ-%s-%d%d", strings.ToUpper(raw[:8]), userID, planID)
}

// ============================================================
// USER MANAGEMENT HANDLER (Admin)
// ============================================================

type UserHandler struct{}

func NewUserHandler() *UserHandler { return &UserHandler{} }

func (h *UserHandler) List(c *gin.Context) {
	db := database.GetDB()
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}

	query := db.Preload("Role").Where("deleted_at IS NULL")

	if search := c.Query("search"); search != "" {
		query = query.Where("email LIKE ? OR first_name LIKE ? OR last_name LIKE ?",
			"%"+search+"%", "%"+search+"%", "%"+search+"%")
	}
	if isActive := c.Query("is_active"); isActive != "" {
		query = query.Where("is_active = ?", isActive == "true")
	}

	var total int64
	query.Model(&models.User{}).Count(&total)

	var users []models.User
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("created_at DESC").Find(&users)

	for i := range users {
		users[i].PasswordHash = ""
	}

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data: users, Total: total, Page: page, PageSize: pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *UserHandler) Get(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var user models.User
	if err := db.Preload("Role").Where("id = ? AND deleted_at IS NULL", id).First(&user).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("User not found"))
		return
	}

	user.PasswordHash = ""
	c.JSON(http.StatusOK, models.SuccessResponse(user))
}

func (h *UserHandler) Update(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var user models.User
	if err := db.Where("id = ?", id).First(&user).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("User not found"))
		return
	}

	var req struct {
		FirstName string `json:"first_name"`
		LastName  string `json:"last_name"`
		Phone     string `json:"phone"`
		Country   string `json:"country"`
		Timezone  string `json:"timezone"`
		RoleID    *uint  `json:"role_id"`
		IsActive  *bool  `json:"is_active"`
		IsAdmin   *bool  `json:"is_admin"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	updates := map[string]interface{}{
		"first_name": req.FirstName,
		"last_name":  req.LastName,
		"phone":      req.Phone,
		"country":    req.Country,
	}
	if req.Timezone != "" {
		updates["timezone"] = req.Timezone
	}
	if req.RoleID != nil {
		updates["role_id"] = req.RoleID
	}
	if req.IsActive != nil {
		updates["is_active"] = req.IsActive
	}
	if req.IsAdmin != nil {
		updates["is_admin"] = req.IsAdmin
	}

	db.Model(&user).Updates(updates)
	c.JSON(http.StatusOK, models.MessageResponse("User updated"))
}

func (h *UserHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()
	db.Where("id = ?", id).Delete(&models.User{})
	c.JSON(http.StatusOK, models.MessageResponse("User deleted"))
}

func (h *UserHandler) ResetPassword(c *gin.Context) {
	id := c.Param("id")

	var req struct {
		NewPassword string `json:"new_password" binding:"required,min=8"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	hash, _ := bcrypt.GenerateFromPassword([]byte(req.NewPassword), bcrypt.DefaultCost)
	db := database.GetDB()
	db.Model(&models.User{}).Where("id = ?", id).Update("password_hash", string(hash))

	c.JSON(http.StatusOK, models.MessageResponse("Password reset successfully"))
}

func (h *UserHandler) ToggleStatus(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var user models.User
	db.Where("id = ?", id).First(&user)
	db.Model(&user).Update("is_active", !user.IsActive)

	status := "activated"
	if !user.IsActive {
		status = "deactivated"
	}
	c.JSON(http.StatusOK, models.MessageResponse("User "+status))
}

// ============================================================
// ROLES HANDLER
// ============================================================

type RoleHandler struct{}

func NewRoleHandler() *RoleHandler { return &RoleHandler{} }

func (h *RoleHandler) List(c *gin.Context) {
	db := database.GetDB()
	var roles []models.Role
	db.Find(&roles)
	c.JSON(http.StatusOK, models.SuccessResponse(roles))
}

func (h *RoleHandler) Create(c *gin.Context) {
	var role models.Role
	if err := c.ShouldBindJSON(&role); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	if err := db.Create(&role).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create role"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(role))
}

func (h *RoleHandler) Update(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var role models.Role
	if err := db.Where("id = ?", id).First(&role).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Role not found"))
		return
	}

	if err := c.ShouldBindJSON(&role); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}
	if err := db.Save(&role).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update role"))
		return
	}
	c.JSON(http.StatusOK, models.SuccessResponse(role))
}

// ============================================================
// AI INSIGHTS HANDLER
// ============================================================

type AIHandler struct{}

func NewAIHandler() *AIHandler { return &AIHandler{} }

func (h *AIHandler) GetInsights(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var insights []models.AIInsight
	db.Preload("Vehicle").Preload("Driver").
		Where("(user_id = ? OR user_id IS NULL) AND is_dismissed = ?", userID, false).
		Where("(expires_at IS NULL OR expires_at > NOW())").
		Order("created_at DESC").Limit(20).Find(&insights)

	c.JSON(http.StatusOK, models.SuccessResponse(insights))
}

func (h *AIHandler) DismissInsight(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()
	db.Model(&models.AIInsight{}).Where("id = ?", id).Update("is_dismissed", true)
	c.JSON(http.StatusOK, models.MessageResponse("Insight dismissed"))
}

func (h *AIHandler) GenerateInsights(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	// Auto-generate basic rule-based insights
	var insights []models.AIInsight

	// Check for vehicles with no recent activity
	type InactiveVehicle struct {
		ID   uint
		Name string
	}
	var inactiveVehicles []InactiveVehicle
	db.Raw(`SELECT v.id, v.name FROM vehicles v
		LEFT JOIN vehicle_last_positions vlp ON vlp.vehicle_id = v.id
		WHERE v.user_id = ? AND v.deleted_at IS NULL AND v.status = 'active'
		AND (vlp.updated_at IS NULL OR vlp.updated_at < CURRENT_TIMESTAMP - INTERVAL '24 hours')
		LIMIT 5`, userID).Scan(&inactiveVehicles)

	for _, v := range inactiveVehicles {
		vehicleID := v.ID
		insights = append(insights, models.AIInsight{
			UserID:         &userID,
			VehicleID:      &vehicleID,
			InsightType:    "vehicle_inactive",
			Title:          "Vehicle " + v.Name + " has been inactive",
			Description:    v.Name + " has not reported any GPS data in the last 24 hours.",
			Severity:       "warning",
			Recommendation: "Check device connectivity or vehicle status.",
		})
	}

	// Check for upcoming maintenance
	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)

	type UpcomingMaint struct {
		VehicleID   uint
		VehicleName string
		Title       string
		NextDue     string
	}
	var upcomingMaint []UpcomingMaint
	if len(vehicleIDs) > 0 {
		db.Raw(`SELECT ms.vehicle_id, v.name as vehicle_name, ms.title, ms.next_due_date as next_due
			FROM maintenance_schedules ms
			JOIN vehicles v ON v.id = ms.vehicle_id
			WHERE ms.vehicle_id IN ? AND ms.is_active = ?
			AND ms.next_due_date <= CURRENT_DATE + INTERVAL '7 days'
			LIMIT 5`, vehicleIDs, true).Scan(&upcomingMaint)
	}

	for _, m := range upcomingMaint {
		vehicleID := m.VehicleID
		insights = append(insights, models.AIInsight{
			UserID:         &userID,
			VehicleID:      &vehicleID,
			InsightType:    "maintenance_due",
			Title:          "Maintenance Due: " + m.Title,
			Description:    m.VehicleName + " requires " + m.Title + " by " + m.NextDue,
			Severity:       "warning",
			Recommendation: "Schedule maintenance appointment as soon as possible.",
		})
	}

	// Store new insights
	if len(insights) > 0 {
		db.CreateInBatches(&insights, 10)
	}

	// Return all active insights
	var allInsights []models.AIInsight
	db.Preload("Vehicle").Where("user_id = ? AND is_dismissed = ?", userID, false).
		Order("created_at DESC").Limit(20).Find(&allInsights)

	c.JSON(http.StatusOK, models.SuccessResponse(allInsights))
}

// ============================================================
// DEVICE HANDLER
// ============================================================

type DeviceHandler struct{}

func NewDeviceHandler() *DeviceHandler { return &DeviceHandler{} }

func (h *DeviceHandler) List(c *gin.Context) {
	db := database.GetDB()
	var devices []models.Device
	db.Preload("AssignedUser").Where("is_active = ?", true).Find(&devices)
	c.JSON(http.StatusOK, models.SuccessResponse(devices))
}

func (h *DeviceHandler) Create(c *gin.Context) {
	var device models.Device
	if err := c.ShouldBindJSON(&device); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	if err := db.Create(&device).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to register device"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(device))
}

func (h *DeviceHandler) Update(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var device models.Device
	if err := db.Where("id = ?", id).First(&device).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Device not found"))
		return
	}

	if err := c.ShouldBindJSON(&device); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}
	if err := db.Save(&device).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update device"))
		return
	}
	c.JSON(http.StatusOK, models.SuccessResponse(device))
}
