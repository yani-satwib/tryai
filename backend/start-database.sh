#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting MongoDB Service...${NC}"

# Change to the script directory
cd "$(dirname "$0")"

# Check if docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Docker is not running. Please start Docker and try again."
    exit 1
fi

# Stop existing MongoDB container if it exists
if docker ps -a --format '{{.Names}}' | grep -q "^sampleapp-mongodb$"; then
    echo "Stopping existing MongoDB container..."
    docker-compose stop mongodb
    docker-compose rm -f mongodb
fi

# Start MongoDB
echo -e "${YELLOW}Starting MongoDB...${NC}"
docker-compose up -d mongodb

# Wait for MongoDB to be ready
echo -e "${YELLOW}Waiting for MongoDB to be ready...${NC}"
attempt=1
max_attempts=30

while [ $attempt -le $max_attempts ]; do
    if docker exec sampleapp-mongodb mongosh --eval "db.adminCommand('ping')" > /dev/null 2>&1; then
        echo -e "${GREEN}MongoDB is up and running!${NC}"
        echo -e "${GREEN}MongoDB available at: mongodb://localhost:27017${NC}"
        exit 0
    fi
    echo -n "."
    sleep 1
    ((attempt++))
done

echo -e "\nTimeout waiting for MongoDB to start"
echo "Please check the logs using: docker-compose logs mongodb"
exit 1
