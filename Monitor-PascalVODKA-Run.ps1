param(
    [Parameter(Mandatory=$true)][int]$ProcessId,
    [int]$TelemetryMilliseconds = 1000
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$logDir = Join-Path $root 'logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$csv = Join-Path $logDir ("telemetry-{0}.csv" -f $stamp)
'UTC,PID,FreeRAMGiB,PrivateGiB,WorkingSetGiB,CPUPercent,GPUUtilPct,VRAMUsedMiB,VRAMTotalMiB,GPUTempC,GPUPowerW,PagefileUsageMB,CDriveFreeGiB,DDriveFreeGiB,Warning' | Set-Content -LiteralPath $csv -Encoding UTF8
$expectedExe = [IO.Path]::GetFullPath((Join-Path $root 'vodka.exe'))
$initialTarget = Get-Process -Id $ProcessId -ErrorAction Stop
if (-not $initialTarget.Path -or [IO.Path]::GetFullPath($initialTarget.Path) -ine $expectedExe) { throw 'Refusing to monitor a PID that is not this runtime executable.' }
$smi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if (-not $smi) { Write-Host 'nvidia-smi not found on PATH; GPU columns will be blank (CPU/RAM/disk logging continues).' }
$memoryType = 'using System; using System.Runtime.InteropServices; using System.ComponentModel; [StructLayout(LayoutKind.Sequential)] public struct MEMORYSTATUSEX { public uint dwLength; public uint dwMemoryLoad; public ulong ullTotalPhys; public ulong ullAvailPhys; public ulong ullTotalPageFile; public ulong ullAvailPageFile; public ulong ullTotalVirtual; public ulong ullAvailVirtual; public ulong ullAvailExtendedVirtual; } public static class FastPhysicalMemory { [DllImport("kernel32.dll", SetLastError=true)] public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer); public static ulong AvailableBytes() { var s = new MEMORYSTATUSEX(); s.dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX)); if (!GlobalMemoryStatusEx(ref s)) throw new Win32Exception(Marshal.GetLastWin32Error()); return s.ullAvailPhys; } }'
Add-Type -TypeDefinition $memoryType
$cpuCount = [math]::Max(1,(Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors)
$lastCpuSeconds = $null
$lastTelemetry = [datetime]::MinValue
Write-Host "Telemetry only for verified runtime PID $ProcessId; no memory threshold stops the process. CSV: $csv"
while ($true) {
    $now = Get-Date
    if (($now - $lastTelemetry).TotalMilliseconds -ge $TelemetryMilliseconds) {
        $p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        $sameExe = $false
        if ($p) {
            try { $sameExe = [bool]($p.Path -and ([IO.Path]::GetFullPath($p.Path) -ieq $expectedExe)) } catch { $sameExe = $false }
        }
        if (-not $sameExe) { break }
        $freeGiB = [double][FastPhysicalMemory]::AvailableBytes() / 1GB
        $cpuSeconds = $p.TotalProcessorTime.TotalSeconds
        $elapsed = if ($lastTelemetry -eq [datetime]::MinValue) { 0 } else { ($now - $lastTelemetry).TotalSeconds }
        $cpuPct = if ($null -ne $lastCpuSeconds -and $elapsed -gt 0) { [math]::Round((($cpuSeconds - $lastCpuSeconds) / ($elapsed * $cpuCount)) * 100,1) } else { 0 }
        $lastCpuSeconds = $cpuSeconds
        $lastTelemetry = $now
        $v = @()
        if ($smi) {
            $g = & $smi.Source --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw --format=csv,noheader,nounits 2>$null
            $first = @($g | Where-Object { $_ } | Select-Object -First 1)
            if ($first.Count -gt 0) { $v = @([string]$first[0] -split ',\s*') }
        }
        $pagefileUsage = 0
        try { $pf = Get-CimInstance Win32_PageFileUsage; $pagefileUsage = [int](($pf | Measure-Object CurrentUsage -Sum).Sum) } catch {}
        $cFree = $null; $dFree = $null
        try { $cFree = [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace/1GB,1) } catch {}
        try { $dFree = [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='D:'").FreeSpace/1GB,1) } catch {}
        $warn = if ($freeGiB -lt 1.5) { 'CRITICAL_RAM' } elseif ($freeGiB -lt 3.0) { 'LOW_RAM' } else { '' }
        [pscustomobject]@{
            UTC = $now.ToUniversalTime().ToString('o')
            PID = $ProcessId
            FreeRAMGiB = [math]::Round($freeGiB,2)
            PrivateGiB = [math]::Round($p.PrivateMemorySize64/1GB,2)
            WorkingSetGiB = [math]::Round($p.WorkingSet64/1GB,2)
            CPUPercent = $cpuPct
            GPUUtilPct = if($v.Count -ge 1){$v[0].Trim()}else{''}
            VRAMUsedMiB = if($v.Count -ge 2){$v[1].Trim()}else{''}
            VRAMTotalMiB = if($v.Count -ge 3){$v[2].Trim()}else{''}
            GPUTempC = if($v.Count -ge 4){$v[3].Trim()}else{''}
            GPUPowerW = if($v.Count -ge 5){$v[4].Trim()}else{''}
            PagefileUsageMB = $pagefileUsage
            CDriveFreeGiB = $cFree
            DDriveFreeGiB = $dFree
            Warning = $warn
        } | Export-Csv -LiteralPath $csv -Append -NoTypeInformation
        if ($warn) { Write-Warning "${warn}: available RAM $([math]::Round($freeGiB,2)) GiB; telemetry only, runtime remains running." }
    }
    Start-Sleep -Milliseconds 250
}
Write-Host "Target process ended or PID identity changed. Telemetry saved to $csv"
