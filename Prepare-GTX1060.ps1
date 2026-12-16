# One-time shader cache prepare for the GTX1060 tuned build
param([string]$Game = 'C:\Games\GTA6.Xbox.v1.0.2.1')
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
if (-not (Test-Path (Join-Path $Root 'vodka.exe'))) { Write-Host 'Put vodka.exe from the Release next to this script first.'; exit 3 }
if (-not (Test-Path $Game)) { Write-Host ('Game folder not found: ' + $Game + ' Pass -Game <folder>.'); exit 3 }
$running = Get-Process -Name larp, vodka -ErrorAction SilentlyContinue
if ($running) { Write-Host 'ABORT: close the game first, then rerun. Prepare is resumable (Ctrl+C safe).'; exit 2 }
$freeGiB = [math]::Round(((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB), 2)
Write-Host ('freeRAM_GB=' + $freeGiB)
if ($freeGiB -lt 2.0) { Write-Host 'ABORT: free RAM < 2 GiB - free idle resources first.'; exit 3 }
$env:LARP_CACHE_DIR = Join-Path $Root 'cache'
$env:LARP_FSR_PATH = Join-Path $Root 'fsr'
$env:LARP_AGILITY = '0'
$env:LARP_PRELOAD_THREADS = '6'
Write-Host 'Running: vodka.exe prepare-shaders --pipelines <GameFolder> (expect 20-45 min)'
& (Join-Path $Root 'vodka.exe') prepare-shaders --pipelines $Game
Write-Host ('prepare_exit=' + $LASTEXITCODE)
exit $LASTEXITCODE
