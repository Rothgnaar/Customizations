\
# Install VS Code and validate it is present.
# Idempotent.

$ErrorActionPreference = "Stop"

function Write-Log([string]$Message) {
  $ts = (Get-Date).ToString("s")
  Write-Host "[$ts] $Message"
}

function Test-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

# VS Code can be installed per-user; 'code' might not be on PATH immediately
$codeExe1 = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
$codeExe2 = "$env:ProgramFiles\Microsoft VS Code\Code.exe"

if (Test-Path $codeExe1 -or Test-Path $codeExe2 -or (Test-Command "code")) {
  Write-Log "VS Code appears to already be installed."
  exit 0
}

if (Test-Command "winget") {
  Write-Log "WinGet detected. Attempting to install VS Code..."
  # Use user scope installer
  winget install --id Microsoft.VisualStudioCode -e --accept-source-agreements --accept-package-agreements
} else {
  Write-Log "WinGet not available. Falling back to direct download..."
  $tmp = Join-Path $env:TEMP "vscode-setup.exe"
  $url = "https://update.code.visualstudio.com/latest/win32-x64-user/stable"
  Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing

  Write-Log "Running VS Code installer silently..."
  Start-Process -FilePath $tmp -ArgumentList "/VERYSILENT", "/NORESTART" -Wait
}

Start-Sleep -Seconds 3

if (Test-Path $codeExe1 -or Test-Path $codeExe2 -or (Test-Command "code")) {
  Write-Log "VS Code installed successfully."
  exit 0
}

throw "VS Code installation completed but Code.exe not found."
