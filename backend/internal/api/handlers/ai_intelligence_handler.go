package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"fleet-management/internal/services"
	"log"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

type AIIntelligenceHandler struct {
	service *services.AIIntelligenceService
}

func NewAIIntelligenceHandler() *AIIntelligenceHandler {
	return &AIIntelligenceHandler{service: services.NewAIIntelligenceService(database.GetDB())}
}

func (h *AIIntelligenceHandler) query(c *gin.Context) services.AIQuery {
	from, to := services.DefaultAIRange()
	if value := c.Query("date_from"); value != "" {
		if parsed, err := parseAITime(value); err == nil {
			from = parsed
		}
	}
	if value := c.Query("date_to"); value != "" {
		if parsed, err := parseAITime(value); err == nil {
			to = parsed
		}
	}
	speedLimit, _ := strconv.Atoi(c.DefaultQuery("speed_limit", "80"))
	return services.AIQuery{
		UserID:     middleware.GetUserID(c),
		IsAdmin:    middleware.IsAdmin(c),
		From:       from,
		To:         to,
		VehicleID:  c.Query("vehicle_id"),
		DriverID:   c.Query("driver_id"),
		Severity:   c.Query("severity"),
		Type:       c.Query("type"),
		Category:   c.Query("category"),
		Priority:   c.Query("priority"),
		SpeedLimit: speedLimit,
	}
}

func parseAITime(value string) (time.Time, error) {
	layouts := []string{time.RFC3339, "2006-01-02 15:04:05", "2006-01-02"}
	var lastErr error
	for _, layout := range layouts {
		parsed, err := time.ParseInLocation(layout, value, time.Local)
		if err == nil {
			if layout == "2006-01-02" {
				return parsed, nil
			}
			return parsed, nil
		}
		lastErr = err
	}
	return time.Time{}, lastErr
}

func (h *AIIntelligenceHandler) DriverIntelligence(c *gin.Context) {
	data, err := h.service.DriverIntelligence(h.query(c))
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to calculate driver intelligence: "+err.Error()))
		return
	}
	logRows("Driver Intelligence query executed", data, "drivers")
	c.JSON(http.StatusOK, models.SuccessResponse(data))
}

func (h *AIIntelligenceHandler) RiskAnomalies(c *gin.Context) {
	data, err := h.service.RiskAnomalies(h.query(c))
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to detect anomalies: "+err.Error()))
		return
	}
	logRows("Risk & Anomalies query executed", data, "anomalies")
	c.JSON(http.StatusOK, models.SuccessResponse(data))
}

func (h *AIIntelligenceHandler) FuelEfficiency(c *gin.Context) {
	data, err := h.service.FuelEfficiency(h.query(c))
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to calculate fuel efficiency: "+err.Error()))
		return
	}
	logRows("Fuel & Efficiency query executed", data, "vehicles")
	c.JSON(http.StatusOK, models.SuccessResponse(data))
}

func (h *AIIntelligenceHandler) FleetUtilization(c *gin.Context) {
	data, err := h.service.FleetUtilization(h.query(c))
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to calculate fleet utilization: "+err.Error()))
		return
	}
	logRows("Fleet Utilization query executed", data, "vehicles")
	c.JSON(http.StatusOK, models.SuccessResponse(data))
}

func (h *AIIntelligenceHandler) SmartInsights(c *gin.Context) {
	data, err := h.service.SmartInsights(h.query(c))
	if err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to generate smart insights: "+err.Error()))
		return
	}
	logRows("Smart Insights query executed", data, "insights")
	c.JSON(http.StatusOK, models.SuccessResponse(data))
}

func logRows(message string, data map[string]interface{}, key string) {
	count := 0
	if rows, ok := data[key].([]map[string]interface{}); ok {
		count = len(rows)
	}
	log.Printf("%s. Rows fetched: %d", message, count)
}
