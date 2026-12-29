<# Reads explicitly selected accepted-baseline saves through current SaveFileManager.
   Copies only named fixtures into an isolated user directory; originals never change. #>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GodotExe,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$FixtureRoot,
    [Parameter(Mandatory)][string[]]$SampleNames,
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{40}$')][string]$SourceCommit
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
. (Join-Path $PSScriptRoot '../content/content-process-evidence.ps1')
$project=(Resolve-Path -LiteralPath $ProjectPath).Path
$fixtures=(Resolve-Path -LiteralPath $FixtureRoot).Path
$evidence=[IO.Path]::GetFullPath($EvidenceRoot)
if(Test-Path -LiteralPath $evidence){throw 'EvidenceRoot must be new.'}
if($evidence.StartsWith($project.TrimEnd('\','/')+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){throw 'Evidence must be outside project.'}
if($SampleNames.Count -lt 4 -or @($SampleNames | Sort-Object -Unique).Count -ne $SampleNames.Count){throw 'At least four unique explicitly named samples required.'}
$name=[regex]::Match((Get-Content -Raw -LiteralPath (Join-Path $project 'project.godot')),'(?m)^config/name="([^"]+)"').Groups[1].Value
if(!$name){throw 'Project application name missing.'}
New-Item -ItemType Directory -Path $evidence | Out-Null
$prior=@{}
$receipts=@()
try {
    foreach($key in @('APPDATA','LOCALAPPDATA','TEMP','TMP')){
        $prior[$key]=[Environment]::GetEnvironmentVariable($key,'Process')
        $directory=Join-Path $evidence $key
        New-Item -ItemType Directory -Path $directory | Out-Null
        [Environment]::SetEnvironmentVariable($key,$directory,'Process')
    }
    $userInputs=Join-Path $env:APPDATA "Godot/app_userdata/$name/quality-legacy-inputs"
    New-Item -ItemType Directory -Path $userInputs | Out-Null
    foreach($sample in $SampleNames){
        if([IO.Path]::GetFileName($sample) -ne $sample -or $sample.Contains(':') -or $sample.Contains('..') -or !$sample.EndsWith('.tres')){throw 'Sample must be a safe leaf .tres name.'}
        $input=Join-Path $fixtures $sample
        $sha=(Get-FileHash -LiteralPath $input -Algorithm SHA256).Hash
        Copy-Item -LiteralPath $input -Destination (Join-Path $userInputs $sample)
        $receipts+= [ordered]@{name=$sample;original=$input;original_sha256=$sha;copied_sha256=(Get-FileHash -LiteralPath (Join-Path $userInputs $sample)).Hash}
    }
    $run=Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--headless','--path',$project,'--scene','res://tests/nps/quality_legacy_save_reader.tscn') -TimeoutSeconds 90 -StdoutPath (Join-Path $evidence 'stdout.log') -StderrPath (Join-Path $evidence 'stderr.log')
} finally { foreach($key in $prior.Keys){[Environment]::SetEnvironmentVariable($key,$prior[$key],'Process')} }
$diagnostics=Get-ContentProcessDiagnostics ($run.Stdout+"`n"+$run.Stderr)
$markers=[regex]::Matches($run.Stdout,'(?m)^QUALITY_LEGACY_SAVE_RESULT passed=(\d+) failed=0\r?$')
$unchanged=$true
foreach($receipt in $receipts){
    $receipt.after_sha256=(Get-FileHash -LiteralPath $receipt.original).Hash
    if($receipt.original_sha256 -ne $receipt.after_sha256 -or $receipt.copied_sha256 -ne $receipt.original_sha256){$unchanged=$false}
}
$ok=$run.Finished -and $run.ExitCodeCaptured -and $run.ExitCode -eq 0 -and !$run.TimedOut -and $diagnostics.UnexpectedDiagnostics.Count -eq 0 -and $unchanged -and $markers.Count -eq 1
if($markers.Count -eq 1){$ok=$ok -and [int]$markers[0].Groups[1].Value -eq $SampleNames.Count}
[ordered]@{ok=$ok;source_commit=$SourceCommit;exit_code=$run.ExitCode;exit_captured=$run.ExitCodeCaptured;originals_unchanged=$unchanged;inputs=$receipts;diagnostics=$diagnostics} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $evidence 'result.json')
if(!$ok){throw "Baseline save verification failed: $evidence/result.json"}
Write-Output "QUALITY_BASELINE_SAVES_RESULT passed=$($SampleNames.Count) failed=0 originals_unchanged=true source=$SourceCommit"
