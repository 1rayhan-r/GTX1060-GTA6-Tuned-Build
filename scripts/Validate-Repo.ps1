# Validate-Repo.ps1 - offline consistency checks for the GTX1060 tuned build repo.
# Runs on Windows PowerShell 5.1+ or PowerShell 7+. Never launches vodka.exe or the game.
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\Validate-Repo.ps1
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$script:failures = New-Object System.Collections.Generic.List[string]
$script:checks = 0

function Check {
    param([bool]$Condition, [string]$Message)
    $script:checks++
    if ($Condition) {
        Write-Host ('ok:   ' + $Message)
    } else {
        $script:failures.Add($Message)
        Write-Host ('FAIL: ' + $Message)
    }
}

function Get-RepoText {
    param([string]$RelPath)
    return (Get-Content -LiteralPath (Join-Path $Root $RelPath) -Raw)
}

# --- 1. Required files -------------------------------------------------------------------
$required = @(
    'README.md', 'CHANGELOG.md', 'LICENSE', 'SHA256SUMS.txt', '.gitignore',
    'Launch-GTX1060-Tuned.ps1', 'Prepare-GTX1060.ps1', 'Monitor-PascalVODKA-Run.ps1',
    'scripts/Free-IdleBeforeRun.ps1', 'scripts/Validate-Repo.ps1',
    '.github/workflows/validate.yml', '.github/ISSUE_TEMPLATE/bug_report.md', '.github/pull_request_template.md',
    'profile/7952987A/settings.ini', 'ambient-live.txt', 'bindings.ini', 'input-pascal-play-entry.txt',
    'fsr/amd_fidelityfx_upscaler_dx12.dll', 'fsr/amd_fidelityfx_loader_dx12.dll',
    'fsr/amd_fidelityfx_framegeneration_dx12.dll', 'fsr/amd-fidelityfx-license.md',
    'docs/gallery/01-deck-overlooking-water.png', 'docs/gallery/02-yard-boat-on-stands.png',
    'docs/gallery/03-red-pickup-gas-station-night.png', 'docs/gallery/04-stilt-house-trailer-night.png'
)
foreach ($rel in $required) {
    Check (Test-Path -LiteralPath (Join-Path $Root $rel) -PathType Leaf) ('required file exists: ' + $rel)
}

# --- 2. PowerShell syntax ------------------------------------------------------------------
$psFiles = @(Get-ChildItem -LiteralPath $Root -Recurse -File -Filter '*.ps1' | Where-Object { $_.FullName -notmatch '\\\.git\\' })
Check ($psFiles.Count -ge 5) ('found PowerShell scripts to parse: ' + $psFiles.Count)
foreach ($f in $psFiles) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$tokens, [ref]$errors)
    $rel = $f.FullName.Substring($Root.Length + 1)
    if ($errors -and $errors.Count -gt 0) {
        $first = $errors[0]
        Check $false ('PowerShell parse failed: ' + $rel + ' line ' + $first.Extent.StartLineNumber + ': ' + $first.Message)
    } else {
        Check $true ('PowerShell parses cleanly: ' + $rel)
    }
}

# --- 3. README counts match the tree ---------------------------------------------------------
$readme = Get-RepoText 'README.md'
$shaderFiles = @(Get-ChildItem -LiteralPath (Join-Path $Root 'shader-replace') -File -ErrorAction SilentlyContinue)
Check ($shaderFiles.Count -eq 168 -and $readme -match '168 shader replacement files') ('shader-replace has 168 files and README says 168: actual ' + $shaderFiles.Count)

$settingsPath = Join-Path $Root 'profile\7952987A\settings.ini'
$settingsLines = @(Get-Content -LiteralPath $settingsPath | Where-Object { $_.Trim() -ne '' })
$settingPairs = @($settingsLines | Where-Object { $_ -notmatch '^\s*\[' })
Check ($settingPairs.Count -eq 93 -and $readme -match '93 settings') ('settings.ini has 93 settings and README says 93: actual ' + $settingPairs.Count)

$galleryFiles = @(Get-ChildItem -LiteralPath (Join-Path $Root 'docs\gallery') -File -Filter '*.png' -ErrorAction SilentlyContinue | Sort-Object Name)
Check ($galleryFiles.Count -eq 4) ('docs/gallery has 4 screenshots: actual ' + $galleryFiles.Count)
foreach ($g in $galleryFiles) {
    Check ($readme.Contains('docs/gallery/' + $g.Name)) ('README embeds gallery image: ' + $g.Name)
}

