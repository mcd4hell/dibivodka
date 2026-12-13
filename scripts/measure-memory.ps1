[CmdletBinding(DefaultParameterSetName = 'Process')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Process')]
    [ValidateRange(1, 2147483647)]
    [int]$ProcessId,

    [Parameter(Mandatory, ParameterSetName = 'System')]
    [switch]$SystemOnly,

    [ValidateRange(1, 3600)]
    [int]$Seconds = 120,

    [Parameter(Mandatory)]
    [string]$CsvPath
)

$ErrorActionPreference = 'Stop'
$target = $null
$startedAt = $null
if (!$SystemOnly) {
    $target = Get-Process -Id $ProcessId
    $startedAt = $target.StartTime
}
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($CsvPath)
if (Test-Path -LiteralPath $outputPath) {
    throw 'The CSV already exists. Choose a new path for this run.'
}

$rows = [System.Collections.Generic.List[object]]::new()
$timer = [System.Diagnostics.Stopwatch]::StartNew()
$nextSample = 0
while ($nextSample -lt $Seconds) {
    $delay = $nextSample * 1000 - $timer.ElapsedMilliseconds
    if ($delay -gt 0) { Start-Sleep -Milliseconds $delay }
    if ($timer.Elapsed.TotalSeconds -ge $Seconds) { break }

    $process = $null
    if ($target) {
        $process = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess=$ProcessId"
        $current = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        if (!$current -or $current.StartTime -ne $startedAt) { break }
    }

    if ($SystemOnly -or $process) {
        $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
        $privateRam = $null
        $privateCommit = $null
        if ($process) {
            $privateRam = [math]::Round($process.WorkingSetPrivate / 1MB, 1)
            $privateCommit = [math]::Round($process.PrivateBytes / 1MB, 1)
        }
        $rows.Add([pscustomobject]@{
            ElapsedSeconds       = [math]::Round($timer.Elapsed.TotalSeconds, 2)
            PrivateWorkingSetMiB = $privateRam
            PrivateCommitMiB     = $privateCommit
            AvailableRamMiB      = $memory.AvailableMBytes
            CommitHeadroomMiB    = [math]::Round(($memory.CommitLimit - $memory.CommittedBytes) / 1MB, 1)
            PagesInputPerSecond  = $memory.PagesInputPersec
        })
    }

    # A slow counter query may miss a sample. Resume at the next time slot.
    $nextSample = [math]::Max($nextSample + 1, [math]::Ceiling($timer.Elapsed.TotalSeconds))
}

if (!$rows.Count) { throw 'No memory samples were collected.' }
$csvOptions = @{
    LiteralPath = $outputPath
    NoClobber = $true
    Encoding = 'UTF8'
}
if ($PSVersionTable.PSVersion.Major -lt 6) { $csvOptions.NoTypeInformation = $true }
$rows | Export-Csv @csvOptions
$sortedRam = @($rows.AvailableRamMiB | Sort-Object)
$midLow = [int][math]::Floor(($rows.Count - 1) / 2)
$midHigh = [int][math]::Floor($rows.Count / 2)
$scopeLabel = 'System'
if ($target) { $scopeLabel = $target.ProcessName }
$summary = [ordered]@{
    Scope                  = $scopeLabel
    Samples                = $rows.Count
    ElapsedSeconds         = [math]::Round($timer.Elapsed.TotalSeconds, 1)
    MinAvailableRamMiB     = ($rows | Measure-Object AvailableRamMiB -Minimum).Minimum
    MedianAvailableRamMiB  = ($sortedRam[$midLow] + $sortedRam[$midHigh]) / 2
    PeakPagesInputPerSecond = ($rows | Measure-Object PagesInputPerSecond -Maximum).Maximum
    Csv                    = $outputPath
}
if ($target) {
    $summary.PeakPrivateRamMiB = ($rows | Measure-Object PrivateWorkingSetMiB -Maximum).Maximum
    $summary.PeakPrivateCommitMiB = ($rows | Measure-Object PrivateCommitMiB -Maximum).Maximum
}
[pscustomobject]$summary
