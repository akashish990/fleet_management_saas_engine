package routes

import (
	"fleet-management/internal/api/handlers"
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/services"
	ws "fleet-management/internal/websocket"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

func Setup(r *gin.Engine, tripSvc *services.TripService, alertSvc *services.AlertService) {
	// CORS
	r.Use(cors.New(cors.Config{
		AllowOrigins:     []string{"*"},
		AllowMethods:     []string{"GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Authorization", "Content-Type"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: true,
	}))

	r.Use(middleware.RequestLogger())

	// Serve uploaded files statically
	r.Static("/uploads", "./uploads")
	r.Static("/VehicleIcons", "../VehicleIcons")

	// Health check
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "fleet-management"})
	})
	r.GET("/api/health/db", func(c *gin.Context) {
		db := database.GetDB()
		if db == nil {
			c.JSON(503, gin.H{"database": "postgres", "status": "disconnected", "timestamp": time.Now().UTC()})
			return
		}
		tables := map[string]int64{}
		for _, table := range []string{"vehicles", "devices", "telemetry_data", "trips"} {
			var count int64
			if err := db.Table(table).Count(&count).Error; err != nil {
				c.JSON(500, gin.H{"database": "postgres", "status": "error", "error": err.Error(), "timestamp": time.Now().UTC()})
				return
			}
			tables[table] = count
		}
		c.JSON(200, gin.H{
			"database":      "postgres",
			"status":        "connected",
			"timestamp":     time.Now(),
			"tablesChecked": tables,
		})
	})

	// WebSocket
	r.GET("/ws", middleware.AuthMiddleware(), ws.ServeWS(ws.Hub))

	// Telemetry ingestion (device → server, uses device key auth)
	telemetry := handlers.NewTelemetryHandler(tripSvc, alertSvc)
	r.POST("/api/telemetry", telemetry.Ingest)
	r.POST("/api/telemetry/batch", telemetry.IngestBatch)

	api := r.Group("/api/v1")

	// Public routes
	auth := handlers.NewAuthHandler()
	api.POST("/auth/login", auth.Login)
	api.POST("/auth/refresh", auth.RefreshToken)

	countries := handlers.NewCountriesHandler()
	api.GET("/countries", countries.List)

	// Protected routes
	protected := api.Group("")
	protected.Use(middleware.AuthMiddleware())

	// Auth
	protected.POST("/auth/register", auth.Register)
	protected.GET("/auth/me", auth.Me)
	protected.PUT("/auth/profile", auth.UpdateProfile)
	protected.PUT("/auth/password", auth.ChangePassword)

	// Dashboard
	dash := handlers.NewDashboardHandler()
	protected.GET("/dashboard/stats", dash.GetStats)
	protected.GET("/dashboard/fleet-status", dash.GetFleetStatus)
	protected.GET("/dashboard/analytics", dash.GetAnalytics)

	// Vehicle Groups
	vehicleGroups := handlers.NewVehicleGroupHandler()
	protected.GET("/vehicle-groups", vehicleGroups.List)
	protected.POST("/vehicle-groups", vehicleGroups.Create)
	protected.GET("/vehicle-groups/:id", vehicleGroups.Get)
	protected.PUT("/vehicle-groups/:id", vehicleGroups.Update)
	protected.DELETE("/vehicle-groups/:id", vehicleGroups.Delete)

	// Vehicles
	vehicles := handlers.NewVehicleHandler()
	protected.GET("/vehicles", vehicles.List)
	protected.POST("/vehicles", vehicles.Create)
	protected.GET("/vehicles/:id", vehicles.Get)
	protected.PUT("/vehicles/:id", vehicles.Update)
	protected.DELETE("/vehicles/:id", vehicles.Delete)
	protected.GET("/vehicles/:id/stats", vehicles.GetStats)
	protected.GET("/vehicles/:id/history", vehicles.GetHistory)
	protected.PUT("/vehicles/:id/device", vehicles.AssignDevice)
	protected.GET("/vehicles/:id/driver-info", vehicles.GetDriverInfo)

	// Telemetry (authenticated)
	protected.GET("/telemetry/latest/:vehicle_id", telemetry.GetLatest)
	protected.GET("/telemetry/all-latest", telemetry.GetAllLatest)

	// Drivers
	driversH := handlers.NewDriverHandler()
	protected.GET("/drivers", driversH.List)
	protected.POST("/drivers", driversH.Create)
	protected.GET("/drivers/:id", driversH.Get)
	protected.PUT("/drivers/:id", driversH.Update)
	protected.DELETE("/drivers/:id", driversH.Delete)
	protected.POST("/drivers/:id/assign-vehicle", driversH.AssignVehicle)
	protected.GET("/drivers/:id/performance", driversH.GetPerformance)
	protected.POST("/drivers/identify", driversH.IdentifyByIButton)

	// Trips
	tripsH := handlers.NewTripHandler()
	protected.GET("/trips", tripsH.List)
	protected.POST("/trips", tripsH.Create)
	protected.GET("/trips/summary", tripsH.GetSummary)
	protected.GET("/trips/:id", tripsH.Get)
	protected.PUT("/trips/:id", tripsH.Update)
	protected.DELETE("/trips/:id", tripsH.Delete)
	protected.GET("/trips/:id/route", tripsH.GetRoute)

	// Alerts
	alertsH := handlers.NewAlertHandler()
	protected.GET("/alerts/rules", alertsH.ListRules)
	protected.POST("/alerts/rules", alertsH.CreateRule)
	protected.PUT("/alerts/rules/:id", alertsH.UpdateRule)
	protected.DELETE("/alerts/rules/:id", alertsH.DeleteRule)
	protected.GET("/alerts/notifications", alertsH.ListNotifications)
	protected.GET("/alerts/unread-count", alertsH.GetUnreadCount)
	protected.PUT("/alerts/notifications/:id/read", alertsH.MarkRead)
	protected.PUT("/alerts/notifications/read-all", alertsH.MarkAllRead)
	protected.PUT("/alerts/notifications/:id/acknowledge", alertsH.Acknowledge)

	// Geofences
	geofencesH := handlers.NewGeofenceHandler()
	protected.GET("/geofences", geofencesH.List)
	protected.POST("/geofences", geofencesH.Create)
	protected.GET("/geofences/assigned", geofencesH.GetAssigned)
	protected.GET("/geofences/:id", geofencesH.Get)
	protected.PUT("/geofences/:id", geofencesH.Update)
	protected.DELETE("/geofences/:id", geofencesH.Delete)
	protected.POST("/geofences/:id/assign-vehicle", geofencesH.AssignVehicle)
	protected.DELETE("/geofences/:id/vehicles/:vehicle_id", geofencesH.UnassignVehicle)
	protected.GET("/geofences/:id/events", geofencesH.ListEvents)

	// Maintenance
	maintH := handlers.NewMaintenanceHandler()
	protected.GET("/maintenance/records", maintH.ListRecords)
	protected.POST("/maintenance/records", maintH.CreateRecord)
	protected.PUT("/maintenance/records/:id", maintH.UpdateRecord)
	protected.DELETE("/maintenance/records/:id", maintH.DeleteRecord)
	protected.GET("/maintenance/schedules", maintH.ListSchedules)
	protected.POST("/maintenance/schedules", maintH.CreateSchedule)
	protected.GET("/maintenance/upcoming", maintH.GetUpcoming)
	protected.GET("/maintenance/types", maintH.ListTypes)

	// Expenses
	expensesH := handlers.NewExpenseHandler()
	protected.GET("/expenses", expensesH.List)
	protected.POST("/expenses", expensesH.Create)
	protected.PUT("/expenses/:id", expensesH.Update)
	protected.DELETE("/expenses/:id", expensesH.Delete)
	protected.GET("/expenses/categories", expensesH.GetCategories)
	protected.GET("/expenses/summary", expensesH.GetSummary)
	protected.GET("/expenses/:id/documents", expensesH.GetDocuments)
	protected.POST("/expenses/:id/documents", expensesH.UploadDocument)
	protected.DELETE("/expenses/documents/:doc_id", expensesH.DeleteDocument)
	// View uses ?token= query param so the browser can open it directly (no blob needed)
	api.GET("/expense-docs/:doc_id/view", expensesH.ViewDocument)

	// Documents
	docsH := handlers.NewDocumentHandler()
	protected.GET("/documents", docsH.List)
	protected.POST("/documents", docsH.Create)
	protected.DELETE("/documents/:id", docsH.Delete)
	protected.GET("/documents/expiring", docsH.GetExpiring)

	// Vendors
	vendorsH := handlers.NewVendorHandler()
	protected.GET("/vendors", vendorsH.List)
	protected.POST("/vendors", vendorsH.Create)
	protected.PUT("/vendors/:id", vendorsH.Update)
	protected.DELETE("/vendors/:id", vendorsH.Delete)

	// Reports (basic)
	reportsH := handlers.NewReportHandler()
	protected.GET("/reports/trips", reportsH.GenerateTrip)
	protected.GET("/reports/expenses", reportsH.GenerateExpense)
	protected.GET("/reports/maintenance", reportsH.GenerateMaintenance)
	protected.GET("/reports/driver-performance", reportsH.GenerateDriverPerformance)
	protected.GET("/reports/vehicle-utilization", reportsH.VehicleUtilization)
	protected.GET("/reports/saved", reportsH.ListSaved)
	protected.POST("/reports/saved", reportsH.SaveReport)
	protected.DELETE("/reports/saved/:id", reportsH.DeleteSaved)

	// Reports (advanced)
	advH := handlers.NewAdvancedReportHandler()
	protected.GET("/reports/history", advH.GetHistory)
	protected.POST("/reports/history", advH.RecordHistory)
	protected.GET("/reports/vehicle-summary", advH.VehicleSummary)
	protected.GET("/reports/vehicle-movement", advH.VehicleMovement)
	protected.GET("/reports/vehicle-movement-summary", advH.VehicleMovementSummary)
	protected.GET("/reports/ignition-instances", advH.IgnitionInstances)
	protected.GET("/reports/idling", advH.IdlingReport)
	protected.GET("/reports/idling-instances", advH.IdlingInstances)
	protected.GET("/reports/idling-on-trips", advH.IdlingOnTrips)
	protected.GET("/reports/stoppage-instances", advH.StoppageInstances)
	protected.GET("/reports/alert-log", advH.AlertLog)
	protected.GET("/reports/document-detail", advH.DocumentDetail)
	protected.GET("/reports/driver-activity", advH.DriverActivity)
	protected.GET("/reports/current-status", advH.CurrentStatus)
	protected.GET("/reports/daily-distance", advH.DailyDistance)
	protected.GET("/reports/movement-by-geofence", advH.MovementByGeofence)
	protected.GET("/reports/geofence-trip-count", advH.GeofenceTripCount)
	protected.GET("/reports/maintenance-completed", advH.MaintenanceCompleted)
	protected.GET("/reports/trip-performance", advH.TripPerformance)
	protected.GET("/reports/completed-trips", advH.CompletedTrips)
	protected.GET("/reports/ongoing-trips", advH.OngoingTrips)
	protected.GET("/reports/driver-scorecard", advH.DriverScorecard)
	protected.GET("/reports/expense-report", advH.ExpenseReport)
	protected.GET("/reports/immobilization-log", advH.ImmobilizationLog)
	protected.GET("/reports/rotation-instances", advH.RotationInstances)
	protected.GET("/reports/time-interval-distance", advH.TimeIntervalDistance)
	protected.GET("/reports/speed-range-distance", advH.SpeedRangeDistance)

	// Support
	supportH := handlers.NewSupportHandler()
	protected.GET("/support/tickets", supportH.ListTickets)
	protected.POST("/support/tickets", supportH.CreateTicket)
	protected.GET("/support/tickets/:id", supportH.GetTicket)
	protected.PUT("/support/tickets/:id/status", supportH.UpdateTicketStatus)
	protected.POST("/support/tickets/:id/reply", supportH.AddReply)

	// Subscriptions — user endpoints
	subsH := handlers.NewSubscriptionHandler()
	protected.GET("/subscriptions/plans", subsH.ListPlans)
	protected.GET("/subscriptions/current", subsH.GetCurrent)
	protected.GET("/subscriptions/payments", subsH.GetMyPayments)
	protected.POST("/subscriptions/request-payment", subsH.RequestPayment)

	// File uploads
	uploadH := handlers.NewUploadHandler()
	protected.POST("/upload/:type", uploadH.UploadFile)

	// AI Insights
	aiH := handlers.NewAIHandler()
	protected.GET("/ai/insights", aiH.GetInsights)
	protected.POST("/ai/insights/generate", aiH.GenerateInsights)
	protected.PUT("/ai/insights/:id/dismiss", aiH.DismissInsight)

	// AI Intelligence
	aiIntelH := handlers.NewAIIntelligenceHandler()
	protected.GET("/ai-intelligence/driver-intelligence", aiIntelH.DriverIntelligence)
	protected.GET("/ai-intelligence/risk-anomalies", aiIntelH.RiskAnomalies)
	protected.GET("/ai-intelligence/fuel-efficiency", aiIntelH.FuelEfficiency)
	protected.GET("/ai-intelligence/fleet-utilization", aiIntelH.FleetUtilization)
	protected.GET("/ai-intelligence/smart-insights", aiIntelH.SmartInsights)
	protected.GET("/ai/driver-intelligence", aiIntelH.DriverIntelligence)
	protected.GET("/ai/risk-anomalies", aiIntelH.RiskAnomalies)
	protected.GET("/ai/fuel-efficiency", aiIntelH.FuelEfficiency)
	protected.GET("/ai/fleet-utilization", aiIntelH.FleetUtilization)
	protected.GET("/ai/smart-insights", aiIntelH.SmartInsights)

	// Admin routes
	admin := protected.Group("/admin")
	admin.Use(middleware.AdminMiddleware())

	usersH := handlers.NewUserHandler()
	admin.GET("/users", usersH.List)
	admin.POST("/users", auth.Register)
	admin.GET("/users/:id", usersH.Get)
	admin.PUT("/users/:id", usersH.Update)
	admin.DELETE("/users/:id", usersH.Delete)
	admin.PUT("/users/:id/reset-password", usersH.ResetPassword)
	admin.PUT("/users/:id/toggle-status", usersH.ToggleStatus)

	rolesH := handlers.NewRoleHandler()
	admin.GET("/roles", rolesH.List)
	admin.POST("/roles", rolesH.Create)
	admin.PUT("/roles/:id", rolesH.Update)

	devicesH := handlers.NewDeviceHandler()
	admin.GET("/devices", devicesH.List)
	admin.POST("/devices", devicesH.Create)
	admin.PUT("/devices/:id", devicesH.Update)

	// Subscriptions — admin endpoints (must be after admin group is declared)
	admin.GET("/subscriptions/payments", subsH.AdminListPayments)
	admin.PUT("/subscriptions/payments/:id/confirm", subsH.AdminConfirmPayment)
	admin.PUT("/subscriptions/payments/:id/reject", subsH.AdminRejectPayment)
	admin.POST("/subscriptions/assign", subsH.AdminDirectAssign)
	admin.GET("/subscriptions", subsH.AdminListSubscriptions)
}
