package domain

import (
	"time"

	"github.com/google/uuid"
)

type User struct {
	ID        string    `json:"id" bson:"userId"`
	Username  string    `json:"username" bson:"username"`
	Avatar    string    `json:"avatar" bson:"avatar"`
	CreatedAt time.Time `json:"created_at" bson:"createdAt"`
	UpdatedAt time.Time `json:"updated_at" bson:"updatedAt"`
}

func NewUser(username, avatar string) *User {
	now := time.Now()
	return &User{
		ID:        uuid.New().String(),
		Username:  username,
		Avatar:    avatar,
		CreatedAt: now,
		UpdatedAt: now,
	}
}
