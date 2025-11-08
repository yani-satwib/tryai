package api

import (
	"github.com/gin-gonic/gin"

	"sampleApp/backend/internal/api/handlers"
	"sampleApp/backend/internal/api/middleware"
)

func SetupRoutes(r *gin.Engine, userHandler *handlers.UserHandler) {
	// Apply global middleware
	r.Use(middleware.CORS())
	r.Use(middleware.RequestID())
	r.Use(middleware.Logger())

	// Serve Swagger UI
	r.Static("/swagger", "./api-docs/swagger-ui")
	r.StaticFile("/swagger/swagger.yaml", "./api-docs/swagger.yaml")

	// API v1 routes
	v1 := r.Group("/api/v1")
	{
		// User routes
		users := v1.Group("/users")
		{
			users.POST("/", userHandler.CreateUser)
			users.GET("/", userHandler.ListUsers)
			users.GET("/:id", userHandler.GetUser)
		}
	}

	// Health check
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"status": "ok",
		})
	})
}
