#!/bin/bash

# Default values
VERSION="latest"
IMAGE_NAME="backend-backend"

# Text colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Handle script arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -v|--version)
      VERSION="$2"
      shift 2
      ;;
    -n|--name)
      IMAGE_NAME="$2"
      shift 2
      ;;
    *)
      echo -e "${RED}Unknown parameter: $1${NC}"
      exit 1
      ;;
  esac
done

# Error handling function
error_exit() {
    echo -e "${RED}❌ Error: $1${NC}" >&2
    exit 1
}

# Check if required tools are installed
check_requirements() {
    echo -e "${YELLOW}🔍 Checking required tools...${NC}"
    
    if ! command -v go &> /dev/null; then
        error_exit "Go is not installed or not in PATH"
    fi
    
    if ! command -v docker &> /dev/null; then
        error_exit "Docker is not installed or not in PATH"
    fi

    if ! command -v swag &> /dev/null; then
        echo -e "${YELLOW}⚠️  swag is not installed, installing...${NC}"
        if ! go install github.com/swaggo/swag/cmd/swag@latest; then
            error_exit "Failed to install swag"
        fi
    fi
}

echo -e "${BLUE}🚀 Building backend service...${NC}"

# Check requirements
check_requirements

# Generate Swagger documentation
echo -e "${YELLOW}📚 Generating Swagger documentation...${NC}"
if ! swag init -g cmd/api/main.go -o docs; then
    error_exit "Failed to generate Swagger documentation"
fi

# Build Go application locally first to catch any build errors
echo -e "${YELLOW}🔨 Building Go application...${NC}"
if ! go build -v ./cmd/api; then
    error_exit "Failed to build Go application"
fi

# Clean up the test build
rm -f api

# Build Docker image
echo -e "${YELLOW}🐳 Building Docker image...${NC}"
FULL_IMAGE_NAME="${IMAGE_NAME}:${VERSION}"

if ! docker build -t "${FULL_IMAGE_NAME}" .; then
    error_exit "Failed to build Docker image"
fi

# Tag as latest if version is specified
if [ "$VERSION" != "latest" ]; then
    docker tag "${FULL_IMAGE_NAME}" "${IMAGE_NAME}:latest"
fi

# Success message
echo -e "${GREEN}✅ Build completed successfully!${NC}"
echo -e "${CYAN}Image created: ${FULL_IMAGE_NAME}${NC}"

# Print next steps
echo -e "\n${YELLOW}📝 Next steps:${NC}"
echo -e "${YELLOW}  1. Run the container:${NC}"
echo -e "     docker run -p 8080:8080 ${FULL_IMAGE_NAME}"
echo -e "${YELLOW}  2. Access API documentation:${NC}"
echo -e "     http://localhost:8080/apidocs/index.html"
echo -e "${YELLOW}  3. Push to registry (if needed):${NC}"
echo -e "     docker push ${FULL_IMAGE_NAME}"
