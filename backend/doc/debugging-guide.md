# Debugging Guide - User Management System Backend

## Table of Contents
1. [Setup and Prerequisites](#setup-and-prerequisites)
2. [Available Debug Scripts](#available-debug-scripts)
3. [Basic Debugging Workflow](#basic-debugging-workflow)
4. [Common Debugging Scenarios](#common-debugging-scenarios)
5. [Advanced Debugging Techniques](#advanced-debugging-techniques)
6. [Troubleshooting](#troubleshooting)

## Setup and Prerequisites

### Required Tools
1. Go 1.21 or higher
2. Delve debugger
3. Visual Studio Code
4. Go extension for VS Code
5. Docker and Docker Compose

### Installation Steps

1. Install Delve debugger:
   ```bash
   # Using go install
   go install github.com/go-delve/delve/cmd/dlv@latest

   # Verify installation
   dlv version
   ```

2. Install VS Code Go extension:
   - Open VS Code
   - Press Ctrl+P
   - Run: `ext install golang.go`

3. Configure Go extension settings:
   ```json
   {
     "go.delveConfig": {
       "debugAdapter": "dlv-dap",
       "showGlobalVariables": true
     }
   }
   ```

## Available Debug Scripts

### Database Scripts
1. `start-database.sh`/`start-database.ps1`
   - Starts MongoDB in isolation
   - Creates necessary volumes
   - Initializes database with test data

2. `debug-service.sh`/`debug-service.ps1`
   - Builds application with debug symbols
   - Starts delve debugger
   - Enables remote debugging

3. `check-debug-env.sh`/`check-debug-env.ps1` (New)
   - Verifies all necessary tools are installed
   - Checks port availability
   - Validates environment setup

4. `reset-debug.sh`/`reset-debug.ps1` (New)
   - Cleans up debug artifacts
   - Resets database to initial state
   - Restarts debug session

## Basic Debugging Workflow

### 1. Start MongoDB
```bash
# Unix/Linux
./start-database.sh

# Windows
.\start-database.ps1
```

Expected output:
```
Starting MongoDB Service...
Stopping existing MongoDB container...
Starting MongoDB...
Waiting for MongoDB to be ready...
MongoDB is up and running!
MongoDB available at: mongodb://localhost:27017
```

### 2. Start Debug Server
```bash
# Unix/Linux
./debug-service.sh

# Windows
.\debug-service.ps1
```

Expected output:
```
Starting Backend Service in Debug Mode...
Building application with debug information...
Starting delve debugger...
API server listening at: [::]:2345
```

### 3. Attach VS Code Debugger
1. Open Command Palette (Ctrl+Shift+P)
2. Type "Debug: Start Debugging" or press F5
3. Select "Debug Backend" configuration

## Common Debugging Scenarios

### 1. Debug User Creation Flow

1. Set breakpoints:
   - `handlers/user.go`: CreateUser function entry
   - `service/user.go`: CreateUser service method
   - `repository/mongodb/user.go`: Create method

2. Make API request:
   ```bash
   curl -X POST http://localhost:8080/api/v1/users \
     -H "Content-Type: application/json" \
     -d '{
       "username": "debuguser",
       "avatar": "https://example.com/avatar.jpg"
     }'
   ```

3. Observe in debugger:
   - Request payload validation
   - UUID generation
   - Database operation
   - Response formation

### 2. Debug Database Connection Issues

1. Set breakpoints:
   - `main.go`: MongoDB connection initialization
   - `repository/mongodb/user.go`: Collection operations

2. Watch variables:
   - MongoDB connection string
   - Database client status
   - Error objects

### 3. Debug Request Middleware

1. Set breakpoints in middleware:
   - CORS middleware
   - Logger middleware
   - Request ID middleware

2. Make API request with custom headers:
   ```bash
   curl -X GET http://localhost:8080/api/v1/users \
     -H "Origin: http://localhost:3000" \
     -H "X-Request-ID: debug-123"
   ```

## Advanced Debugging Techniques

### 1. Using Conditional Breakpoints
1. Right-click on the gutter
2. Select "Add Conditional Breakpoint"
3. Example conditions:
   ```go
   len(users) > 10  // Break when user count exceeds 10
   err != nil       // Break on errors
   user.ID == "specific-id"  // Break for specific user
   ```

### 2. Using Debug Console
1. Evaluate expressions:
   ```go
   // Print current user
   user

   // Check error details
   err.Error()

   // Inspect slice length
   len(users)
   ```

2. Call functions:
   ```go
   // Generate new UUID
   uuid.New().String()
   ```

### 3. Using Debug Logpoints
1. Right-click gutter
2. Add Logpoint
3. Example messages:
   ```
   User created: {username}
   Error occurred: {err.Error()}
   Request received from: {c.Request.RemoteAddr}
   ```

## Troubleshooting

### Common Issues and Solutions

1. Debugger won't connect
   ```bash
   # Check if debug port is in use
   netstat -ano | findstr :2345  # Windows
   lsof -i :2345  # Unix/Linux

   # Kill process if needed
   ./reset-debug.sh
   ```

2. Breakpoints not hitting
   ```bash
   # Rebuild with debug symbols
   go build -gcflags="all=-N -l" ./...

   # Verify source paths
   dlv debug --check-go-version=false
   ```

3. Database connection issues
   ```bash
   # Check MongoDB status
   docker-compose ps
   docker-compose logs mongodb

   # Reset database
   ./reset-debug.sh --db-only
   ```

### Debug Environment Verification
```bash
# Run environment check
./check-debug-env.sh

# Expected output:
✓ Go installation: 1.21.0
✓ Delve debugger: 1.21.0
✓ Docker running
✓ Required ports available
✓ Environment variables set
```
