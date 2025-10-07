package initializers

import (
	"log"

	"github.com/joho/godotenv"
)

func LoadEnvVariables() {
	err := godotenv.Load(".env")

	if err != nil {
		// In Kubernetes/containerized environments, env vars are injected
		// So we just log a warning instead of Fatal
		log.Println("Warning: .env file not found, using environment variables from system")
	}
}
