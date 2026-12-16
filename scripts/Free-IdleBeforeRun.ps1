# Pre-run idle-resource freeing for GTX1060 runs. Safe list only: gracefully closes idle user apps.
# NEVER touches: Orca, Codex, OpenCode, cua-driver, Defender (MsMpEng), System, explorer, or the game runtime (larp/vodka).
param([switch]$WhatIfOnly)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$logDir = Join-Path $PSScriptRoot '..\logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$report = Join-Path $logDir ('preflight-free-' + $ts + '.txt')
function Snapshot($label) {
  $os = Get-CimInstance Win32_OperatingSystem
  $free = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
  $gpu = (& nvidia-smi --query-gpu=memory.used,memory.free,utilization.gpu,temperature.gpu --format=csv,noheader 2>$null | Out-String).Trim()
  $top = Get-Process | Group-Object ProcessName | ForEach-Object { [pscustomobject]@{Name=$_.Name; WS_MB=[math]::Round((($_.Group | Measure-Object WorkingSet64 -Sum).Sum)/1MB,0); Count=$_.Count} } | Sort-Object WS_MB -Descending | Select-Object -First 12
  Write-Host ('[' + $label + '] freeRAM_GB=' + $free + ' gpu=[' + $gpu + ']')
  $top | Format-Table -AutoSize | Out-String | Write-Host
  return $free
}
Write-Output '=== BEFORE ==='
$before = Snapshot 'before'
@('chrome','Medal','RazerCortex','ArmouryCrate') | Out-Null
$closed = @()
foreach ($name in @('chrome','steam','Discord','Medal','RazerCortex','ArmouryCrate')) {
  $allChrome = Get-Process -Name $name -ErrorAction SilentlyContinue
  Write-Host ('chrome_processes=' + @($allChrome).Count)
  $allChrome | Select-Object Id, MainWindowHandle, MainWindowTitle | Format-Table -AutoSize | Out-String | Write-Host
  $procs = $allChrome | Where-Object { $_.MainWindowHandle -ne 0 }
  foreach ($p in $procs) {
    Write-Host ('graceful close (CloseMainWindow) ' + $name + ' pid=' + $p.Id + ' handle=' + $p.MainWindowHandle + ' title=' + $p.MainWindowTitle + ' WhatIfOnly=' + [bool]$WhatIfOnly)
    if (-not $WhatIfOnly) { [void]$p.CloseMainWindow(); $closed += $name }
  }
}
if ($closed.Count -gt 0) { Start-Sleep -Seconds 6 }
Write-Output '=== AFTER ==='
$after = Snapshot 'after'
Write-Output ('closed=' + ($closed -join ',') + ' freeRAM_delta_GB=' + [math]::Round($after - $before, 2))
Write-Output ('report_dir=' + $logDir + ' (rerun with -WhatIfOnly to preview; run before each launch)')
