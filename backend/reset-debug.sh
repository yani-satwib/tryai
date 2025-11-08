#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Function to display usage
usage() {
    echo "Usage: $0 [OPTIONS]"
    echo "Options:"
    echo "  --db-only    Only reset the database"
    echo "  --help       Display this help message"
}

# Process command line arguments
DB_ONLY=false
for arg in "$@"; do
    case $arg in
        --db-only)
            DB_ONLY=true
            shift
            ;;
        --help)
            usage
            exit 0
            ;;
    esac
done

echo -e "${YELLOW}Resetting debug environment...${NC}"

# Change to script directory
cd "$(dirname "$0")"

# Stop existing containers
echo "Stopping containers..."
docker-compose down

# Remove debug binary
if [ "$DB_ONLY" = false ]; then
    echo "Removing debug artifacts..."
    rm -f debug_main
    rm -f debug_main.exe
fi

# Clean up MongoDB data
echo "Cleaning MongoDB data..."
docker volume rm sampleapp_mongodb_data 2>/dev/null || true

# Kill any existing debug processes
if [ "$DB_ONLY" = false ]; then
    echo "Killing debug processes..."
    pkill -f "dlv"
    pkill -f "debug_main"
fi

# Start MongoDB
echo "Starting fresh MongoDB instance..."
./start-database.sh

if [ "$DB_ONLY" = false ]; then
    # Start debug server
    echo "Starting fresh debug session..."
    ./debug-service.sh
fi

echo -e "${GREEN}Reset complete!${NC}"
