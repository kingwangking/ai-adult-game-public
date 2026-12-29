[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RepositoryRoot,
    [Parameter(Mandatory)][string]$ExpectedCommit,
    [Parameter(Mandatory)][string]$ProgramRoot
)
$ErrorActionPreference = 'Stop'
if ($ExpectedCommit -cnotmatch '^[a-f0-9]{40}$') { throw 'ExpectedCommit must be a full lowercase commit SHA' }
$repo = (Resolve-Path -LiteralPath $RepositoryRoot).ProviderPath
$root = (Resolve-Path -LiteralPath $ProgramRoot).ProviderPath
$head = [string](& git -C $repo rev-parse HEAD)
if ($LASTEXITCODE -ne 0 -or $head -cne $ExpectedCommit) { throw 'Checkout HEAD does not match ExpectedCommit' }
$status = @(& git --no-optional-locks -C $repo status --porcelain --untracked-files=all)
if ($LASTEXITCODE -ne 0 -or $status.Count) { throw 'Checkout must be clean' }
$manifest = Get-Content -LiteralPath (Join-Path $root 'program-ready-input-manifest.json') -Raw | ConvertFrom-Json
$program = Get-Content -LiteralPath (Join-Path $root 'program-ready-result.json') -Raw | ConvertFrom-Json
$package = Get-Content -LiteralPath (Join-Path $root 'windows-debug-candidate/package-result.json') -Raw | ConvertFrom-Json
$suite = Get-Content -LiteralPath (Join-Path $root 'extracted-package-regressions/package-regression-result.json') -Raw | ConvertFrom-Json
$summary = Get-Content -LiteralPath (Join-Path $root 'regressions/summary.txt') -Raw
foreach ($commit in $manifest.source_commit,$program.source.source_commit,$package.source_commit,$suite.source_commit) {
    if ($commit -cne $ExpectedCommit) { throw 'Evidence source commit does not match ExpectedCommit' }
}
if ($manifest.source_tree_dirty -ne $false -or $program.source.source_tree_dirty -ne $false -or
    $package.source_tree_dirty -ne $false -or
    $program.status -cne 'TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED' -or
    $package.status -cne 'PASS' -or $suite.status -cne 'PASS') { throw 'Evidence status or source cleanliness is invalid' }
foreach ($stage in 'preflight','frozen-source','regression-suites','normal-save-process','windows-debug-package','extracted-package-regressions') {
    $matches = @($program.stages | Where-Object { $_.name -ceq $stage -and $_.status -ceq 'PASS' })
    if ($matches.Count -ne 1) { throw "Missing or failed program stage: $stage" }
}
if ($manifest.checkout_source_tree_sha256 -cne $program.source.checkout_source_tree_sha256 -or
    $manifest.frozen_profile_tree_sha256 -cne $program.source.frozen_profile_tree_sha256 -or
    $manifest.frozen_profile_tree_sha256 -ine $package.source_project_tree_sha256 -or
    $manifest.frozen_profile_tree_sha256 -ine $suite.source_tree_sha256) { throw 'Source tree manifests differ' }
if ($summary -notmatch "(?m)^Source HEAD: $ExpectedCommit\s*$" -or
    $summary -notmatch '(?m)^Expected cases: 94\s*$' -or $summary -notmatch '(?m)^Passed: 94\s*$' -or
    $summary -notmatch '(?m)^Failed: 0\s*$' -or $summary -notmatch '(?m)^Exit codes missing: 0\s*$') {
    throw 'Regression summary does not prove the expected complete run'
}
if ($suite.results.Count -ne 33 -or @($suite.results | Where-Object { !$_.passed -or !$_.exit_code_captured }).Count) {
    throw 'Package regressions are incomplete or failed'
}
$zip = Join-Path $root 'windows-debug-candidate/GV001-Program-Ready-Internal-Candidate.zip'
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
if ($hash -ine $package.zip_sha256 -or $hash -ine $suite.package_zip_sha256) { throw 'Package bytes do not match both receipts' }
[ordered]@{status='MATCH';commit=$head;checkout=$repo;evidence=$root;source_tree=$manifest.frozen_profile_tree_sha256;zip_sha256=$hash;regressions=94;package_cases=33;gui='NOT_VERIFIED'} | ConvertTo-Json
