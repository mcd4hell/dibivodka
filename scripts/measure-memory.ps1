[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateRange(1, 2147483647)]
    [int]$ProcessId,

    [ValidateRange(1, 3600)]
    [int]$Seconds = 120,

    [Parameter(Mandatory)]
    [string]$CsvPath
)

$ErrorActionPreference = 'Stop'
$target = Get-Process -Id $ProcessId
$startedAt = $target.StartTime
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($CsvPath)
if (Test-Path -LiteralPath $outputPath) {
    throw 'The CSV already exists. Choose a new path for this run.'
}

$rows = [System.Collections.Generic.List[object]]::new()
$timer = [System.Diagnostics.Stopwatch]::StartNew()
for ($second = 0; $second -lt $Seconds; $second++) {
    $delay = $second * 1000 - $timer.ElapsedMilliseconds
    if ($delay -gt 0) { Start-Sleep -Milliseconds $delay }

    $process = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess=$ProcessId"
    $current = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
    if (!$current -or $current.StartTime -ne $startedAt) { break }
    if (!$process) { continue }
    $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
    $rows.Add([pscustomobject]@{
        ElapsedSeconds       = [math]::Round($timer.Elapsed.TotalSeconds, 2)
        PrivateWorkingSetMiB = [math]::Round($process.WorkingSetPrivate / 1MB, 1)
        PrivateCommitMiB     = [math]::Round($process.PrivateBytes / 1MB, 1)
        AvailableRamMiB      = $memory.AvailableMBytes
        CommitHeadroomMiB    = [math]::Round(($memory.CommitLimit - $memory.CommittedBytes) / 1MB, 1)
        PagesInputPerSecond  = $memory.PagesInputPersec
    })
}

if (!$rows.Count) { throw 'No samples were collected for that process.' }
$rows | Export-Csv -LiteralPath $outputPath -NoTypeInformation -NoClobber -Encoding UTF8
[pscustomobject]@{
    Process              = $target.ProcessName
    Samples              = $rows.Count
    ElapsedSeconds       = [math]::Round($timer.Elapsed.TotalSeconds, 1)
    PeakPrivateRamMiB    = ($rows | Measure-Object PrivateWorkingSetMiB -Maximum).Maximum
    PeakPrivateCommitMiB = ($rows | Measure-Object PrivateCommitMiB -Maximum).Maximum
    MinAvailableRamMiB   = ($rows | Measure-Object AvailableRamMiB -Minimum).Minimum
    Csv                  = $outputPath
}