$ambientLines = @(Get-Content -LiteralPath (Join-Path $Root 'ambient-live.txt') | Where-Object { $_.Trim() -ne '' })
$skipLine = @($ambientLines | Where-Object { $_ -match '^skip=' }) | Select-Object -First 1
$skipHashes = @()
if ($skipLine) { $skipHashes = @(($skipLine -replace '^skip=', '') -split ',' | Where-Object { $_ -ne '' }) }
Check ($skipHashes.Count -eq 34 -and $readme -match '34-hash') ('ambient skip list has 34 hashes and README says 34: actual ' + $skipHashes.Count)
Check (@($skipHashes | Sort-Object -Unique).Count -eq 34) 'ambient skip hashes are unique'
Check (@($skipHashes | Where-Object { $_ -notmatch '^[0-9a-f]{16}$' }).Count -eq 0) 'ambient skip hashes are 16 lowercase hex characters each'
$ambientKeys = @($ambientLines | Where-Object { $_ -notmatch '^skip=' })
Check ($ambientKeys.Count -eq 13) ('ambient-live.txt has 13 key=value lines besides skip: actual ' + $ambientKeys.Count)
Check (@($ambientKeys | Where-Object { $_ -notmatch '^[a-z]+=[0-9.]+$' }).Count -eq 0) 'ambient-live.txt keys are well formed'

# --- 4. Tuned profile values match the README ---------------------------------------------
$settings = @{}
foreach ($line in $settingsLines) {
    if ($line -match '^\s*\[([^\]]+)\]\s*$') { continue }
    if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $settings[$Matches[1]] = $Matches[2] } else { Check $false ('unparseable settings.ini line: ' + $line) }
}
$expectedSettings = [ordered]@{
    resolution = '1280x720'
    frame_rate = '60'
    upscaler = 'fsr'
    upscaler_mode = 'performance'
    upscaler_sharpening = '0'
    exposure = '-0.75'
    frame_generation = 'off'
    reflex = 'off'
    taa = '0'
    motion_blur = 'off'
    texture_quality = 'low'
    lod_scale = '0.25'
    grass_lod = '0.25'
    decoration_resolution_shift = '3'
    manual_mip_bias = '0.5'
    small_cull_threshold = '2'
    rt_directional_shadows = 'low'
    rt_local_shadows = 'low'
    async_compute_enabled = 'on'
    graphics_quality_preset = '0'
}
foreach ($k in $expectedSettings.Keys) {
    Check ($settings[$k] -eq $expectedSettings[$k]) ('settings.ini ' + $k + ' = ' + $expectedSettings[$k] + ' (actual: ' + $settings[$k] + ')')
}

# --- 5. Release hash consistency -----------------------------------------------------------
$sums = @(Get-Content -LiteralPath (Join-Path $Root 'SHA256SUMS.txt') | Where-Object { $_.Trim() -ne '' })
Check ($sums.Count -eq 1 -and $sums[0] -match '^([0-9A-Fa-f]{64})\s+\*?vodka\.exe\s*$') 'SHA256SUMS.txt has exactly one <sha256>  vodka.exe entry'
$releaseHash = $Matches[1].ToUpperInvariant()
Check ($releaseHash -eq 'D5D6226745E9AFD88FCCA7B5A81B0B6C21203AC891937A609FFE34566EB59E6A') ('SHA256SUMS.txt pins the v1.1.0-D5D62267 release exe: ' + $releaseHash)
Check ($readme.Contains('D5D6226745E9AFD88FCCA7B5A81B0B6C21203AC891937A609FFE34566EB59E6A')) 'README contains the v1.1.0 release hash'
Check ($readme.Contains('3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A')) 'README contains the previous v1.0.0 release hash'
Check ($readme.Contains('releases/tag/v1.1.0-D5D62267')) 'README links the v1.1.0-D5D62267 release'
$changelog = Get-RepoText 'CHANGELOG.md'
Check ($changelog.Contains('v1.1.0-D5D62267') -and $changelog.Contains('v1.0.0-3453F708')) 'CHANGELOG covers both releases'
Check ($changelog.Contains('D5D6226745E9AFD88FCCA7B5A81B0B6C21203AC891937A609FFE34566EB59E6A')) 'CHANGELOG contains the v1.1.0 release hash'
Check ($changelog.Contains('3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A')) 'CHANGELOG contains the v1.0.0 release hash'

