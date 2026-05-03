package handlers

import (
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"fleet-management/internal/api/middleware"
	"fleet-management/internal/models"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type UploadHandler struct{}

func NewUploadHandler() *UploadHandler { return &UploadHandler{} }

var allowedMimeTypes = map[string]bool{
	"image/jpeg":      true,
	"image/png":       true,
	"image/webp":      true,
	"application/pdf": true,
}

// UploadFile handles single file uploads (documents, receipts, avatars).
// POST /api/v1/upload/:type  (type: document | receipt | avatar)
func (h *UploadHandler) UploadFile(c *gin.Context) {
	uploadType := c.Param("type")
	if uploadType != "document" && uploadType != "receipt" && uploadType != "avatar" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("invalid upload type"))
		return
	}

	file, header, err := c.Request.FormFile("file")
	if err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("no file provided"))
		return
	}
	defer file.Close()

	// Validate size (10 MB default)
	maxBytes := int64(10 << 20)
	if header.Size > maxBytes {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("file too large (max 10 MB)"))
		return
	}

	// Validate MIME type
	contentType := header.Header.Get("Content-Type")
	if !allowedMimeTypes[contentType] {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("unsupported file type"))
		return
	}

	ext := filepath.Ext(header.Filename)
	if ext == "" {
		ext = mimeToExt(contentType)
	}
	ext = strings.ToLower(ext)

	userID := middleware.GetUserID(c)
	filename := fmt.Sprintf("%d_%s%s", userID, uuid.New().String(), ext)

	uploadDir := filepath.Join("uploads", uploadType+"s")
	if err := os.MkdirAll(uploadDir, 0755); err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("failed to create upload directory"))
		return
	}

	dst := filepath.Join(uploadDir, filename)
	if err := c.SaveUploadedFile(header, dst); err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("failed to save file"))
		return
	}

	url := fmt.Sprintf("/uploads/%ss/%s", uploadType, filename)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"url":          url,
		"filename":     filename,
		"size":         header.Size,
		"content_type": contentType,
		"uploaded_at":  time.Now().UTC(),
	}))
}

func mimeToExt(mime string) string {
	switch mime {
	case "image/jpeg":
		return ".jpg"
	case "image/png":
		return ".png"
	case "image/webp":
		return ".webp"
	case "application/pdf":
		return ".pdf"
	default:
		return ".bin"
	}
}
