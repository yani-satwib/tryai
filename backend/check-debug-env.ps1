# PowerShell script to check debugging environment

# Colors for output
$Green = "`e[32m"
$Red = "`e[31m"
$Yellow = "`e[33m"
$Reset = "`e[0m"

# Function to check command existence
function Test-Command {
    param (
        [string]$Command,
        [string]$Description
    )
    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Host "${Green}✓${Reset} $Description"
        return $true
    } else {
        Write-Host "${Red}✗${Reset} $Description"
        return $false
    }
}

# Function to check port availability
function Test-Port {
    param (
        [int]$Port
    )
    $result = Test-NetConnection -ComputerName localhost -Port $Port -WarningAction SilentlyContinue
    if (!$result.TcpTestSucceeded) {
        Write-Host "${Green}✓${Reset} Port $Port is available"
        return $true
    } else {
        Write-Host "${Red}✗${Reset} Port $Port is in use"
        return $false
    }
}

Write-Host "Checking debugging environment..."
Write-Host "================================"

# Check Go installation
$goVersion = (go version 2>$null) -replace 'go version (go\d+\.\d+\.\d+).*', '$1'
if ($goVersion) {
    Write-Host "${Green}✓${Reset} Go installation: $goVersion"
} else {
    Write-Host "${Red}✗${Reset} Go not found"
    exit 1
}

# Check Delve debugger
$dlvVersion = (dlv version 2>$null) -split "`n" | Select-Object -First 1
if ($dlvVersion) {
    Write-Host "${Green}✓${Reset} Delve debugger: $dlvVersion"
} else {
    Write-Host "${Red}✗${Reset} Delve debugger not found"
    Write-Host "Install with: go install github.com/go-delve/delve/cmd/dlv@latest"
    exit 1
}

# Check Docker
try {
    docker info | Out-Null
    Write-Host "${Green}✓${Reset} Docker is running"
} catch {
    Write-Host "${Red}✗${Reset} Docker is not running"
    exit 1
}

# Check required ports
Test-Port -Port 8080 # API port
Test-Port -Port 2345 # Debug port
Test-Port -Port 27017 # MongoDB port

# Check environment variables
Write-Host "`nChecking environment variables..."
$envFile = ".env"
if (Test-Path $envFile) {
    Write-Host "${Green}✓${Reset} .env file exists"
    # Check required variables
    $requiredVars = @("MONGODB_URI", "MONGODB_DATABASE", "SERVER_PORT")
    $content = Get-Content $envFile
    foreach ($var in $requiredVars) {
        if ($content -match "^${var}=") {
            Write-Host "${Green}✓${Reset} $var is set"
        } else {
            Write-Host "${Red}✗${Reset} $var is missing"
        }
    }
} else {
    Write-Host "${Red}✗${Reset} .env file not found"
}

# Summary
Write-Host "`nEnvironment check complete!"
