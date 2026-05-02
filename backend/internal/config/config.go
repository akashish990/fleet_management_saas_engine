package config

import (
	"log"
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	Server   ServerConfig
	Database DatabaseConfig
	JWT      JWTConfig
	Email    EmailConfig
	Redis    RedisConfig
	App      AppConfig
	AI       AIConfig
}

type ServerConfig struct {
	Port string
	Mode string
	Host string
}

type DatabaseConfig struct {
	Client   string
	Host     string
	Port     string
	User     string
	Password string
	DBName   string
	DSN      string
}

type JWTConfig struct {
	Secret        string
	ExpiryHours   int
	RefreshExpiry int
}

type EmailConfig struct {
	Host     string
	Port     int
	Username string
	Password string
	From     string
	FromName string
}

type RedisConfig struct {
	Host     string
	Port     string
	Password string
	DB       int
}

type AppConfig struct {
	Name        string
	URL         string
	AdminEmail  string
	UploadPath  string
	MaxUploadMB int
}

type AIConfig struct {
	Provider string
	APIKey   string
	Model    string
}

var Global *Config

func Load() *Config {
	if err := godotenv.Load(); err != nil {
		log.Println("No .env file found, using environment variables")
	}

	cfg := &Config{
		Server: ServerConfig{
			Port: getEnv("SERVER_PORT", "8080"),
			Mode: getEnv("GIN_MODE", "debug"),
			Host: getEnv("SERVER_HOST", "0.0.0.0"),
		},
		Database: DatabaseConfig{
			Client:   getEnv("DB_CLIENT", getEnv("DB_DIALECT", "postgres")),
			Host:     getEnv("DB_HOST", "127.0.0.1"),
			Port:     getEnv("DB_PORT", "5432"),
			User:     getEnv("DB_USER", "fleetiq_app"),
			Password: getEnv("DB_PASSWORD", "fleetiq_dev_password"),
			DBName:   getEnv("DB_NAME", "fleet_management"),
		},
		JWT: JWTConfig{
			Secret:        getEnv("JWT_SECRET", "fleet-mgmt-super-secret-key-change-in-prod"),
			ExpiryHours:   getEnvInt("JWT_EXPIRY_HOURS", 24),
			RefreshExpiry: getEnvInt("JWT_REFRESH_EXPIRY_DAYS", 7),
		},
		Email: EmailConfig{
			Host:     getEnv("SMTP_HOST", "smtp.gmail.com"),
			Port:     getEnvInt("SMTP_PORT", 587),
			Username: getEnv("SMTP_USERNAME", ""),
			Password: getEnv("SMTP_PASSWORD", ""),
			From:     getEnv("SMTP_FROM", "noreply@fleetmanagement.com"),
			FromName: getEnv("SMTP_FROM_NAME", "Fleet Management"),
		},
		Redis: RedisConfig{
			Host:     getEnv("REDIS_HOST", "localhost"),
			Port:     getEnv("REDIS_PORT", "6379"),
			Password: getEnv("REDIS_PASSWORD", ""),
			DB:       getEnvInt("REDIS_DB", 0),
		},
		App: AppConfig{
			Name:        getEnv("APP_NAME", "Fleet Management"),
			URL:         getEnv("APP_URL", "http://localhost:3000"),
			AdminEmail:  getEnv("ADMIN_EMAIL", "admin@fleetmanagement.com"),
			UploadPath:  getEnv("UPLOAD_PATH", "./uploads"),
			MaxUploadMB: getEnvInt("MAX_UPLOAD_MB", 10),
		},
		AI: AIConfig{
			Provider: getEnv("AI_PROVIDER", "openai"),
			APIKey:   getEnv("AI_API_KEY", ""),
			Model:    getEnv("AI_MODEL", "gpt-4"),
		},
	}

	cfg.Database.DSN = getEnv(
		"DATABASE_URL",
		"host="+cfg.Database.Host+
			" port="+cfg.Database.Port+
			" user="+cfg.Database.User+
			" password="+cfg.Database.Password+
			" dbname="+cfg.Database.DBName+
			" sslmode="+getEnv("DB_SSLMODE", "disable")+
			" TimeZone=Asia/Calcutta",
	)

	Global = cfg
	return cfg
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func getEnvInt(key string, fallback int) int {
	if v := os.Getenv(key); v != "" {
		if i, err := strconv.Atoi(v); err == nil {
			return i
		}
	}
	return fallback
}
