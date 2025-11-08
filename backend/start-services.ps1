# PowerShell script to start the user management system services

# Colors for output
$Green = "`e[32m"
$Yellow = "`e[33m"
$Reset = "`e[0m"

Write-Host "${Yellow}Starting User Management System Services...${Reset}"

# Change to the script directory
Set-Location $PSScriptRoot

# Check if docker is running
try {
    docker info | Out-Null
} catch {
    Write-Host "Docker is not running. Please start Docker and try again."
    exit 1
}

# Function to check if a container is running
function Test-Container {
    param (
        [string]$containerName
    )
    return (docker ps --format '{{.Names}}' | Select-String -Pattern "^$containerName$").Length -gt 0
}

# Stop existing containers if they exist
Write-Host "${Yellow}Checking for existing containers...${Reset}"
if (Test-Container "backend-backend" -or Test-Container "backend-mongodb") {
    Write-Host "Stopping existing containers..."
    docker-compose down
}

# Remove existing volumes if they exist
Write-Host "${Yellow}Cleaning up old volumes...${Reset}"
docker volume rm backend_mongodb_data 2>$null

# Build and start the containers
Write-Host "${Yellow}Building and starting services...${Reset}"
docker-compose up --build -d

# Wait for services to be ready
Write-Host "${Yellow}Waiting for services to be ready...${Reset}"
$attempt = 1
$maxAttempts = 30

while ($attempt -le $maxAttempts) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/health" -Method GET -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "${Green}All services are up and running!${Reset}"
            Write-Host "${Green}Services available at:${Reset}"
            Write-Host "Backend API: http://localhost:8080"
            Write-Host "MongoDB: mongodb://localhost:27017"
            exit 0
        }
    } catch {
        Write-Host "." -NoNewline
    }
    Start-Sleep -Seconds 1
    $attempt++
}

Write-Host "`nTimeout waiting for services to start"
Write-Host "Please check the logs using: docker-compose logs"
exit 1
