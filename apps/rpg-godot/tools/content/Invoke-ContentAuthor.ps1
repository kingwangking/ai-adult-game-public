<#
.SYNOPSIS
Runs the native content author Scene with isolated user data and strict log checking.
.DESCRIPTION
Use an already imported isolated project. Source is never imported by this wrapper.
The author tool only writes new content/production files, never registers them.
EvidenceRoot must be new. See README.md for the resource production recipe.
.EXAMPLE
& ./Invoke-ContentAuthor.ps1 -GodotExe $env:GODOT_EXE -ProjectPath D:/verification/project -EvidenceRoot D:/verification/validate-001 -Arguments @('action=validate','source=res://resources/performances/presentation-routes.tres')
#>
[CmdletBinding()]
param(
    [string]$GodotExe = $env:GODOT_EXE,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [string[]]$Arguments = @(),
    [ValidateSet('validate-batch','compare-batch','snapshot-batch')][string]$Action,
    [string]$Source,
    [string]$Target,
    [string]$Output,
    [ValidateRange(1, 600)][int]$TimeoutSeconds = 60
)
$ErrorActionPreference = 'Stop'
if ($Action) {
    if ($Arguments.Count -gt 0 -or !$Source) { throw 'Use either Arguments or Action/Source.' }
    $Arguments = @("action=$Action", "source=$Source")
    if ($Target) { $Arguments += "target=$Target" }
    if ($Output) { $Arguments += "output=$Output" }
}
if ($Arguments.Count -eq 0) { throw 'Content arguments are required.' }
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
. (Join-Path $PSScriptRoot 'content-process-evidence.ps1')
if (Test-Path -LiteralPath $EvidenceRoot) { throw 'EvidenceRoot already exists; choose a new directory.' }
$project = (Resolve-Path -LiteralPath $ProjectPath).Path
if (!(Test-Path -LiteralPath (Join-Path $project '.godot/global_script_class_cache.cfg'))) { throw 'Project requires isolated editor import first.' }
if (!(Test-Path -LiteralPath $GodotExe -PathType Leaf)) { throw 'GodotExe is missing.' }
New-Item -ItemType Directory -Path $EvidenceRoot | Out-Null
$evidence = (Resolve-Path -LiteralPath $EvidenceRoot).Path
$priorEnvironment = @{}
try {
    foreach ($entry in @{ APPDATA='appdata'; LOCALAPPDATA='localappdata'; TEMP='temp'; TMP='temp' }.GetEnumerator()) {
        $priorEnvironment[$entry.Key] = [Environment]::GetEnvironmentVariable($entry.Key, 'Process')
        $path = Join-Path $evidence $entry.Value
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        [Environment]::SetEnvironmentVariable($entry.Key, $path, 'Process')
    }
    $result = Invoke-R2RLoggedProcess -FilePath $GodotExe -WorkingDirectory $project -TimeoutSeconds $TimeoutSeconds `
        -Arguments (@('--headless','--path',$project,'--scene','res://tools/content/author-content.tscn','--') + $Arguments) `
        -StdoutPath (Join-Path $evidence 'stdout.log') -StderrPath (Join-Path $evidence 'stderr.log')
} finally {
    foreach ($key in $priorEnvironment.Keys) { [Environment]::SetEnvironmentVariable($key, $priorEnvironment[$key], 'Process') }
}
$transcript = $result.Stdout + "`n" + $result.Stderr
$diagnostics = Get-ContentProcessDiagnostics $transcript
$baseline = $diagnostics.BaselineShutdownDiagnostic
$unexpected = $diagnostics.UnexpectedDiagnostics
$markers = [regex]::Matches($result.Stdout, '(?m)^CONTENT_AUTHOR_RESULT (.+)\r?$')
$payload = $null
if ($markers.Count -eq 1) { try { $payload = $markers[0].Groups[1].Value | ConvertFrom-Json } catch {} }
$ok = $result.Finished -and $result.ExitCodeCaptured -and !$result.TimedOut -and $result.ExitCode -eq 0 -and $unexpected.Count -eq 0 -and $null -ne $payload -and $payload.ok -eq $true
[ordered]@{ ok=$ok; exit_code=$result.ExitCode; timed_out=$result.TimedOut; errors=$diagnostics.UnexpectedErrors; unexpected_shutdown_warnings=$diagnostics.UnexpectedShutdownWarnings; unexpected_diagnostics=$unexpected; baseline_shutdown_diagnostic=$baseline; result=$payload } | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $evidence 'result.json') -Encoding utf8
if (!$ok) { throw "Content author failed; inspect $evidence/result.json" }
$payload | ConvertTo-Json -Depth 12
