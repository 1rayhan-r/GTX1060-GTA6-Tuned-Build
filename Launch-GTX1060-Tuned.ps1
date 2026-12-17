# GTX1060 tuned launcher (best measured profile, exe 3453F708 lineage)
param([string]$GameExe = 'C:\Games\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe')
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
if (-not (Test-Path (Join-Path $Root 'vodka.exe'))) { Write-Host 'Put vodka.exe from the Release next to this script first.'; exit 3 }
if (-not (Test-Path $GameExe)) { Write-Host ('Game exe not found: ' + $GameExe + ' Pass -GameExe <path>.'); exit 3 }
$running = Get-Process -Name larp,vodka -ErrorAction SilentlyContinue
if ($running) { Write-Host 'ABORT: runtime already running'; exit 2 }
$cacheDir = Join-Path $Root 'cache'
if (@(Get-ChildItem $cacheDir -Recurse -File -ErrorAction SilentlyContinue).Count -eq 0) { Write-Host 'ABORT: cache empty - run .\Prepare-GTX1060.ps1 first (one-time, 20-45 min).'; exit 3 }
if (-not (Test-Path (Join-Path $Root 'fsr\amd_fidelityfx_upscaler_dx12.dll'))) { Write-Host 'ABORT: FSR upscaler DLL missing - re-clone the repo (fsr folder).'; exit 3 }
if (-not (Test-Path (Join-Path $Root 'profile\7952987A\settings.ini'))) { Write-Host 'ABORT: tuned profile missing - re-clone the repo (profile folder).'; exit 3 }
if (-not (Test-Path (Join-Path $Root 'ambient-live.txt'))) { Write-Host 'ABORT: ambient-live.txt missing - re-clone the repo.'; exit 3 }
if (-not (Test-Path (Join-Path $Root 'input-pascal-play-entry.txt'))) { Write-Host 'ABORT: entry input script missing - re-clone the repo.'; exit 3 }
if (@(Get-ChildItem (Join-Path $Root 'shader-replace') -File -ErrorAction SilentlyContinue).Count -eq 0) { Write-Host 'ABORT: shader-replace folder missing/empty - re-clone the repo.'; exit 3 }
$RunId = Get-Date -Format 'yyyyMMdd-HHmmss'
$PsExe = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
$profileDir = Join-Path $Root 'profile'
New-Item -ItemType Directory -Force -Path (Join-Path $profileDir '7952987A\saves'),(Join-Path $profileDir '7952987A\storage'),(Join-Path $profileDir '7952987A\temp'),(Join-Path $Root 'logs') | Out-Null
$freeIdle = Join-Path $Root 'scripts\Free-IdleBeforeRun.ps1'
if (-not (Test-Path $freeIdle)) { $freeIdle = 'C:\GTX1060-Run\scripts\Free-IdleBeforeRun.ps1' }
if (Test-Path $freeIdle) { & $PsExe -NoProfile -ExecutionPolicy Bypass -File $freeIdle | Out-Null }
$env:LARP_CACHE_DIR = $cacheDir
$env:LARP_DATA_DIR = $profileDir
$env:LARP_FSR_PATH = Join-Path $Root 'fsr'
$env:LARP_SHADER_REPLACE = Join-Path $Root 'shader-replace'
$env:LARP_AGILITY = '0'
$env:LARP_RESOLUTION = '1280x720'
$env:LARP_DISPLAY_MODE = 'borderless'
$env:LARP_UPSCALER = 'fsr'
$env:LARP_FRAME_GENERATOR = 'fsr'
$env:LARP_FRAME_GENERATION = 'off'
$env:LARP_REFLEX = 'off'
$env:LARP_SKIP_SHADOW_MESH = 'far'
$env:LARP_SKIP_PIPELINES = 'f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0'
$env:LARP_AMBIENT = '0.8'
$env:LARP_AMBIENT_ASIDE = '1'
$env:LARP_AMBIENT_LIVE = Join-Path $Root 'ambient-live.txt'
$env:LARP_SKIP_INTRO = '0'
$env:LARP_PROMPTS = 'auto'
$env:LARP_FIRST_PERSON = '0'
$env:LARP_PRELOAD_THREADS = '8'
$env:LARP_IN_WORLD_PIPELINE_WORKERS = '2'
$env:LARP_LAZY_PIPELINES = '1'
$env:LARP_HITCH_MS = '70'
$env:LARP_LOG = 'info'
$env:LARP_INPUT_SCRIPT = Join-Path $Root 'input-pascal-play-entry.txt'
foreach ($v in 'LARP_CAPTURE','LARP_CAPTURE_WORLD','LARP_CAPTURE_WORLD_EVERY','LARP_CAPTURE_SCENE','LARP_CAPTURE_FRAMES','LARP_CAPTURE_FULLRES') { Remove-Item ('Env:' + $v) -ErrorAction SilentlyContinue }
$env:LARP_TRAFFIC_DENSITY = '0.25'
$env:LARP_REFUSAL_PARK = '1'
$env:LARP_INPUT_POLL_MS = '8'
Remove-Item Env:LARP_PIECES_RECYCLE -ErrorAction SilentlyContinue
Remove-Item Env:LARP_FLIGHT_CAP -ErrorAction SilentlyContinue
Remove-Item Env:LARP_FLIGHT_SWEEP_ASYNC -ErrorAction SilentlyContinue
$env:LARP_DSTORAGE_CACHE_GB = '4'
$env:LARP_SCRATCH_ON_CARD = '1'
$env:LARP_LATE_MOST = '128'
$env:LARP_SEND_AS_PREPARED_PARTS = '3'
$env:LARP_SEND_AS_PREPARED_MIN_WEIGHT = '128'
$env:LARP_UPLOAD_HEAP_RETAIN = '0'
$runningAgain = Get-Process -Name larp,vodka -ErrorAction SilentlyContinue
if ($runningAgain) { Add-Content -Path (Join-Path $Root 'logs\launch-abort.log') -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ABORT recheck: runtime already running'); exit 2 }
$argList = @('run', ('"' + $GameExe + '"'), '--execute', '--console', 'series-s', '--stream-budget', '2100', '--card-budget', '4608', '--')
$p = Start-Process (Join-Path $Root 'vodka.exe') -ArgumentList $argList -WorkingDirectory $Root -PassThru -RedirectStandardOutput (Join-Path $Root ('logs\run-' + $RunId + '.stdout.log')) -RedirectStandardError (Join-Path $Root ('logs\run-' + $RunId + '.stderr.log'))
Write-Host ('PASCAL078_PID=' + $p.Id)
Write-Host ('RUN_ID=' + $RunId)
$monitor = Join-Path $Root 'Monitor-PascalVODKA-Run.ps1'
if (Test-Path $monitor) { Start-Process $PsExe -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $monitor, '-ProcessId', $p.Id, '-TelemetryMilliseconds', '1000' }
