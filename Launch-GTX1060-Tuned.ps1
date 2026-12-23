# GTX1060 tuned launcher (v1.1.0-D5D62267 build; 3453F708 profile lineage)
param(
    [string]$GameExe = 'C:\Games\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe',
    [switch]$SkipHashCheck,
    [switch]$SkipFreeIdle,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$exePath = Join-Path $Root 'vodka.exe'
if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) { Write-Host 'Put vodka.exe from the Release next to this script first.'; exit 3 }
if (-not (Test-Path -LiteralPath $GameExe -PathType Leaf)) { Write-Host ('Game exe not found: ' + $GameExe + ' Pass -GameExe <path>.'); exit 3 }
$running = Get-Process -Name larp,vodka -ErrorAction SilentlyContinue
if ($running) { Write-Host 'ABORT: runtime already running'; exit 2 }
if (-not $SkipHashCheck) {
    $sumsPath = Join-Path $Root 'SHA256SUMS.txt'
    if (-not (Test-Path -LiteralPath $sumsPath -PathType Leaf)) { Write-Host 'ABORT: SHA256SUMS.txt missing - re-clone the repo or pass -SkipHashCheck.'; exit 3 }
    $expected = $null
    foreach ($line in Get-Content -LiteralPath $sumsPath) {
        if ($line -match '^\s*([0-9A-Fa-f]{64})\s+\*?vodka\.exe\s*$') { $expected = $Matches[1]; break }
    }
    if (-not $expected) { Write-Host 'ABORT: SHA256SUMS.txt has no vodka.exe entry - re-clone the repo or pass -SkipHashCheck.'; exit 3 }
    $actual = (Get-FileHash -LiteralPath $exePath -Algorithm SHA256).Hash
    if ($actual -ine $expected) {
        Write-Host ('ABORT: vodka.exe SHA256 mismatch. expected ' + $expected.ToUpperInvariant() + ' got ' + $actual)
        Write-Host 'Use the vodka.exe from the v1.1.0-D5D62267 release, or pass -SkipHashCheck for another build.'
        exit 3
    }
}
$cacheDir = Join-Path $Root 'cache'
if (@(Get-ChildItem $cacheDir -Recurse -File -ErrorAction SilentlyContinue).Count -eq 0) { Write-Host 'ABORT: cache empty - run .\Prepare-GTX1060.ps1 first (one-time, 20-45 min).'; exit 3 }
foreach ($dll in @('amd_fidelityfx_upscaler_dx12.dll','amd_fidelityfx_loader_dx12.dll')) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root ('fsr\' + $dll)) -PathType Leaf)) { Write-Host ('ABORT: FSR DLL missing (' + $dll + ') - re-clone the repo (fsr folder).'); exit 3 }
}
if (-not (Test-Path -LiteralPath (Join-Path $Root 'profile\7952987A\settings.ini') -PathType Leaf)) { Write-Host 'ABORT: tuned profile missing - re-clone the repo (profile folder).'; exit 3 }
if (-not (Test-Path -LiteralPath (Join-Path $Root 'ambient-live.txt') -PathType Leaf)) { Write-Host 'ABORT: ambient-live.txt missing - re-clone the repo.'; exit 3 }
if (-not (Test-Path -LiteralPath (Join-Path $Root 'input-pascal-play-entry.txt') -PathType Leaf)) { Write-Host 'ABORT: entry input script missing - re-clone the repo.'; exit 3 }
if (@(Get-ChildItem (Join-Path $Root 'shader-replace') -File -ErrorAction SilentlyContinue).Count -eq 0) { Write-Host 'ABORT: shader-replace folder missing/empty - re-clone the repo.'; exit 3 }
if ($CheckOnly) { Write-Host 'Preflight OK (check-only: no game launch).'; exit 0 }
$RunId = Get-Date -Format 'yyyyMMdd-HHmmss'
$PsExe = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
$profileDir = Join-Path $Root 'profile'
New-Item -ItemType Directory -Force -Path (Join-Path $profileDir '7952987A\saves'),(Join-Path $profileDir '7952987A\storage'),(Join-Path $profileDir '7952987A\temp'),(Join-Path $Root 'logs') | Out-Null
# Back up existing saves with a SHA256 manifest before the runtime can write to them.
function Get-SaveManifest([string]$Directory) {
    $prefixLength = $Directory.TrimEnd('\').Length + 1
    Get-ChildItem -LiteralPath $Directory -File -Recurse -Force | ForEach-Object {
        $_.FullName.Substring($prefixLength) + '  ' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    } | Sort-Object
}

$saveSource = Join-Path $profileDir '7952987A\saves'
$backupDir = Join-Path $Root 'backups'
$saveBackup = Join-Path $backupDir ('saves-' + $RunId)
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
New-Item -ItemType Directory -Path $saveBackup | Out-Null
$sourceBefore = @(Get-SaveManifest $saveSource)
foreach ($item in Get-ChildItem -LiteralPath $saveSource -Force) {
    Copy-Item -LiteralPath $item.FullName -Destination $saveBackup -Recurse -Force
}
$manifestLines = @(Get-SaveManifest $saveBackup)
$sourceAfter = @(Get-SaveManifest $saveSource)
if ((Compare-Object $sourceBefore $manifestLines -CaseSensitive) -or
    (Compare-Object $sourceBefore $sourceAfter -CaseSensitive)) {
    throw 'Save backup did not verify. Launch canceled; the original saves were left in place.'
}
$manifestPath = Join-Path $backupDir ('saves-' + $RunId + '.sha256')
[IO.File]::WriteAllLines($manifestPath, [string[]]$manifestLines, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ('Save backup: ' + $saveBackup + ' (' + $manifestLines.Count + ' verified files; manifest ' + $manifestPath + ')')
if (-not $SkipFreeIdle) {
    $freeIdle = Join-Path $Root 'scripts\Free-IdleBeforeRun.ps1'
    if (Test-Path -LiteralPath $freeIdle -PathType Leaf) {
        Write-Host 'Freeing idle resources (pass -SkipFreeIdle to skip)...'
        & $PsExe -NoProfile -ExecutionPolicy Bypass -File $freeIdle | Out-Null
    }
}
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
$p = Start-Process $exePath -ArgumentList $argList -WorkingDirectory $Root -PassThru -RedirectStandardOutput (Join-Path $Root ('logs\run-' + $RunId + '.stdout.log')) -RedirectStandardError (Join-Path $Root ('logs\run-' + $RunId + '.stderr.log'))
Write-Host ('PASCAL078_PID=' + $p.Id)
Write-Host ('RUN_ID=' + $RunId)
$monitor = Join-Path $Root 'Monitor-PascalVODKA-Run.ps1'
if (Test-Path -LiteralPath $monitor -PathType Leaf) { Start-Process $PsExe -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $monitor, '-ProcessId', $p.Id, '-TelemetryMilliseconds', '1000' }
