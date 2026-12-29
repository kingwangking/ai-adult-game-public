[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GodotExe,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][string]$Scene,
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [string]$CancellationFile,
    [ValidateRange(10,600)][int]$TimeoutSeconds = 120
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
if (Test-Path -LiteralPath $EvidenceRoot) { throw 'Choose a new evidence directory.' }
$previewRoots = @('res://content/production/','res://scenes/levels/','res://scenes/menus/','res://scenes/nps/')
$allowedRoot = @($previewRoots | Where-Object { $Scene.StartsWith($_, [StringComparison]::Ordinal) }).Count -gt 0
if (!$allowedRoot -or !$Scene.EndsWith('.tscn') -or $Scene.Contains('..') -or $Scene.Contains('\')) { throw 'Preview requires a project content, World, menu, or NPS Scene without path traversal.' }
$project = (Resolve-Path -LiteralPath $ProjectPath).Path
if (!(Test-Path -LiteralPath (Join-Path $project $Scene.Substring(6)))) { throw 'Scene missing.' }
$prior = @{}
try {
    foreach ($name in @('APPDATA','LOCALAPPDATA')) {
        $prior[$name] = [Environment]::GetEnvironmentVariable($name,'Process')
        $folder = Join-Path $EvidenceRoot $name.ToLowerInvariant()
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        [Environment]::SetEnvironmentVariable($name,$folder,'Process')
    }
    $result = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--path',$project,'--scene',$Scene) -StdoutPath (Join-Path $EvidenceRoot 'stdout.log') -StderrPath (Join-Path $EvidenceRoot 'stderr.log') -TimeoutSeconds $TimeoutSeconds -CancellationFile $CancellationFile
    $result | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $EvidenceRoot 'process.json')
} finally {
    foreach ($name in $prior.Keys) { [Environment]::SetEnvironmentVariable($name,$prior[$name],'Process') }
}
