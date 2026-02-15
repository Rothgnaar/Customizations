\
# Configure a "Dev Drive" without Hyper-V VHDX operations.
# Strategy:
# - Prefer an existing ReFS volume labeled 'DevDrive' or drive letter R:
# - Otherwise, if an uninitialized disk exists, initialize and format it as ReFS and assign R:
# - Otherwise, create a folder C:\DevDrive (fallback)

$ErrorActionPreference = "Stop"

function Write-Log([string]$Message) {
  $ts = (Get-Date).ToString("s")
  Write-Host "[$ts] $Message"
}

$targetLetter = "R"
$fallbackPath = "C:\DevDrive"

# 1) Existing R: ?
$vol = Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -eq $targetLetter }
if ($vol) {
  Write-Log "Drive $targetLetter`: already exists (FileSystem=$($vol.FileSystem), Label=$($vol.FileSystemLabel))."
  exit 0
}

# 2) Existing ReFS volume labeled DevDrive?
$vol2 = Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.FileSystem -eq "ReFS" -and $_.FileSystemLabel -eq "DevDrive" }
if ($vol2 -and $vol2.DriveLetter) {
  Write-Log "Found existing ReFS volume labeled DevDrive at $($vol2.DriveLetter):"
  exit 0
}

# 3) Try to provision a ReFS volume on an uninitialized disk
$rawDisk = Get-Disk | Where-Object { $_.PartitionStyle -eq "RAW" -and $_.OperationalStatus -eq "Online" } | Select-Object -First 1
if ($rawDisk) {
  Write-Log "Found RAW disk (#$($rawDisk.Number)). Initializing and creating ReFS volume..."
  Initialize-Disk -Number $rawDisk.Number -PartitionStyle GPT
  $part = New-Partition -DiskNumber $rawDisk.Number -UseMaximumSize -DriveLetter $targetLetter
  Format-Volume -Partition $part -FileSystem ReFS -NewFileSystemLabel "DevDrive" -Confirm:$false
  Write-Log "Dev Drive created at $targetLetter`:"
  exit 0
}

# 4) Fallback: create directory
if (-not (Test-Path $fallbackPath)) {
  New-Item -Path $fallbackPath -ItemType Directory | Out-Null
}
Write-Log "No suitable disk found. Using folder fallback: $fallbackPath"
exit 0
