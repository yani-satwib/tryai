# PowerShell script to start backend service in debug mode

# Colors for output
$Green = "`e[32m"
$Yellow = "`e[33m"
$Reset = "`e[0m"

Write-Host "${Yellow}Starting Backend Service in Debug Mode...${Reset}"

# Change to the script directory
Set-Location $PSScriptRoot

# Build the application with debug information
Write-Host "${Yellow}Building application with debug information...${Reset}"
go build -gcflags="all=-N -l" -o debug_main.exe ./cmd/api

# Run the application with delve
Write-Host "${Yellow}Starting delve debugger...${Reset}"
dlv --listen=:2345 --headless=true --api-version=2 --accept-multiclient exec ./debug_main.exe
