#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default configuration
MODE="docker"  # docker or local
PORT=8080
ENV="development"
BUILD_ONLY=false

# Handle script arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -m|--mode)
      MODE="$2"
      shift 2
      ;;
    -p|--port)
      PORT="$2"
      shift 2
      ;;
    -e|--env)
      ENV="$2"
      shift 2
      ;;
    --build-only)
      BUILD_ONLY=true
      shift
      ;;
    *)
      echo -e "${RED}Unknown parameter: $1${NC}"
      exit 1
      ;;
  esac
done

echo -e "${BLUE}🚀 Starting Backend Service (${MODE} mode)...${NC}"

# Change to the script directory
cd "$(dirname "$0")"

# Check requirements based on mode
if [ "$MODE" = "docker" ]; then
    if ! docker info > /dev/null 2>&1; then
        echo -e "${RED}Docker is not running. Please start Docker and try again.${NC}"
        exit 1
    fi

    # Stop existing backend container if it exists
    if docker ps -a --format '{{.Names}}' | grep -q "^backend-backend$"; then
        echo -e "${YELLOW}Stopping existing backend container...${NC}"
        docker-compose stop backend
        docker-compose rm -f backend
    fi

    # Start backend service in docker mode
    echo -e "${YELLOW}Starting backend service in Docker...${NC}"
    docker-compose up -d backend
else
    # Local mode requirements
    if ! command -v go &> /dev/null; then
        echo -e "${RED}Go is not installed or not in PATH${NC}"
        exit 1
    fi

    if ! command -v swag &> /dev/null; then
        echo -e "${YELLOW}⚠️  swag is not installed, installing...${NC}"
        if ! go install github.com/swaggo/swag/cmd/swag@latest; then
            echo -e "${RED}Failed to install swag${NC}"
            exit 1
        fi
    fi

    # Generate Swagger documentation
    echo -e "${YELLOW}📚 Generating Swagger documentation...${NC}"
    if ! swag init -g cmd/api/main.go -o docs; then
        echo -e "${RED}Failed to generate Swagger documentation${NC}"
        exit 1
    fi

    # Create bin directory if it doesn't exist
    mkdir -p bin

    # Build the application
    echo -e "${YELLOW}🔨 Building application...${NC}"
    if ! go build -o bin/api ./cmd/api; then
        echo -e "${RED}Failed to build application${NC}"
        exit 1
    fi

    if [ "$BUILD_ONLY" = true ]; then
        echo -e "${GREEN}✅ Build completed successfully!${NC}"
        exit 0
    fi

    # Start the service in local mode
    echo -e "${GREEN}🌟 Starting service locally on port ${PORT}...${NC}"
    PORT=${PORT} ENV=${ENV} ./bin/api &
    LOCAL_PID=$!
fi

# Cleanup function for local mode
cleanup_local() {
    if [ -n "${LOCAL_PID}" ]; then
        echo -e "\n${YELLOW}📥 Stopping local service...${NC}"
        kill ${LOCAL_PID} 2>/dev/null
        echo -e "${GREEN}✅ Service stopped${NC}"
    fi
    exit 0
}

# Trap SIGTERM and SIGINT for local mode
if [ "$MODE" = "local" ]; then
    trap cleanup_local SIGTERM SIGINT
fi

# Function to check endpoint availability
check_endpoint() {
    local url=$1
    curl -s -f "$url" > /dev/null 2>&1
    return $?
}

# Wait for backend to be ready
echo -e "${YELLOW}Waiting for backend service to be ready...${NC}"
attempt=1
max_attempts=30

# First, wait for the health endpoint
while [ $attempt -le $max_attempts ]; do
    if check_endpoint "http://localhost:8080/health"; then
        echo -e "${GREEN}\nHealth check passed!${NC}"
        break
    fi
    echo -n "."
    sleep 1
    ((attempt++))

    if [ $attempt -gt $max_attempts ]; then
        echo -e "\n${RED}Timeout waiting for backend service to start${NC}"
        echo -e "${YELLOW}Please check the logs using: docker-compose logs backend${NC}"
        exit 1
    fi
done

# Then check for API docs availability
echo -e "${YELLOW}Checking API documentation...${NC}"
attempt=1

while [ $attempt -le $max_attempts ]; do
    if check_endpoint "http://localhost:${PORT}/apidocs/index.html"; then
        echo -e "${GREEN}API documentation is available!${NC}"
        echo -e "\n${GREEN}✅ Service is fully operational!${NC}"
        echo -e "${GREEN}➜ Service URL: http://localhost:${PORT}${NC}"
        echo -e "${GREEN}➜ API Documentation: http://localhost:${PORT}/apidocs/index.html${NC}"
        
        # Try to open the API docs in the default browser
        if command -v xdg-open > /dev/null; then
            xdg-open "http://localhost:8080/swagger" > /dev/null 2>&1 || true
        elif command -v open > /dev/null; then
            open "http://localhost:8080/swagger" > /dev/null 2>&1 || true
        elif command -v start > /dev/null; then
            start "http://localhost:8080/swagger" > /dev/null 2>&1 || true
        fi
        
        exit 0
    fi
    echo -n "."
    sleep 1
    ((attempt++))
done

echo -e "\n${RED}Warning: API documentation is not accessible${NC}"
echo -e "${YELLOW}The service is running but the API docs might not be properly mounted.${NC}"
echo -e "${YELLOW}Please check:${NC}"
echo -e "1. The api-docs directory is present in the backend folder"
echo -e "2. The Dockerfile correctly copies the api-docs directory"
echo -e "3. The logs: docker-compose logs backend"
exit 1
