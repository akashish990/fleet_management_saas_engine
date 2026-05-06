package database

import (
	"fleet-management/internal/config"
	"log"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

var DB *gorm.DB

func Connect(cfg *config.Config) *gorm.DB {
	logLevel := logger.Silent
	if cfg.Server.Mode == "debug" {
		logLevel = logger.Info
	}

	db, err := gorm.Open(postgres.Open(cfg.Database.DSN), &gorm.Config{
		Logger: logger.Default.LogMode(logLevel),
	})
	if err != nil {
		log.Fatalf("Failed to connect to PostgreSQL database: %v", err)
	}

	sqlDB, err := db.DB()
	if err != nil {
		log.Fatalf("Failed to get sql.DB: %v", err)
	}

	sqlDB.SetMaxIdleConns(10)
	sqlDB.SetMaxOpenConns(100)

	DB = db
	log.Printf("PostgreSQL database connected successfully: %s:%s/%s", cfg.Database.Host, cfg.Database.Port, cfg.Database.DBName)
	return db
}

func GetDB() *gorm.DB {
	return DB
}

// RunMigrations applies incremental schema changes that are not handled by
// AutoMigrate (e.g. adding columns to existing tables, creating new tables).
// Every statement uses IF NOT EXISTS / ADD COLUMN IF NOT EXISTS so it is safe
// to call on every startup.
func RunMigrations(db *gorm.DB) {
	stmts := []string{
		// Expense enhancement columns
		`ALTER TABLE expenses ADD COLUMN IF NOT EXISTS expense_type   VARCHAR(50)  DEFAULT 'Others'`,
		`ALTER TABLE expenses ADD COLUMN IF NOT EXISTS location       VARCHAR(500) DEFAULT ''`,
		`ALTER TABLE expenses ADD COLUMN IF NOT EXISTS recipient_type VARCHAR(50)  DEFAULT ''`,
		`ALTER TABLE expenses ADD COLUMN IF NOT EXISTS invoice_number VARCHAR(100) DEFAULT ''`,

		// Expense documents table
		`CREATE TABLE IF NOT EXISTS expense_documents (
			id          BIGSERIAL PRIMARY KEY,
			expense_id  BIGINT       NOT NULL REFERENCES expenses(id) ON DELETE CASCADE,
			file_name   VARCHAR(300) NOT NULL,
			file_path   VARCHAR(500) NOT NULL DEFAULT '',
			file_size   BIGINT       DEFAULT 0,
			file_data   BYTEA,
			uploaded_at TIMESTAMP WITHOUT TIME ZONE DEFAULT CURRENT_TIMESTAMP
		)`,
		`CREATE INDEX IF NOT EXISTS idx_expense_documents_expense_id ON expense_documents(expense_id)`,
		// Add file_data to existing expense_documents tables
		`ALTER TABLE expense_documents ADD COLUMN IF NOT EXISTS file_data BYTEA`,
		// Make file_path nullable for DB-stored docs
		`ALTER TABLE expense_documents ALTER COLUMN file_path SET DEFAULT ''`,
	}

	for _, stmt := range stmts {
		if err := db.Exec(stmt).Error; err != nil {
			log.Printf("[migration] WARNING: %v", err)
		}
	}
	log.Println("[migration] Schema migrations applied")
}
