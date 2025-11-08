package service_test

import (
	"context"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/mock"

	"sampleApp/backend/internal/domain"
	"sampleApp/backend/internal/service"
)

// MockUserRepository is a mock implementation of UserRepository
type MockUserRepository struct {
	mock.Mock
}

func (m *MockUserRepository) Create(ctx context.Context, user *domain.User) error {
	args := m.Called(ctx, user)
	return args.Error(0)
}

func (m *MockUserRepository) FindByID(ctx context.Context, id string) (*domain.User, error) {
	args := m.Called(ctx, id)
	if args.Get(0) == nil {
		return nil, args.Error(1)
	}
	return args.Get(0).(*domain.User), args.Error(1)
}

func (m *MockUserRepository) FindAll(ctx context.Context) ([]domain.User, error) {
	args := m.Called(ctx)
	return args.Get(0).([]domain.User), args.Error(1)
}

func TestCreateUser(t *testing.T) {
	mockRepo := new(MockUserRepository)
	userService := service.NewUserService(mockRepo)
	ctx := context.Background()

	t.Run("successful creation", func(t *testing.T) {
		username := "testuser"
		avatar := "avatar.jpg"

		mockRepo.On("Create", ctx, mock.AnythingOfType("*domain.User")).Return(nil)

		user, err := userService.CreateUser(ctx, username, avatar)

		assert.NoError(t, err)
		assert.NotNil(t, user)
		assert.Equal(t, username, user.Username)
		assert.Equal(t, avatar, user.Avatar)
		assert.NotEmpty(t, user.ID)
		mockRepo.AssertExpectations(t)
	})
}

func TestGetUser(t *testing.T) {
	mockRepo := new(MockUserRepository)
	userService := service.NewUserService(mockRepo)
	ctx := context.Background()

	t.Run("user found", func(t *testing.T) {
		expectedUser := &domain.User{
			ID:        "123",
			Username:  "testuser",
			Avatar:    "avatar.jpg",
			CreatedAt: time.Now(),
			UpdatedAt: time.Now(),
		}

		mockRepo.On("FindByID", ctx, "123").Return(expectedUser, nil)

		user, err := userService.GetUser(ctx, "123")

		assert.NoError(t, err)
		assert.Equal(t, expectedUser, user)
		mockRepo.AssertExpectations(t)
	})

	t.Run("user not found", func(t *testing.T) {
		mockRepo.On("FindByID", ctx, "456").Return(nil, domain.ErrUserNotFound)

		user, err := userService.GetUser(ctx, "456")

		assert.Error(t, err)
		assert.Equal(t, domain.ErrUserNotFound, err)
		assert.Nil(t, user)
		mockRepo.AssertExpectations(t)
	})
}

func TestListUsers(t *testing.T) {
	mockRepo := new(MockUserRepository)
	userService := service.NewUserService(mockRepo)
	ctx := context.Background()

	t.Run("successful list", func(t *testing.T) {
		expectedUsers := []domain.User{
			{
				ID:       "123",
				Username: "user1",
				Avatar:   "avatar1.jpg",
			},
			{
				ID:       "456",
				Username: "user2",
				Avatar:   "avatar2.jpg",
			},
		}

		mockRepo.On("FindAll", ctx).Return(expectedUsers, nil)

		users, err := userService.ListUsers(ctx)

		assert.NoError(t, err)
		assert.Equal(t, expectedUsers, users)
		assert.Len(t, users, 2)
		mockRepo.AssertExpectations(t)
	})
}
