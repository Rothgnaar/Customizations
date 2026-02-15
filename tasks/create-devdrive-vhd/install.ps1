\
# Creates a Dev Drive as a dynamically expanding VHD and mounts it as R:.
# Notes:
# - This does NOT create an Azure managed disk. It creates a VHD file inside the VM and mounts it.
# - Uses diskpart (no Hyper-V cmdlets required).
# - Safe to re-run: if R:\ exists, it exits successfully.

$ErrorActionPreference = 'Stop'

$DriveLetter = 'R'
$SizeGB      = 60
$VhdPath     = 'C:\DevDrive\devdrive.vhd'

function Write-Log {
  param([string]$Message)
  $ts = (Get-Date).ToString('s')
  Write-Host "[$ts] $Message"
}

try {
  if (Test-Path "${DriveLetter}:\") {
    Write-Log "Drive ${DriveLetter}: already exists. Skipping."
    exit 0
  }

  $vhdDir = Split-Path -Path $VhdPath -Parent
  if (-not (Test-Path $vhdDir)) {
    Write-Log "Creating directory: $vhdDir"
    New-Item -ItemType Directory -Path $vhdDir -Force | Out-Null
  }

  if (Test-Path $VhdPath) {
    Write-Log "VHD already exists: $VhdPath"
  } else {
    Write-Log "Creating VHD: $VhdPath ($SizeGB GB, expandable)"
  }

  $maxMB = $SizeGB * 1024

  $diskpartScript = @"
create vdisk file="$VhdPath" maximum=$maxMB type=expandable
select vdisk file="$VhdPath"
attach vdisk
create partition primary
format fs=refs quick label="DevDrive"
assign letter=$DriveLetter
exit
"@

  $dpFile = Join-Path $env:TEMP "devdrive_diskpart.txt"
  $diskpartScript | Set-Content -Path $dpFile -Encoding ASCII

  Write-Log "Running diskpart script: $dpFile"
  $proc = Start-Process -FilePath "diskpart.exe" -ArgumentList "/s `"$dpFile`"" -NoNewWindow -Wait -PassThru
  if ($proc.ExitCode -ne 0) {
    throw "diskpart exited with code $($proc.ExitCode)"
  }

  if (-not (Test-Path "${DriveLetter}:\") ) {
    throw "Dev Drive mount failed - ${DriveLetter}:\ not found after diskpart."
  }

  Write-Log "Dev Drive created and mounted as ${DriveLetter}:"
  exit 0
}
catch {
  Write-Log "ERROR: $($_.Exception.Message)"
  throw
}
