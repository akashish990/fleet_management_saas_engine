package main

import (
	"fleet-management/internal/config"
	"fleet-management/internal/database"
	"fmt"
	"log"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

func main() {
	cfg := config.Load()
	db := database.Connect(cfg)
	if db == nil {
		log.Fatal("Failed to connect to database")
	}

	password := "Admin@1234"
	hash, err := bcrypt.GenerateFromPassword([]byte(password), 12)
	if err != nil {
		log.Fatal("Failed to hash password:", err)
	}

	result := db.Exec(`
		INSERT INTO users (uuid, email, password_hash, first_name, last_name, is_admin, is_active, email_verified)
		VALUES (gen_random_uuid()::text, ?, ?, 'System', 'Admin', true, true, true)
		ON CONFLICT (email) DO UPDATE SET password_hash = EXCLUDED.password_hash`,
		"admin@fleetiq.com", string(hash),
	)

	if result.Error != nil {
		log.Fatal("Failed to seed admin:", result.Error)
	}

	// Verify it works
	var count int64
	db.Raw("SELECT COUNT(*) FROM users WHERE email = ? AND is_admin = true", "admin@fleetiq.com").Scan(&count)

	if count > 0 {
		fmt.Println("✓ Admin user created/updated successfully")
		fmt.Println("  Email:    admin@fleetiq.com")
		fmt.Println("  Password: Admin@1234")
	} else {
		fmt.Println("✗ Something went wrong")
	}

	// Verify bcrypt works
	var storedHash string
	db.Raw("SELECT password_hash FROM users WHERE email = ?", "admin@fleetiq.com").Scan(&storedHash)
	if err := bcrypt.CompareHashAndPassword([]byte(storedHash), []byte(password)); err != nil {
		fmt.Println("✗ Password verification failed:", err)
	} else {
		fmt.Println("✓ Password verified OK - you can now login!")
	}

	_ = gorm.ErrRecordNotFound
}
