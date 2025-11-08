package middleware

import (
	"os"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/sirupsen/logrus"
)

var log = logrus.New()

// Initialize logrus
func init() {
	// Set default logger settings
	log.SetFormatter(&logrus.JSONFormatter{
		TimestampFormat: time.RFC3339,
		PrettyPrint:    false, // Set to true for development
	})

	// Set output to stdout
	log.SetOutput(os.Stdout)

	// Set log level from environment variable or default to info
	logLevel := os.Getenv("LOG_LEVEL")
	if logLevel == "" {
		logLevel = "info"
	}

	// Parse and set log level
	level, err := logrus.ParseLevel(logLevel)
	if err != nil {
		log.SetLevel(logrus.InfoLevel)
	} else {
		log.SetLevel(level)
	}
}

// CORS middleware
func CORS() gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Content-Length, Accept-Encoding, X-CSRF-Token, Authorization, accept, origin, Cache-Control, X-Requested-With")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	}
}

// RequestID middleware adds a unique request ID to each request
func RequestID() gin.HandlerFunc {
	return func(c *gin.Context) {
		requestID := c.GetHeader("X-Request-ID")
		if requestID == "" {
			requestID = uuid.New().String()
		}
		c.Set("RequestID", requestID)
		c.Header("X-Request-ID", requestID)
		c.Next()
	}
}

// Logger middleware for logging request details
func Logger() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Get or generate request ID
		requestID := c.GetString("RequestID")
		if requestID == "" {
			requestID = uuid.New().String()
			c.Set("RequestID", requestID)
		}

		// Create logger entry with request context
		entry := log.WithFields(logrus.Fields{
			"request_id": requestID,
			"client_ip":  c.ClientIP(),
			"method":     c.Request.Method,
			"path":       c.Request.URL.Path,
			"user_agent": c.Request.UserAgent(),
		})

		// Debug level logging for request details
		entry.Debug("Request started")

		// Start timer
		start := time.Now()

		// Process request
		c.Next()

		// Request processing details
		duration := time.Since(start)
		statusCode := c.Writer.Status()
		size := c.Writer.Size()

		// Add response details to log entry
		entry = entry.WithFields(logrus.Fields{
			"status_code": statusCode,
			"duration":    duration.String(),
			"size":       size,
		})

		// Log based on status code
		switch {
		case statusCode >= 500:
			entry.Error("Server error")
		case statusCode >= 400:
			entry.Warn("Client error")
		case statusCode >= 300:
			entry.Info("Redirection")
		default:
			entry.Info("Success")
		}

		// Log any errors that occurred during request handling
		if len(c.Errors) > 0 {
			entry.WithField("errors", c.Errors.String()).Error("Request errors occurred")
		}

		// Debug level logging for detailed timing
		if log.IsLevelEnabled(logrus.DebugLevel) {
			entry.WithFields(logrus.Fields{
				"duration_ms": float64(duration.Nanoseconds()) / 1e6,
				"time":       time.Now().Format(time.RFC3339),
			}).Debug("Request completed")
		}
	}
}
