#!/usr/bin/env pwsh

param (
    [string]$Version = "latest",
    [string]$ImageName = "backend-backend"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "🚀 Building backend service..." -ForegroundColor Blue

# Function to handle errors
function Write-Error {
    param($ErrorMessage)
    Write-Host "❌ Error: $ErrorMessage" -ForegroundColor Red
    exit 1
}

# Verify required tools
try {
    Write-Host "🔍 Checking required tools..." -ForegroundColor Yellow
    go version | Out-Null
    docker version | Out-Null
}
catch {
    Write-Error "Required tools (Go or Docker) are not installed or not in PATH"
}

# Build Go application locally first to catch any build errors
Write-Host "🔨 Building Go application..." -ForegroundColor Yellow
try {
    go build -v ./cmd/api
    if ($LASTEXITCODE -ne 0) {
        throw "Go build failed"
    }
    Remove-Item -Path "api.exe" -ErrorAction SilentlyContinue
}
catch {
    Write-Error "Failed to build Go application: $_"
}

# Build Docker image
Write-Host "🐳 Building Docker image..." -ForegroundColor Yellow
try {
    $fullImageName = "${ImageName}:${Version}"
    docker build -t $fullImageName .
    if ($LASTEXITCODE -ne 0) {
        throw "Docker build failed"
    }
    
    # Also tag as latest if version is specified
    if ($Version -ne "latest") {
        docker tag $fullImageName "${ImageName}:latest"
    }
}
catch {
    Write-Error "Failed to build Docker image: $_"
}

Write-Host "✅ Build completed successfully!" -ForegroundColor Green
Write-Host "Image created: $fullImageName" -ForegroundColor Cyan

# Print next steps
Write-Host "`n📝 Next steps:" -ForegroundColor Yellow
Write-Host "  1. Run the container:" -ForegroundColor Yellow
Write-Host "     docker run -p 8080:8080 $fullImageName" -ForegroundColor White
Write-Host "  2. Access API documentation:" -ForegroundColor Yellow
Write-Host "     http://localhost:8080/swagger" -ForegroundColor White
Write-Host "  3. Push to registry (if needed):" -ForegroundColor Yellow
Write-Host "     docker push $fullImageName" -ForegroundColor White
