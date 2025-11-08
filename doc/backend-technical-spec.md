# Backend Technical Specification

## Technology Stack
- Go 1.21+
- Gin-Gonic Framework
- MongoDB Go Driver
- Docker

## Architecture
### Project Structure
```
cmd/
└── api/
    └── main.go
internal/
├── api/
│   ├── handlers/
│   │   └── user.go
│   ├── middleware/
│   │   ├── cors.go
│   │   └── auth.go
│   └── router.go
├── config/
│   └── config.go
├── domain/
│   └── user.go
├── repository/
│   └── mongodb/
│       └── user.go
└── service/
    └── user.go
pkg/
├── errors/
│   └── errors.go
└── validator/
    └── validator.go
```

## Domain Model
```go
type User struct {
    ID        string    `json:"id" bson:"userId"`
    Username  string    `json:"username" bson:"username"`
    Avatar    string    `json:"avatar" bson:"avatar"`
    CreatedAt time.Time `json:"created_at" bson:"createdAt"`
    UpdatedAt time.Time `json:"updated_at" bson:"updatedAt"`
}
```

## API Endpoints

### 1. Create User
```go
// POST /api/v1/users
type CreateUserRequest struct {
    Username string `json:"username" binding:"required,min=3,max=50"`
    Avatar   string `json:"avatar" binding:"required"`
}

type CreateUserResponse struct {
    User User `json:"user"`
}
```

### 2. List Users
```go
// GET /api/v1/users
type ListUsersResponse struct {
    Users []User `json:"users"`
}
```

### 3. Get User
```go
// GET /api/v1/users/:id
type GetUserResponse struct {
    User User `json:"user"`
}
```

## Service Layer
```go
type UserService interface {
    CreateUser(ctx context.Context, req CreateUserRequest) (*User, error)
    GetUser(ctx context.Context, id string) (*User, error)
    ListUsers(ctx context.Context) ([]User, error)
}
```

## Repository Layer
```go
type UserRepository interface {
    Create(ctx context.Context, user *User) error
    FindByID(ctx context.Context, id string) (*User, error)
    FindAll(ctx context.Context) ([]User, error)
}
```

## Error Handling
```go
var (
    ErrUserNotFound     = errors.New("user not found")
    ErrInvalidUserID    = errors.New("invalid user id")
    ErrDuplicateUsername = errors.New("username already exists")
)
```

## Middleware
1. CORS Configuration
2. Request Logging
3. Error Handling
4. Request ID Generation
5. Response Time Logging

## Database Operations
### Indexes
```go
indexes := []mongo.IndexModel{
    {
        Keys: bson.D{{Key: "userId", Value: 1}},
        Options: options.Index().SetUnique(true),
    },
    {
        Keys: bson.D{{Key: "username", Value: 1}},
        Options: options.Index().SetUnique(true),
    },
}
```

## Validation
- Username: 3-50 characters
- Avatar: Valid base64/URL
- UUID: Valid format

## Performance Considerations
- Connection pooling
- Index optimization
- Request timeout handling
- Response caching
- Rate limiting

## Testing Strategy
```go
// Unit Tests
func TestUserService_CreateUser(t *testing.T)
func TestUserService_GetUser(t *testing.T)
func TestUserService_ListUsers(t *testing.T)

// Integration Tests
func TestUserAPI_CreateUser(t *testing.T)
func TestUserAPI_GetUser(t *testing.T)
func TestUserAPI_ListUsers(t *testing.T)
```

## Docker Configuration
```dockerfile
FROM golang:1.21-alpine
WORKDIR /app
COPY go.* ./
RUN go mod download
COPY . .
RUN go build -o main ./cmd/api
EXPOSE 8080
CMD ["./main"]
```

## Environment Variables
```
MONGODB_URI=mongodb://localhost:27017
MONGODB_DATABASE=userdb
SERVER_PORT=8080
ENVIRONMENT=development
LOG_LEVEL=info
```

## Monitoring & Logging
- Prometheus metrics
- Structured logging (JSON format)
- Request tracing
- Health check endpoint
