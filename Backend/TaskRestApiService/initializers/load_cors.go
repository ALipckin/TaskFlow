package initializers

import (
	"log"
	"os"
	"strings"
	"time"

	"github.com/gin-contrib/cors"
)

func LoadCorsConfig() cors.Config {
	allowOrigins := strings.Split(os.Getenv("CORS_ALLOW_ORIGINS"), ",")
	allowMethods := strings.Split(os.Getenv("CORS_ALLOW_METHODS"), ",")
	allowHeaders := strings.Split(os.Getenv("CORS_ALLOW_HEADERS"), ",")
	allowCredentials := os.Getenv("CORS_ALLOW_CREDENTIALS") == "true"
	maxAge := os.Getenv("CORS_MAX_AGE")

	maxAgeDuration, err := time.ParseDuration(maxAge + "s")
	if err != nil {
		log.Fatalf("Invalid CORS_MAX_AGE value: %v", err)
	}

	corsConfig := cors.Config{
		AllowOrigins:     allowOrigins,
		AllowMethods:     allowMethods,
		AllowHeaders:     allowHeaders,
		AllowCredentials: allowCredentials,
		MaxAge:           maxAgeDuration,
	}

	log.Printf("[CORS INIT] Loaded CORS configuration:")
	log.Printf("  AllowOrigins:     %v", allowOrigins)
	log.Printf("  AllowMethods:     %v", allowMethods)
	log.Printf("  AllowHeaders:     %v", allowHeaders)
	log.Printf("  AllowCredentials: %v", allowCredentials)
	log.Printf("  MaxAge:           %v", maxAgeDuration)

	return corsConfig
}
