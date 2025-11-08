# PowerShell script to reset debug environment

# Colors for output
$Green = "`e[32m"
$Red = "`e[31m"
$Yellow = "`e[33m"
$Reset = "`e[0m"

# Function to display usage
function Show-Usage {
    Write-Host "Usage: $($MyInvocation.MyCommand.Name) [OPTIONS]"
    Write-Host "Options:"
    Write-Host "  -DbOnly    Only reset the database"
    Write-Host "  -Help      Display this help message"
}

# Process command line arguments
param (
    [switch]$DbOnly,
    [switch]$Help
)

if ($Help) {
    Show-Usage
    exit 0
}

Write-Host "${Yellow}Resetting debug environment...${Reset}"

# Change to script directory
Set-Location $PSScriptRoot

# Stop existing containers
Write-Host "Stopping containers..."
docker-compose down

# Remove debug binary
if (!$DbOnly) {
    Write-Host "Removing debug artifacts..."
    Remove-Item -Force debug_main* -ErrorAction SilentlyContinue
}

# Clean up MongoDB data
Write-Host "Cleaning MongoDB data..."
docker volume rm sampleapp_mongodb_data -f 2>$null

# Kill any existing debug processes
if (!$DbOnly) {
    Write-Host "Killing debug processes..."
    Get-Process | Where-Object { $_.ProcessName -match 'dlv|debug_main' } | Stop-Process -Force
}

# Start MongoDB
Write-Host "Starting fresh MongoDB instance..."
.\start-database.ps1

if (!$DbOnly) {
    # Start debug server
    Write-Host "Starting fresh debug session..."
    .\debug-service.ps1
}

Write-Host "${Green}Reset complete!${Reset}"
