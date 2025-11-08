# PowerShell script to start MongoDB service

# Colors for output
$Green = "`e[32m"
$Yellow = "`e[33m"
$Reset = "`e[0m"

Write-Host "${Yellow}Starting MongoDB Service...${Reset}"

# Change to the script directory
Set-Location $PSScriptRoot

# Check if docker is running
try {
    docker info | Out-Null
} catch {
    Write-Host "Docker is not running. Please start Docker and try again."
    exit 1
}

# Stop existing MongoDB container if it exists
if (docker ps -a --format '{{.Names}}' | Select-String -Pattern "^backend-mongodb$") {
    Write-Host "Stopping existing MongoDB container..."
    docker-compose stop mongodb
    docker-compose rm -f mongodb
}

# Start MongoDB
Write-Host "${Yellow}Starting MongoDB...${Reset}"
docker-compose up -d mongodb

# Wait for MongoDB to be ready
Write-Host "${Yellow}Waiting for MongoDB to be ready...${Reset}"
$attempt = 1
$maxAttempts = 30

while ($attempt -le $maxAttempts) {
    try {
        docker exec backend-mongodb mongosh --eval "db.adminCommand('ping')" | Out-Null
        Write-Host "${Green}MongoDB is up and running!${Reset}"
        Write-Host "${Green}MongoDB available at: mongodb://localhost:27017${Reset}"
        exit 0
    } catch {
        Write-Host "." -NoNewline
        Start-Sleep -Seconds 1
        $attempt++
    }
}

Write-Host "`nTimeout waiting for MongoDB to start"
Write-Host "Please check the logs using: docker-compose logs mongodb"
exit 1