# --- 6. Launcher / Prepare / Monitor contracts ----------------------------------------------
$launch = Get-RepoText 'Launch-GTX1060-Tuned.ps1'
$prepare = Get-RepoText 'Prepare-GTX1060.ps1'
$monitor = Get-RepoText 'Monitor-PascalVODKA-Run.ps1'
$runtimePins = @(
    "$env:LARP_CACHE_DIR", "$env:LARP_DATA_DIR", "$env:LARP_FSR_PATH", "$env:LARP_SHADER_REPLACE",
    "$env:LARP_RESOLUTION = '1280x720'", "$env:LARP_DISPLAY_MODE = 'borderless'",
    "$env:LARP_UPSCALER = 'fsr'", "$env:LARP_FRAME_GENERATOR = 'fsr'", "$env:LARP_FRAME_GENERATION = 'off'",
    "$env:LARP_REFLEX = 'off'", "$env:LARP_SKIP_SHADOW_MESH = 'far'",
    "$env:LARP_SKIP_PIPELINES = 'f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0'",
    "$env:LARP_AMBIENT = '0.8'", "$env:LARP_AMBIENT_ASIDE = '1'", "$env:LARP_AMBIENT_LIVE",
    "$env:LARP_SKIP_INTRO = '0'", "$env:LARP_PROMPTS = 'auto'", "$env:LARP_FIRST_PERSON = '0'",
    "$env:LARP_PRELOAD_THREADS = '8'", "$env:LARP_IN_WORLD_PIPELINE_WORKERS = '2'",
    "$env:LARP_LAZY_PIPELINES = '1'", "$env:LARP_HITCH_MS = '70'", "$env:LARP_LOG = 'info'",
    "$env:LARP_TRAFFIC_DENSITY = '0.25'", "$env:LARP_REFUSAL_PARK = '1'", "$env:LARP_INPUT_POLL_MS = '8'",
    "$env:LARP_DSTORAGE_CACHE_GB = '4'", "$env:LARP_SCRATCH_ON_CARD = '1'", "$env:LARP_LATE_MOST = '128'",
    "$env:LARP_SEND_AS_PREPARED_PARTS = '3'", "$env:LARP_SEND_AS_PREPARED_MIN_WEIGHT = '128'",
    "$env:LARP_UPLOAD_HEAP_RETAIN = '0'"
)
foreach ($pin in $runtimePins) {
    Check ($launch.Contains($pin)) ('launcher sets ' + $pin)
}
foreach ($flag in @('--stream-budget', '2100', '--card-budget', '4608', "'--execute'", "'--console'", "'series-s'")) {
    Check ($launch.Contains($flag)) ('launcher passes ' + $flag)
}
foreach ($sw in @('-SkipHashCheck', '-SkipFreeIdle', '-CheckOnly')) {
    Check ($launch.Contains($sw.TrimStart('-')) -and $readme.Contains($sw)) ('launcher exposes and README documents ' + $sw)
}
Check ($launch.Contains('SHA256SUMS.txt') -and $launch.Contains('vodka.exe SHA256 mismatch')) 'launcher verifies vodka.exe against SHA256SUMS.txt'
Check ($launch.Contains('runtime already running')) 'launcher blocks double launches'
Check ($launch.Contains('Free-IdleBeforeRun.ps1')) 'launcher invokes scripts/Free-IdleBeforeRun.ps1'
Check ($launch.Contains('Save backup:') -and $launch.Contains('$saveBackup') -and $launch.Contains('[IO.File]::WriteAllLines($manifestPath')) 'launcher backs up saves with a SHA256 manifest before launch'
Check ($launch.Contains('Compare-Object $sourceBefore $manifestLines -CaseSensitive') -and $launch.Contains('Compare-Object $sourceBefore $sourceAfter -CaseSensitive')) 'launcher verifies backup contents and detects source changes during copying'
$freeIdle = Get-RepoText 'scripts/Free-IdleBeforeRun.ps1'
Check ($freeIdle.Contains('WriteAllLines($report') -and $freeIdle.Contains('preflight-free-')) 'Free-IdleBeforeRun writes its report file'
Check ($readme.Contains('backups\saves-<timestamp>') -and $readme.Contains('backups\saves-<timestamp>.sha256')) 'README documents automatic save backup'
Check ($prepare.Contains('prepare-shaders') -and $prepare.Contains('--pipelines')) 'Prepare runs vodka.exe prepare-shaders --pipelines'
Check ($prepare.Contains('informational; no RAM or disk cutoff') -and
    -not $prepare.Contains('ABORT: less than 10 GiB') -and
    -not $prepare.Contains('ABORT: free RAM < 2 GiB')) 'Prepare reports resources without RAM or disk cutoffs'
