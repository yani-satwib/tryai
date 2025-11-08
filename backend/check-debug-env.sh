#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Function to check command existence
check_command() {
    if command -v $1 >/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $2"
        return 0
    else
        echo -e "${RED}✗${NC} $2"
        return 1
    fi
}

# Function to check port availability
check_port() {
    if ! lsof -i :$1 >/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} Port $1 is available"
        return 0
    else
        echo -e "${RED}✗${NC} Port $1 is in use"
        return 1
    fi
}

echo "Checking debugging environment..."
echo "================================"

# Check Go installation
GO_VERSION=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
if [ ! -z "$GO_VERSION" ]; then
    echo -e "${GREEN}✓${NC} Go installation: $GO_VERSION"
else
    echo -e "${RED}✗${NC} Go not found"
    exit 1
fi

# Check Delve debugger
DLV_VERSION=$(dlv version 2>/dev/null | head -n 1)
if [ ! -z "$DLV_VERSION" ]; then
    echo -e "${GREEN}✓${NC} Delve debugger: $DLV_VERSION"
else
    echo -e "${RED}✗${NC} Delve debugger not found"
    echo "Install with: go install github.com/go-delve/delve/cmd/dlv@latest"
    exit 1
fi

# Check Docker
if docker info >/dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Docker is running"
else
    echo -e "${RED}✗${NC} Docker is not running"
    exit 1
fi

# Check required ports
check_port 8080 # API port
check_port 2345 # Debug port
check_port 27017 # MongoDB port

# Check environment variables
echo -e "\nChecking environment variables..."
ENV_FILE=".env"
if [ -f "$ENV_FILE" ]; then
    echo -e "${GREEN}✓${NC} .env file exists"
    # Check required variables
    required_vars=("MONGODB_URI" "MONGODB_DATABASE" "SERVER_PORT")
    for var in "${required_vars[@]}"; do
        if grep -q "^${var}=" "$ENV_FILE"; then
            echo -e "${GREEN}✓${NC} $var is set"
        else
            echo -e "${RED}✗${NC} $var is missing"
        fi
    done
else
    echo -e "${RED}✗${NC} .env file not found"
fi

# Summary
echo -e "\nEnvironment check complete!"
