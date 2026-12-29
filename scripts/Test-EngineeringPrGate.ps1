[CmdletBinding()]
param(
    [ValidateSet('Technical','Preview','Release')][string]$Purpose = 'Technical'
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).ProviderPath
$project = Join-Path $repo 'apps/rpg-godot'
$profilePath = Join-Path $project 'tools/package/opening-art-runtime-profile.json'
$profile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
if ($profile.schema_version -ne 1 -or $profile.profile_class -cne 'technical-placeholder-runtime' -or
    $profile.profile_id -cne 'gv001-opening-art-technical-runtime-v1' -or $profile.files.Count -ne 3) {
    throw 'Unexpected technical opening art profile'
}
if ($Purpose -eq 'Release') {
    throw 'Release blocked: current opening art profile is a technical placeholder'
}
$builder = Get-Content -LiteralPath (Join-Path $project 'tools/package/build-windows-debug-candidate.ps1') -Raw
if ($builder -notmatch '\[ValidateSet\("technical-placeholder"\)\]\[string\]\$ContentProfile' -or
    $builder -notmatch 'Internal-Candidate\.zip') {
    throw 'Candidate builder no longer enforces the expected internal technical boundary'
}
$tests = @(
    'scripts/assets/Test-LocalAssetSharing.ps1',
    'apps/rpg-godot/tools/test/run-regressions.ps1',
    'apps/rpg-godot/tools/test/run-program-ready.ps1'
)
foreach ($relative in $tests) {
    & pwsh -NoProfile -File (Join-Path $repo $relative) -SelfTest
    if ($LASTEXITCODE -ne 0) { throw "SelfTest failed: $relative" }
}
foreach ($relative in @('test-candidate-name-validation.ps1','test-windows-export-log-gate.ps1')) {
    & pwsh -NoProfile -File (Join-Path $project "tools/package/$relative")
    if ($LASTEXITCODE -ne 0) { throw "Package check failed: $relative" }
}
Write-Output "ENGINEERING_PR_GATE status=PASS purpose=$Purpose profile=$($profile.profile_class)"
