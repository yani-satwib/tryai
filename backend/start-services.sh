#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting User Management System Services...${NC}"

# Change to the backend directory
cd "$(dirname "$0")"

# Check if docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Docker is not running. Please start Docker and try again."
    exit 1
fi

# Function to check if a container is running
check_container() {
    docker ps --format '{{.Names}}' | grep -q "^$1$"
}

# Stop existing containers if they exist
echo -e "${YELLOW}Checking for existing containers...${NC}"
if check_container "sampleapp-backend" || check_container "sampleapp-mongodb"; then
    echo "Stopping existing containers..."
    docker-compose down
fi

# Remove existing volumes if they exist
echo -e "${YELLOW}Cleaning up old volumes...${NC}"
docker volume rm sampleapp_mongodb_data 2>/dev/null || true

# Build and start the containers
echo -e "${YELLOW}Building and starting services...${NC}"
docker-compose up --build -d

# Wait for services to be ready
echo -e "${YELLOW}Waiting for services to be ready...${NC}"
attempt=1
max_attempts=30

while [ $attempt -le $max_attempts ]; do
    if curl -s http://localhost:8080/health > /dev/null; then
        echo -e "${GREEN}All services are up and running!${NC}"
        echo -e "${GREEN}Services available at:${NC}"
        echo -e "Backend API: http://localhost:8080"
        echo -e "MongoDB: mongodb://localhost:27017"
        exit 0
    fi
    echo -n "."
    sleep 1
    ((attempt++))
done

echo -e "\nTimeout waiting for services to start"
echo "Please check the logs using: docker-compose logs"
exit 1
