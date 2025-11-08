package config

import (
	"os"
)

type Config struct {
	Server  ServerConfig
	MongoDB MongoDBConfig
}

type ServerConfig struct {
	Port        string
	Environment string
}

type MongoDBConfig struct {
	URI      string
	Database string
}

func Load() (*Config, error) {
	return &Config{
		Server: ServerConfig{
			Port:        getEnvWithDefault("SERVER_PORT", "8080"),
			Environment: getEnvWithDefault("ENVIRONMENT", "development"),
		},
		MongoDB: MongoDBConfig{
			URI:      getEnvWithDefault("MONGODB_URI", "mongodb://localhost:27017"),
			Database: getEnvWithDefault("MONGODB_DATABASE", "userdb"),
		},
	}, nil
}

func getEnvWithDefault(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
