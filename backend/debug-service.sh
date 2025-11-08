#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting Backend Service in Debug Mode...${NC}"

# Change to the script directory
cd "$(dirname "$0")"

# Build the application with debug information
echo -e "${YELLOW}Building application with debug information...${NC}"
go build -gcflags="all=-N -l" -o debug_main ./cmd/api

# Run the application with delve
echo -e "${YELLOW}Starting delve debugger...${NC}"
dlv --listen=:2345 --headless=true --api-version=2 --accept-multiclient exec ./debug_main
