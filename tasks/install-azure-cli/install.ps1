\
# Install Azure CLI (winget preferred, MSI fallback)
$ErrorActionPreference = 'Stop'

function Test-Command($Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

Write-Host "Installing Azure CLI..."

# If already installed, do nothing
if (Test-Command "az") {
  $v = (& az version 2>$null) -join "`n"
  Write-Host "Azure CLI already present. Version info:`n$v"
  exit 0
}

# Try winget first
if (Test-Command "winget") {
  try {
    Write-Host "winget detected. Installing Microsoft.AzureCLI..."
    winget install --id Microsoft.AzureCLI --silent --accept-package-agreements --accept-source-agreements
  } catch {
    Write-Warning "winget install failed: $($_.Exception.Message)"
  }
}

# Check again
if (Test-Command "az") {
  Write-Host "Azure CLI installed successfully (winget)."
  exit 0
}

# MSI fallback
try {
  Write-Host "Falling back to MSI installer..."
  $msiUrl  = "https://aka.ms/installazurecliwindows"
  $msiPath = Join-Path $env:TEMP "AzureCLI.msi"

  Invoke-WebRequest -Uri $msiUrl -OutFile $msiPath -UseBasicParsing
  Start-Process msiexec.exe -Wait -ArgumentList "/i `"$msiPath`" /qn /norestart"

  if (Test-Command "az") {
    Write-Host "Azure CLI installed successfully (MSI)."
    exit 0
  }

  throw "Azure CLI install finished but 'az' not found on PATH."
} catch {
  Write-Error "Azure CLI installation failed: $($_.Exception.Message)"
  exit 1
}
