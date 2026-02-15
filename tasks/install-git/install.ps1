\
# Install Git for Windows and ensure PATH is updated
# This script is intended to be idempotent.

$ErrorActionPreference = "Stop"

function Write-Log([string]$Message) {
  $ts = (Get-Date).ToString("s")
  Write-Host "[$ts] $Message"
}

function Test-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

# 1) If git is already present, exit
if (Test-Command "git") {
  Write-Log "Git is already installed: $(git --version)"
  exit 0
}

# 2) Try WinGet first (if available)
if (Test-Command "winget") {
  Write-Log "WinGet detected. Attempting to install Git..."
  winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
} else {
  Write-Log "WinGet not available. Falling back to direct download..."
  $tmp = Join-Path $env:TEMP "git-installer.exe"
  $url = "https://github.com/git-for-windows/git/releases/latest/download/Git-64-bit.exe"
  Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing

  Write-Log "Running Git installer silently..."
  Start-Process -FilePath $tmp -ArgumentList "/VERYSILENT", "/NORESTART" -Wait
}

# 3) Refresh PATH for current process and validate
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) {
  # Common install path
  $candidate = "C:\Program Files\Git\cmd"
  if (Test-Path $candidate) {
    Write-Log "Adding $candidate to PATH for current process."
    $env:PATH = "$candidate;$env:PATH"
  }
}

if (Test-Command "git") {
  Write-Log "Git installed successfully: $(git --version)"
  exit 0
}

throw "Git installation completed but 'git' command is still not available on PATH."
