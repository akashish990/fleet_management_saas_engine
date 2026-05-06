package main

import (
	"fleet-management/internal/api/routes"
	"fleet-management/internal/config"
	"fleet-management/internal/database"
	"fleet-management/internal/services"
	ws "fleet-management/internal/websocket"
	"fmt"
	"log"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/robfig/cron/v3"
	"go.uber.org/zap"
)

func main() {
	cfg := config.Load()

	gin.SetMode(cfg.Server.Mode)

	logger, _ := zap.NewProduction()
	defer logger.Sync()

	db := database.Connect(cfg)
	if db == nil {
		log.Fatal("Failed to connect to database")
	}
	database.RunMigrations(db)

	// Start WebSocket hub
	go ws.Hub.Run()

	// Start background services
	tripSvc := services.NewTripService(db, logger)
	perfSvc := services.NewPerformanceService(db, logger)
	alertSvc := services.NewAlertService(db, logger)

	c := cron.New()

	// Close stale trips every 15 minutes
	c.AddFunc("*/15 * * * *", func() {
		tripSvc.CloseStaleTrips()
	})

	// Calculate monthly driver performance scores on the 1st of every month at 2am
	c.AddFunc("0 2 1 * *", func() {
		now := time.Now()
		// Calculate for the previous month
		prev := now.AddDate(0, -1, 0)
		perfSvc.CalculateMonthly(prev.Year(), prev.Month())
	})

	c.Start()
	defer c.Stop()

	r := gin.New()
	r.Use(gin.Recovery())

	routes.Setup(r, tripSvc, alertSvc)

	addr := fmt.Sprintf("%s:%s", cfg.Server.Host, cfg.Server.Port)
	logger.Info("FleetIQ API starting",
		zap.String("addr", addr),
		zap.String("mode", cfg.Server.Mode),
		zap.String("db_host", cfg.Database.Host),
	)

	if err := r.Run(addr); err != nil {
		logger.Fatal("Failed to start server", zap.Error(err))
	}
}
