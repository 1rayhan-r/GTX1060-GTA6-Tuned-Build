# Pre-run idle-resource freeing for GTX1060 runs. Safe list only: asks windowed user apps to close gracefully (CloseMainWindow).
# It never force-kills anything and NEVER touches Orca, Codex, OpenCode, cua-driver, Defender (MsMpEng), System, explorer, or the game runtime (larp/vodka).
# Preview without closing anything: powershell -ExecutionPolicy Bypass -File .\scripts\Free-IdleBeforeRun.ps1 -WhatIfOnly
param(
    [switch]$WhatIfOnly,
    [string[]]$Names = @('chrome','steam','Discord','Medal','RazerCortex','ArmouryCrate')
)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$logDir = Join-Path $PSScriptRoot '..\logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$report = Join-Path $logDir ('preflight-free-' + $ts + '.txt')
$script:lines = New-Object System.Collections.Generic.List[string]
function Say([string]$text) {
  Write-Host $text
  $script:lines.Add([string]$text)
}
function Snapshot($label) {
  $os = Get-CimInstance Win32_OperatingSystem
  $free = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
  $gpu = (& nvidia-smi --query-gpu=memory.used,memory.free,utilization.gpu,temperature.gpu --format=csv,noheader 2>$null | Out-String).Trim()
  $top = Get-Process | Group-Object ProcessName | ForEach-Object { [pscustomobject]@{Name=$_.Name; WS_MB=[math]::Round((($_.Group | Measure-Object WorkingSet64 -Sum).Sum)/1MB,0); Count=$_.Count} } | Sort-Object WS_MB -Descending | Select-Object -First 12
  Say ('[' + $label + '] freeRAM_GB=' + $free + ' gpu=[' + $gpu + ']')
  $table = ($top | Format-Table -AutoSize | Out-String).TrimEnd()
  if ($table) { Say $table }
  return $free
}
Say '=== BEFORE ==='
$before = Snapshot 'before'
$closed = @()
foreach ($name in $Names) {
  $all = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
  Say ($name + '_processes=' + $all.Count)
  if ($all.Count -gt 0) {
    $table = ($all | Select-Object Id, MainWindowHandle, MainWindowTitle | Format-Table -AutoSize | Out-String).TrimEnd()
    if ($table) { Say $table }
  }
  $procs = @($all | Where-Object { $_.MainWindowHandle -ne 0 })
  foreach ($p in $procs) {
    $requested = $false
    if (-not $WhatIfOnly) {
      try { $requested = [bool]$p.CloseMainWindow() } catch { $requested = $false }
    }
    Say ('graceful close (CloseMainWindow) ' + $name + ' pid=' + $p.Id + ' handle=' + $p.MainWindowHandle + ' title=' + $p.MainWindowTitle + ' WhatIfOnly=' + [bool]$WhatIfOnly + ' requested=' + $requested)
    if ($requested) { $closed += $name }
  }
}
if ($closed.Count -gt 0) { Start-Sleep -Seconds 6 }
Say '=== AFTER ==='
$after = Snapshot 'after'
Say ('closed=' + ($closed -join ',') + ' freeRAM_delta_GB=' + [math]::Round($after - $before, 2))
Say ('report=' + $report)
[IO.File]::WriteAllLines($report, $script:lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Output ('report=' + $report)
