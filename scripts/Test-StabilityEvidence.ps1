[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [Parameter(Mandatory)][string]$ExpectedCommit
)
$ErrorActionPreference = 'Stop'
if ($ExpectedCommit -cnotmatch '^[a-f0-9]{40}$') { throw 'ExpectedCommit must be a full lowercase SHA' }
$root = (Resolve-Path -LiteralPath $EvidenceRoot).ProviderPath
$program = Get-Content -LiteralPath (Join-Path $root 'm7-program/program-ready-result.json') -Raw | ConvertFrom-Json
if ($program.source.source_commit -cne $ExpectedCommit -or $program.source.source_tree_dirty -ne $false -or
    $program.status -cne 'TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED') { throw 'Program evidence identity or status differs' }
$summary = Get-Content -LiteralPath (Join-Path $root 'm7-program/regressions/summary.txt') -Raw
if ($summary -notmatch "(?m)^Source HEAD: $ExpectedCommit\s*$" -or $summary -notmatch '(?m)^Passed: 94\s*$' -or
    $summary -notmatch '(?m)^Failed: 0\s*$' -or $summary -notmatch '(?m)^Exit codes missing: 0\s*$') {
    throw 'Full regression summary is incomplete'
}
$limits = @{
    headless = @{frame=134328;process=164600;memory=54011792}
    native = @{frame=135987;process=208433;memory=59726555}
}
$results = @()
function Get-P95($Values) {
    $sorted = @($Values | Sort-Object)
    if ($sorted.Count -lt 20) { throw 'Insufficient raw performance samples' }
    return $sorted[[Math]::Ceiling($sorted.Count * 0.95) - 1]
}
foreach ($mode in 'headless','native') {
    $dir = Join-Path $root "m7-performance-$mode"
    $metrics = Get-Content -LiteralPath (Join-Path $dir 'metrics.json') -Raw | ConvertFrom-Json
    if ($metrics.mode -cne $mode -or $metrics.runs.Count -ne 3) { throw "Invalid $mode run count" }
    $ids = [Collections.Generic.HashSet[int]]::new()
    foreach ($run in $metrics.runs) {
        if ($run.run -notin 1,2,3 -or !$ids.Add([int]$run.run)) { throw 'Invalid run identity' }
        $raw = Get-Content -LiteralPath (Join-Path $dir "run-$($run.run)/raw.json") -Raw | ConvertFrom-Json
        $frame = Get-P95 $raw.frame_usec
        $process = Get-P95 $raw.process_usec
        $memory = ($raw.memory_bytes | Measure-Object -Maximum).Maximum
        if ($frame -ne $run.frame_p95_usec -or $process -ne $run.process_p95_usec -or $memory -ne $run.peak_memory_bytes -or
            (($mode -eq 'headless') -ne ($raw.display_server -eq 'headless'))) { throw "Raw samples differ: $mode run $($run.run)" }
        if ($run.samples -lt 20 -or $run.frame_p95_usec -gt $limits[$mode].frame -or
            $run.process_p95_usec -gt $limits[$mode].process -or $run.peak_memory_bytes -gt $limits[$mode].memory) {
            throw "Performance budget exceeded: $mode run $($run.run)"
        }
        $log = Get-Content -LiteralPath (Join-Path $dir "run-$($run.run)/stdout.log") -Raw
        if ($log -notmatch 'GV001_BOUND_SOAK_RESULT cycles=20 completed=20 aborted=5 skipped=15 readonly_replays=15 failed=0 nodes_baseline=9 nodes_max=\d+ nodes_final=9 active_audio_baseline=0 active_audio_max=\d+ active_audio_final=0') {
            throw "Soak lifecycle evidence invalid: $mode run $($run.run)"
        }
    }
    if (($metrics.runs.frame_p95_usec | Measure-Object -Maximum).Maximum -ne $metrics.frame_p95_upper_usec -or
        ($metrics.runs.process_p95_usec | Measure-Object -Maximum).Maximum -ne $metrics.process_p95_upper_usec -or
        ($metrics.runs.peak_memory_bytes | Measure-Object -Maximum).Maximum -ne $metrics.peak_memory_upper_bytes) {
        throw "Performance aggregate differs: $mode"
    }
    $results += [ordered]@{mode=$mode;frame_p95_upper_usec=$metrics.frame_p95_upper_usec;process_p95_upper_usec=$metrics.process_p95_upper_usec;peak_memory_upper_bytes=$metrics.peak_memory_upper_bytes}
}
[ordered]@{status='PASS';source=$ExpectedCommit;results=$results;gui='NOT_VERIFIED';scope='existing bound workload only'} | ConvertTo-Json -Depth 6
