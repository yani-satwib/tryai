# API Documentation

This document provides detailed examples of how to interact with the User Management System API using curl commands.

## Base URL
```
http://localhost:8080/api/v1
```

## API Endpoints

### 1. Create User

Create a new user with a username and avatar.

```bash
# Create a new user
curl -X POST http://localhost:8080/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{
    "username": "johndoe",
    "avatar": "https://example.com/avatar.jpg"
  }'

# Example Response
{
  "user": {
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "username": "johndoe",
    "avatar": "https://example.com/avatar.jpg",
    "created_at": "2025-11-04T10:00:00Z",
    "updated_at": "2025-11-04T10:00:00Z"
  }
}
```

### 2. Get User

Retrieve a specific user by their ID.

```bash
# Get user by ID
curl -X GET http://localhost:8080/api/v1/users/123e4567-e89b-12d3-a456-426614174000

# Example Response
{
  "user": {
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "username": "johndoe",
    "avatar": "https://example.com/avatar.jpg",
    "created_at": "2025-11-04T10:00:00Z",
    "updated_at": "2025-11-04T10:00:00Z"
  }
}

# Example Response (User Not Found)
{
  "error": "User not found"
}
```

### 3. List Users

Retrieve a list of all users.

```bash
# Get all users
curl -X GET http://localhost:8080/api/v1/users

# Example Response
{
  "users": [
    {
      "id": "123e4567-e89b-12d3-a456-426614174000",
      "username": "johndoe",
      "avatar": "https://example.com/avatar.jpg",
      "created_at": "2025-11-04T10:00:00Z",
      "updated_at": "2025-11-04T10:00:00Z"
    },
    {
      "id": "987fcdeb-51d3-12a4-b456-426614174000",
      "username": "janedoe",
      "avatar": "https://example.com/avatar2.jpg",
      "created_at": "2025-11-04T11:00:00Z",
      "updated_at": "2025-11-04T11:00:00Z"
    }
  ]
}
```

### 4. Health Check

Check if the API is running.

```bash
# Check API health
curl -X GET http://localhost:8080/health

# Example Response
{
  "status": "ok"
}
```

## Common HTTP Status Codes

- `200 OK`: Request successful
- `201 Created`: Resource created successfully
- `400 Bad Request`: Invalid request payload
- `404 Not Found`: Resource not found
- `500 Internal Server Error`: Server error

## Testing with Windows PowerShell

If you're using Windows PowerShell, you'll need to use slightly different syntax:

```powershell
# Create User
Invoke-RestMethod -Method Post -Uri "http://localhost:8080/api/v1/users" `
  -Headers @{"Content-Type"="application/json"} `
  -Body '{
    "username": "johndoe",
    "avatar": "https://example.com/avatar.jpg"
  }'

# Get User
Invoke-RestMethod -Method Get -Uri "http://localhost:8080/api/v1/users/123e4567-e89b-12d3-a456-426614174000"

# List Users
Invoke-RestMethod -Method Get -Uri "http://localhost:8080/api/v1/users"

# Health Check
Invoke-RestMethod -Method Get -Uri "http://localhost:8080/health"
```

## Using with HTTPie

If you prefer using HTTPie, here are the equivalent commands:

```bash
# Create User
http POST http://localhost:8080/api/v1/users \
  username=johndoe \
  avatar=https://example.com/avatar.jpg

# Get User
http GET http://localhost:8080/api/v1/users/123e4567-e89b-12d3-a456-426614174000

# List Users
http GET http://localhost:8080/api/v1/users

# Health Check
http GET http://localhost:8080/health
```

## Error Responses

Example error responses you might encounter:

```json
// Invalid request payload
{
  "error": "Key: 'CreateUserRequest.Username' Error:Field validation for 'Username' failed on the 'required' tag"
}

// User not found
{
  "error": "User not found"
}

// Server error
{
  "error": "Internal server error"
}
```
