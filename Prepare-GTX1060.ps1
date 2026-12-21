# One-time shader cache prepare for the GTX 1060 tuned build (v1.1.0-D5D62267)
param([string]$Game = 'C:\Games\GTA6.Xbox.v1.0.2.1')
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$exePath = Join-Path $Root 'vodka.exe'
if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) { Write-Host 'Put vodka.exe from the Release next to this script first.'; exit 3 }
if (-not (Test-Path -LiteralPath $Game -PathType Container)) { Write-Host ('Game folder not found: ' + $Game + ' Pass -Game <folder>.'); exit 3 }
if (-not (Test-Path -LiteralPath (Join-Path $Root 'fsr\amd_fidelityfx_upscaler_dx12.dll') -PathType Leaf)) { Write-Host 'ABORT: FSR upscaler DLL missing - re-clone the repo (fsr folder).'; exit 3 }
$running = Get-Process -Name larp, vodka -ErrorAction SilentlyContinue
if ($running) { Write-Host 'ABORT: close the game first, then rerun. Prepare is resumable (Ctrl+C safe).'; exit 2 }
$driveLetter = [IO.Path]::GetPathRoot((Resolve-Path -LiteralPath $Root).Path).TrimEnd('\')
if ($driveLetter -match '^[A-Za-z]:$') {
    $disk = Get-CimInstance Win32_LogicalDisk -Filter ("DeviceID='" + $driveLetter + "'") -ErrorAction SilentlyContinue
    if ($disk -and [double]$disk.FreeSpace -lt 10GB) {
        Write-Host ('ABORT: less than 10 GiB free on ' + $driveLetter + ' - free some space first (the shader cache needs roughly 5-10 GB).')
        exit 3
    }
}
$freeGiB = [math]::Round(((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB), 2)
Write-Host ('freeRAM_GB=' + $freeGiB)
if ($freeGiB -lt 2.0) { Write-Host 'ABORT: free RAM < 2 GiB - free idle resources first.'; exit 3 }
$env:LARP_CACHE_DIR = Join-Path $Root 'cache'
$env:LARP_FSR_PATH = Join-Path $Root 'fsr'
$env:LARP_AGILITY = '0'
$env:LARP_PRELOAD_THREADS = '6'
Write-Host 'Running: vodka.exe prepare-shaders --pipelines <GameFolder> (expect 20-45 min)'
& $exePath prepare-shaders --pipelines $Game
Write-Host ('prepare_exit=' + $LASTEXITCODE)
exit $LASTEXITCODE
