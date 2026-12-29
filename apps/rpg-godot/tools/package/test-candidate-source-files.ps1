$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "candidate-source-files.ps1")

$fixtureName = "g08-candidate-source-files-" + [guid]::NewGuid().ToString("N")
$fixtureRoot = Join-Path $env:TEMP $fixtureName
$passed = 0
$failed = 0
try {
	$paths = @(
		$fixtureRoot,
		(Join-Path $fixtureRoot "assets"),
		(Join-Path $fixtureRoot "assets\runtime\test"),
		(Join-Path $fixtureRoot "internal_art\eu01"),
		(Join-Path $fixtureRoot ".godot"),
		(Join-Path $fixtureRoot ".git"),
		(Join-Path $fixtureRoot ".import")
	)
	New-Item -ItemType Directory -Force -Path $paths | Out-Null
	@("project") | Set-Content -LiteralPath (Join-Path $fixtureRoot "project.godot") -Encoding utf8NoBOM
	@("scene") | Set-Content -LiteralPath (Join-Path $fixtureRoot "scene.tscn") -Encoding utf8NoBOM
	@("image") | Set-Content -LiteralPath (Join-Path $fixtureRoot "assets\hero.png") -Encoding utf8NoBOM
	@("private") | Set-Content -LiteralPath (Join-Path $fixtureRoot "internal_art\eu01\ink.png") -Encoding utf8NoBOM
	@("sidecar") | Set-Content -LiteralPath (Join-Path $fixtureRoot "assets\hero.png.import") -Encoding utf8NoBOM
	$managedPng = Join-Path $fixtureRoot 'assets/runtime/test/managed.png'
	$managedImport = "$managedPng.import"
	[IO.File]::WriteAllBytes($managedPng, [Convert]::FromHexString('89504E470D0A1A0A'))
	'owned import settings' | Set-Content -LiteralPath $managedImport -Encoding utf8NoBOM
	@("cache") | Set-Content -LiteralPath (Join-Path $fixtureRoot ".godot\cache.bin") -Encoding utf8NoBOM
	@("git") | Set-Content -LiteralPath (Join-Path $fixtureRoot ".git\config") -Encoding utf8NoBOM
	@("generated") | Set-Content -LiteralPath (Join-Path $fixtureRoot ".import\generated.bin") -Encoding utf8NoBOM

	$actual = @(Get-CandidateSourceFiles -ProjectPath $fixtureRoot | ForEach-Object {
		$_.FullName.Substring($fixtureRoot.Length + 1).Replace('/', '\')
	} | Sort-Object)
	$expected = @("assets\hero.png", "assets\runtime\test\managed.png", "assets\runtime\test\managed.png.import", "project.godot", "scene.tscn") | Sort-Object
	if (@(Compare-Object -ReferenceObject $expected -DifferenceObject $actual).Count -eq 0) {
		$passed++
	} else {
		$failed++
		Write-Output "CANDIDATE_SOURCE_CASE_FAILED expected='$($expected -join ',')' actual='$($actual -join ',')'"
	}
	$copyRoot = Join-Path $fixtureRoot '.godot/copy'
	New-Item -ItemType Directory -Path (Join-Path $copyRoot 'assets/runtime/test') -Force | Out-Null
	Copy-CandidateRuntimeImportSettings $fixtureRoot $copyRoot
	$copy = Join-Path $copyRoot 'assets/runtime/test/managed.png.import'
	if ((Get-FileHash -LiteralPath $copy).Hash -ne (Get-FileHash -LiteralPath $managedImport).Hash) { throw 'Managed import settings changed during copy' }
	$passed++
	[IO.File]::Move($managedImport, "$managedImport.saved")
	$missingRejected = $false
	try { Copy-CandidateRuntimeImportSettings $fixtureRoot $copyRoot } catch {
		if ($_.Exception.Message -notlike 'Missing runtime import settings:*') { throw }
		$missingRejected = $true
	}
	if (-not $missingRejected) { throw 'Missing managed import settings were accepted' }
	$passed++
	[IO.File]::Move("$managedImport.saved", $managedImport)
	'version https://git-lfs.github.com/spec/v1' | Set-Content -LiteralPath $managedPng -Encoding utf8NoBOM
	$pointerRejected = $false
	try { Copy-CandidateRuntimeImportSettings $fixtureRoot $copyRoot } catch {
		if ($_.Exception.Message -notlike 'Runtime texture must be hydrated*') { throw }
		$pointerRejected = $true
	}
	if (-not $pointerRejected) { throw 'LFS pointer reached managed texture import' }
	$passed++
} finally {
	$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
	$resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
	if ($resolvedFixture.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase) -and (Split-Path -Leaf $resolvedFixture) -match '^g08-candidate-source-files-[0-9a-f]{32}$') {
		Remove-Item -LiteralPath $resolvedFixture -Recurse -Force -ErrorAction SilentlyContinue
	}
}

Write-Output "CANDIDATE_SOURCE_RESULT passed=$passed failed=$failed"
if ($failed -gt 0) { exit 1 }
