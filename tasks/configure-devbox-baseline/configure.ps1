\
# Configure baseline folders + env vars + some Windows dev-friendly settings
$ErrorActionPreference = 'Stop'

Write-Host "Configuring Dev Box baseline..."

# 1) Folders
$folders = @("C:\Dev", "C:\Tools", "C:\Logs")
foreach ($f in $folders) {
  if (-not (Test-Path $f)) {
    New-Item -Path $f -ItemType Directory | Out-Null
    Write-Host "Created: $f"
  } else {
    Write-Host "Exists:  $f"
  }
}

# 2) Environment variables (User scope)
[Environment]::SetEnvironmentVariable("DEV_HOME", "C:\Dev", "User")
[Environment]::SetEnvironmentVariable("TOOLS_HOME", "C:\Tools", "User")
Write-Host "Set user env vars: DEV_HOME, TOOLS_HOME"

# 3) Windows Explorer: show file extensions (Current User)
$explorerAdvanced = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
if (-not (Test-Path $explorerAdvanced)) { New-Item -Path $explorerAdvanced -Force | Out-Null }

# HideFileExt = 0 => show extensions
Set-ItemProperty -Path $explorerAdvanced -Name "HideFileExt" -Type DWord -Value 0
Write-Host "Configured Explorer: show file extensions"

# 4) Enable long paths (requires admin; best-effort)
try {
  $fsKey = "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem"
  Set-ItemProperty -Path $fsKey -Name "LongPathsEnabled" -Type DWord -Value 1
  Write-Host "Enabled LongPathsEnabled (HKLM) - OK"
} catch {
  Write-Warning "Could not set LongPathsEnabled (admin required). Skipping."
}

# 5) PowerShell: set ExecutionPolicy for CurrentUser (safe)
try {
  Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
  Write-Host "Set PowerShell ExecutionPolicy (CurrentUser): RemoteSigned"
} catch {
  Write-Warning "Could not set ExecutionPolicy. Skipping."
}

Write-Host "Baseline configuration completed."
