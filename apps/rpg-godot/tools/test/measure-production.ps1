<# Measures the existing 20-cycle bound workload in an already imported isolated project.
   Raw samples are retained; nearest-rank P95 is computed separately for each display mode. #>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GodotExe,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [Parameter(Mandatory)][string]$OpeningArtRoot,
    [ValidateSet('headless','native')][string]$DisplayMode = 'headless',
    [ValidateRange(1,10)][int]$Runs = 3
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
. (Join-Path $PSScriptRoot '../content/content-process-evidence.ps1')
if (Test-Path -LiteralPath $EvidenceRoot) { throw 'EvidenceRoot must be new.' }
$project = (Resolve-Path -LiteralPath $ProjectPath).Path
New-Item -ItemType Directory -Path $EvidenceRoot | Out-Null
$prior = @{}
$rows = @()
function Get-P95($Values) {
    $sorted = @($Values | Sort-Object)
    if ($sorted.Count -lt 20) { throw 'Insufficient samples.' }
    return $sorted[[Math]::Ceiling($sorted.Count * 0.95) - 1]
}
try {
    foreach ($name in @('APPDATA','LOCALAPPDATA','GV001_OPENING_FLOW','GV001_CONTENT_PROFILE','OPENING_ART_TRIAL','OPENING_ART_ROOT','OPENING_WALK_ART_ROOT')) {
        $prior[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
    }
    $env:GV001_OPENING_FLOW = 'opening'
    $env:GV001_CONTENT_PROFILE = 'technical-placeholder'
    $env:OPENING_ART_TRIAL = ''
    $env:OPENING_ART_ROOT = (Resolve-Path -LiteralPath $OpeningArtRoot).Path
    $env:OPENING_WALK_ART_ROOT = $env:OPENING_ART_ROOT
    foreach ($run in 1..$Runs) {
        $runRoot = Join-Path $EvidenceRoot "run-$run"
        $env:APPDATA = Join-Path $runRoot 'appdata'
        $env:LOCALAPPDATA = Join-Path $runRoot 'localappdata'
        New-Item -ItemType Directory -Path $env:APPDATA,$env:LOCALAPPDATA -Force | Out-Null
        $arguments = @('--path',$project,'--scene','res://tests/nps/frm_w4_soak_runner.tscn')
        if ($DisplayMode -eq 'headless') { $arguments = @('--headless') + $arguments }
        $arguments += @('--','mode=bound','cycles=20','sample_metrics=true')
        $result = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments $arguments -TimeoutSeconds 90 -StdoutPath (Join-Path $runRoot 'stdout.log') -StderrPath (Join-Path $runRoot 'stderr.log')
        $diagnostics = Get-ContentProcessDiagnostics ($result.Stdout + "`n" + $result.Stderr)
        if (!$result.ExitCodeCaptured -or $result.ExitCode -ne 0 -or $result.TimedOut -or $diagnostics.UnexpectedDiagnostics.Count -gt 0 -or $result.Stdout -notmatch 'GV001_BOUND_SOAK_RESULT cycles=20 completed=20 aborted=5 skipped=15 readonly_replays=15 failed=0') { throw "Workload failed: $runRoot" }
        $markers = [regex]::Matches($result.Stdout, '(?m)^TYPE_PRODUCTION_METRICS (.+)\r?$')
        if ($markers.Count -ne 1) { throw 'Missing or ambiguous metrics.' }
        $raw = $markers[0].Groups[1].Value | ConvertFrom-Json
        if (($DisplayMode -eq 'headless') -ne ($raw.display_server -eq 'headless')) { throw 'Wrong display server.' }
        $raw | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $runRoot 'raw.json')
        $row = [ordered]@{ run=$run; display_server=$raw.display_server; samples=$raw.frame_usec.Count; frame_p95_usec=(Get-P95 $raw.frame_usec); process_p95_usec=(Get-P95 $raw.process_usec); peak_memory_bytes=($raw.memory_bytes | Measure-Object -Maximum).Maximum; baseline_shutdown_diagnostic=$diagnostics.BaselineShutdownDiagnostic }
        $rows += [pscustomobject]$row
        $row | ConvertTo-Json -Compress | Write-Output
    }
    [ordered]@{ mode=$DisplayMode; method='nearest-rank ceil(0.95*N)'; runs=$rows; frame_p95_upper_usec=($rows.frame_p95_usec | Measure-Object -Maximum).Maximum; process_p95_upper_usec=($rows.process_p95_usec | Measure-Object -Maximum).Maximum; peak_memory_upper_bytes=($rows.peak_memory_bytes | Measure-Object -Maximum).Maximum; runner_sha256=(Get-FileHash -LiteralPath (Join-Path $project 'tests/nps/frm_w4_soak_runner.gd')).Hash } | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $EvidenceRoot 'metrics.json')
} finally {
    foreach ($name in $prior.Keys) { [Environment]::SetEnvironmentVariable($name,$prior[$name],'Process') }
}
