# User Management System - Backend Service

## Overview
This is the backend service for the User Management System, built with Go and Gin framework. It provides RESTful APIs for managing user data, with MongoDB as the database.

## Technology Stack
- Go 1.21+
- Gin-Gonic Framework
- MongoDB 7.0
- Docker & Docker Compose

## Project Structure
```
backend/
├── cmd/
│   └── api/
│       └── main.go          # Application entry point
├── internal/
│   ├── api/
│   │   ├── handlers/        # HTTP request handlers
│   │   ├── middleware/      # Custom middleware
│   │   └── router.go        # API route definitions
│   ├── config/             # Configuration management
│   ├── domain/             # Domain models
│   ├── repository/         # Data access layer
│   └── service/            # Business logic layer
├── pkg/                    # Shared packages
├── docker/                 # Docker configurations
│   └── mongodb/
│       ├── Dockerfile
│       └── init-mongo.js
├── Dockerfile             # Backend service Dockerfile
├── docker-compose.yml     # Service orchestration
├── .env                   # Environment configuration
├── go.mod                 # Go module file
├── go.sum                 # Go module checksum
├── start-services.sh      # Unix/Linux startup script
└── start-services.ps1     # Windows startup script
```

## Prerequisites
- Go 1.21 or higher
- Docker and Docker Compose
- Git

## Getting Started

### Local Development Setup

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd backend
   ```

2. Install dependencies:
   ```bash
   go mod download
   ```

3. Set up environment variables:
   - Copy the example .env file:
     ```bash
     cp .env.example .env
     ```
   - Modify the values in .env as needed

### Running the Service

#### Using Docker (Recommended)

Windows:
```powershell
.\start-services.ps1
```

Unix/Linux:
```bash
chmod +x start-services.sh
./start-services.sh
```

This will:
- Build and start both the backend service and MongoDB
- Set up the required network and volumes
- Initialize the database
- Perform health checks

#### Manual Setup

1. Start MongoDB:
   ```bash
   docker-compose up mongodb -d
   ```

2. Start the backend service:
   ```bash
   docker-compose up backend -d
   ```

### API Endpoints

#### Users
- Create User
  ```
  POST /api/v1/users
  Body: {
    "username": "string",
    "avatar": "string"
  }
  ```

- List Users
  ```
  GET /api/v1/users
  ```

- Get User
  ```
  GET /api/v1/users/:id
  ```

For detailed API examples and curl commands, see [API Examples Documentation](doc/api-examples.md)

### Testing

Run unit tests:
```bash
go test ./...
```

Run with coverage:
```bash
go test ./... -cover
```

### Docker Configuration

The service uses three Docker components:

1. Backend Service
   - Port: 8080
   - Environment variables from .env file

2. MongoDB
   - Port: 27017
   - Credentials defined in docker/mongodb/init-mongo.js
   - Persistent volume for data storage

### Environment Variables
```
MONGODB_URI=mongodb://localhost:27017
MONGODB_DATABASE=userdb
SERVER_PORT=8080
ENVIRONMENT=development
LOG_LEVEL=info
```

### Logging Configuration

The application uses structured logging with Logrus. Log levels can be configured through environment variables or programmatically.

#### Available Log Levels (from most to least verbose):
- trace
- debug
- info (default)
- warn
- error
- fatal
- panic

#### Setting Log Level

1. Through environment variable:
   ```
   LOG_LEVEL=debug
   ```

2. Programmatically:
   ```go
   logrus.SetLevel(logrus.DebugLevel)
   ```

#### Log Formats

1. JSON Format (default):
   ```json
   {
     "level": "info",
     "msg": "Success",
     "request_id": "123e4567-e89b-12d3-a456-426614174000",
     "client_ip": "127.0.0.1",
     "method": "GET",
     "path": "/api/v1/users",
     "status_code": 200,
     "duration": "1.234s"
   }
   ```

2. Text Format (for development):
   ```go
   logrus.SetFormatter(&logrus.TextFormatter{
       FullTimestamp: true,
   })
   ```

#### Custom Fields
Common fields included in logs:
- request_id: Unique identifier for each request
- client_ip: Client's IP address
- method: HTTP method
- path: Request path
- status_code: Response status code
- duration: Request processing time
- user_agent: Client's user agent
- size: Response size

| Variable | Description | Default |
|----------|-------------|---------|
| SERVER_PORT | HTTP server port | 8080 |
| ENVIRONMENT | Runtime environment | development |
| MONGODB_URI | MongoDB connection string | mongodb://app_user:app_password@mongodb:27017/userdb |
| MONGODB_DATABASE | MongoDB database name | userdb |
| LOG_LEVEL | Logging level | debug |
| ALLOWED_ORIGINS | CORS allowed origins | http://localhost:3000 |

### Development

1. Code Structure
   - Follow standard Go project layout
   - Use dependency injection
   - Implement interface-based design
   - Follow clean architecture principles

2. Error Handling
   - Use domain-specific errors
   - Implement middleware for error responses
   - Log errors with context

3. Testing
   - Unit tests for business logic
   - Integration tests for API endpoints
   - Mock external dependencies

### Maintenance

1. Logging
   - Structured logging (JSON format)
   - Request/Response logging
   - Error tracking

2. Monitoring
   - Health check endpoint (/health)
   - Basic metrics
   - Response time tracking

### Debugging

#### Prerequisites
1. Install Delve debugger:
   ```bash
   go install github.com/go-delve/delve/cmd/dlv@latest
   ```
2. Install Go extension for VS Code
3. Ensure the debugger is in your PATH

#### Steps to Debug

1. Start MongoDB (in a separate terminal):
   
   Windows:
   ```powershell
   .\start-database.ps1
   ```
   
   Unix/Linux:
   ```bash
   chmod +x start-database.sh
   ./start-database.sh
   ```

2. Start the backend service in debug mode (in a separate terminal):
   
   Windows:
   ```powershell
   .\debug-service.ps1
   ```
   
   Unix/Linux:
   ```bash
   chmod +x debug-service.sh
   ./debug-service.sh
   ```

3. In VS Code:
   - Open the Debug view (Ctrl+Shift+D)
   - Select "Debug Backend" from the configuration dropdown
   - Press F5 or click the green play button to attach the debugger

#### Debugging Features
- Set breakpoints by clicking the gutter or pressing F9
- Step through code (F10, F11)
- Inspect variables in the DEBUG CONSOLE
- View call stack and variables in the debug sidebar
- Hot reload: Changes will be reflected after rebuilding

#### Troubleshooting Debug Mode
1. If the debugger won't connect:
   - Ensure MongoDB is running
   - Check if port 2345 is available
   - Verify Delve is installed correctly

2. If breakpoints aren't hit:
   - Ensure source code paths match
   - Rebuild the application
   - Check the DEBUG CONSOLE for errors

### Contributing
1. Fork the repository
2. Create a feature branch
3. Commit changes
4. Push to the branch
5. Create a Pull Request

### Troubleshooting

1. Service won't start
   - Check Docker daemon is running
   - Verify port availability
   - Check logs: `docker-compose logs`

2. Database connection issues
   - Verify MongoDB is running
   - Check connection string
   - Verify network connectivity

3. API errors
   - Check request format
   - Verify authentication
   - Check server logs

### Run backend
Run in Docker mode (default):
./start-backend.sh                        # Uses Docker Compose
./start-backend.sh -m docker              # Explicit Docker mode

Run in local mode:
./start-backend.sh -m local               # Run locally
./start-backend.sh -m local -p 3000       # Run on different port
./start-backend.sh -m local --build-only  # Just build, don't run

## License
[MIT License](LICENSE)
