package httpapi

import (
	"context"
	"log"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"

	"foodworld/internal/menu"
)

func listDishes(svc *menu.Service) gin.HandlerFunc {
	return func(c *gin.Context) {
		ctx, cancel := context.WithTimeout(c.Request.Context(), 5*time.Second)
		defer cancel()

		dishes, err := svc.ListDishes(ctx)
		if err != nil {
			log.Printf("list dishes: %v", err)
			c.JSON(http.StatusInternalServerError, gin.H{"error": "could not load dishes"})
			return
		}
		c.JSON(http.StatusOK, gin.H{"dishes": dishes})
	}
}
