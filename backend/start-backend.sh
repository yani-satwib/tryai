#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting Backend Service...${NC}"

# Change to the script directory
cd "$(dirname "$0")"

# Check if docker is running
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

# Start backend service
echo -e "${YELLOW}Starting backend service...${NC}"
docker-compose up -d backend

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
    if check_endpoint "http://localhost:8080/swagger/" || check_endpoint "http://localhost:8080/swagger/index.html"; then
        echo -e "${GREEN}API documentation is available!${NC}"
        echo -e "\n${GREEN}✅ Service is fully operational!${NC}"
        echo -e "${GREEN}➜ Service URL: http://localhost:8080${NC}"
        echo -e "${GREEN}➜ API Documentation: http://localhost:8080/swagger${NC}"
        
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