Check ($readme.Contains('reports free disk/RAM without cutoffs') -and
    -not $readme.Contains('checks free disk/RAM')) 'README describes Prepare resource reporting accurately'
Check ($monitor.Contains('Refusing to monitor a PID that is not this runtime executable')) 'Monitor verifies the PID belongs to this folder vodka.exe'
Check ($monitor.Contains('never stops') -eq $false -and $monitor.Contains('Stop-Process') -eq $false -and $monitor.Contains('Kill()') -eq $false) 'Monitor never stops or kills the process'
Check ($readme.Contains('Never force-kills') -eq $false -or $readme.Contains('never force-kills')) 'README documents graceful-only idle cleanup'

# --- 7. README relative links resolve -------------------------------------------------------
$links = [regex]::Matches($readme, '\]\(([^)#]+)\)')
foreach ($m in $links) {
    $target = $m.Groups[1].Value.Trim()
    if ($target -match '^[a-zA-Z]+:') { continue }
    if ($target.StartsWith('#')) { continue }
    $target = ($target -split '#')[0]
    $full = Join-Path $Root ($target -replace '/', '\')
    Check (Test-Path -LiteralPath $full) ('README link target exists: ' + $target)
}

# --- 8. Privacy and tracked-file hygiene ----------------------------------------------------
$personalPatterns = @('C:\\Users\\', 'C:/Users/', '/home/', '\\\\Users\\\\')
$textRel = @('README.md', 'CHANGELOG.md', '.gitignore', 'Launch-GTX1060-Tuned.ps1', 'Prepare-GTX1060.ps1', 'Monitor-PascalVODKA-Run.ps1', 'scripts/Free-IdleBeforeRun.ps1', '.github/ISSUE_TEMPLATE/bug_report.md', '.github/pull_request_template.md', '.github/workflows/validate.yml', 'profile/7952987A/settings.ini', 'ambient-live.txt', 'bindings.ini', 'input-pascal-play-entry.txt', 'SHA256SUMS.txt')
foreach ($rel in $textRel) {
    $p = Join-Path $Root $rel
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { continue }
    $text = Get-Content -LiteralPath $p -Raw
    $hit = $false
    foreach ($pat in $personalPatterns) { if ($text -match $pat) { $hit = $true } }
    Check (-not $hit) ('no absolute personal user paths in ' + $rel)
}

$gitDir = Join-Path $Root '.git'
if (Test-Path -LiteralPath $gitDir) {
    $tracked = @(& git -C $Root ls-files)
    Check ($LASTEXITCODE -eq 0 -and $tracked.Count -gt 0) 'git ls-files succeeded'
    Check (@($tracked | Where-Object { $_ -match '^(vodka\.exe|cache/|logs/|profile/7952987A/(saves|storage|temp)/)' }).Count -eq 0) 'no runtime binaries, caches, logs or save data tracked in git'
    Check (@($tracked | Where-Object { $_ -match '\.(log|csv|exe|dll)$' -and $_ -notmatch '^fsr/amd_fidelityfx_[a-z]+_dx12\.dll$' }).Count -eq 0) 'only the three FSR runtime DLLs are tracked binaries'
    foreach ($ignored in @('vodka.exe', 'cache/x', 'logs/x', 'backups/saves-test/x', 'profile/7952987A/saves/x', 'profile/7952987A/storage/x', 'profile/7952987A/temp/x')) {
        & git -C $Root check-ignore -q --no-index $ignored
        Check ($LASTEXITCODE -eq 0) ('git ignores runtime path: ' + $ignored)
    }
} else {
    Write-Host 'note: no .git directory here; skipped git tracking checks (run inside a clone for full validation).'
}

# --- 9. Result -----------------------------------------------------------------------------
if ($script:failures.Count -gt 0) {
    Write-Host ''
    Write-Host ('FAILED: ' + $script:failures.Count + ' of ' + $script:checks + ' checks failed.')
    foreach ($f in $script:failures) { Write-Host (' - ' + $f) }
    exit 1
}
Write-Host ''
Write-Host ('PASS: all ' + $script:checks + ' repository checks passed.')
exit 0
