<# Validate the production exclusion preset in an already imported isolated project.
   The resulting ZIP is internal evidence, never a release authorization. #>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GodotExe,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$EvidenceRoot
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
. (Join-Path $PSScriptRoot '../content/content-process-evidence.ps1')
if (Test-Path -LiteralPath $EvidenceRoot) { throw 'Evidence directory must be new.' }
$project = (Resolve-Path -LiteralPath $ProjectPath).Path
if (!(Test-Path -LiteralPath (Join-Path $project '.godot/global_script_class_cache.cfg'))) { throw 'Use an imported isolated copy.' }
New-Item -ItemType Directory -Path $EvidenceRoot | Out-Null
$evidence = (Resolve-Path -LiteralPath $EvidenceRoot).Path
$prior = @{}
try {
    foreach ($name in @('APPDATA','LOCALAPPDATA')) {
        $prior[$name] = [Environment]::GetEnvironmentVariable($name,'Process')
        $folder = Join-Path $evidence $name
        New-Item -ItemType Directory -Path $folder | Out-Null
        [Environment]::SetEnvironmentVariable($name,$folder,'Process')
    }
    $zip = Join-Path $evidence 'production-profile.zip'
    $export = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--headless','--path',$project,'--export-pack','Windows Production Review',$zip) -StdoutPath (Join-Path $evidence 'export.stdout.log') -StderrPath (Join-Path $evidence 'export.stderr.log') -TimeoutSeconds 180
    if (!$export.Finished -or !$export.ExitCodeCaptured -or $export.ExitCode -ne 0 -or !(Test-Path -LiteralPath $zip)) { throw 'Profile export failed.' }
    $exportDiagnostics = Get-ContentProcessDiagnostics ($export.Stdout + "`n" + $export.Stderr)
    if ($exportDiagnostics.UnexpectedDiagnostics.Count -gt 0 -or ($export.Stdout + $export.Stderr) -match 'SCRIPT ERROR:|Parse Error:|Compile Error:') { throw 'Profile export emitted diagnostics.' }
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $members = @($archive.Entries | ForEach-Object FullName)
        $forbidden = @($members | Where-Object { $_ -match '^(tests/|tools/|addons/content_production/|content/production/type-engine/)' })
        if ($forbidden.Count) { throw "Technical members leaked: $($forbidden -join ', ')" }
        $members | Set-Content -LiteralPath (Join-Path $evidence 'members.txt')
    } finally { $archive.Dispose() }
    $run = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--headless','--main-pack',$zip,'--quit-after','120') -StdoutPath (Join-Path $evidence 'runtime.stdout.log') -StderrPath (Join-Path $evidence 'runtime.stderr.log') -TimeoutSeconds 60
    $diagnostics = Get-ContentProcessDiagnostics ($run.Stdout + "`n" + $run.Stderr)
    $ok = $run.Finished -and $run.ExitCodeCaptured -and $run.ExitCode -eq 0 -and $diagnostics.UnexpectedDiagnostics.Count -eq 0 -and ($run.Stdout + $run.Stderr) -notmatch 'SCRIPT ERROR:|Parse Error:|Compile Error:'
    [ordered]@{ ok=$ok; preset='Windows Production Review'; internal_only=$true; project=$project; preset_sha256=(Get-FileHash -LiteralPath (Join-Path $project 'export_presets.cfg')).Hash; zip_sha256=(Get-FileHash -LiteralPath $zip).Hash; members=$members.Count; forbidden_members=$forbidden; runtime_exit=$run.ExitCode; diagnostics=$diagnostics } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence 'result.json')
    if (!$ok) { throw 'Production profile runtime smoke failed.' }
    Write-Output "PRODUCTION_PROFILE_RESULT status=PASS members=$($members.Count) forbidden=0"
} finally {
    foreach ($name in $prior.Keys) { [Environment]::SetEnvironmentVariable($name,$prior[$name],'Process') }
}
