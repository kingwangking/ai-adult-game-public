<#
.SYNOPSIS
Builds one traceable GV-001 technical-placeholder Windows Debug candidate.

.DESCRIPTION
Requires Windows, PowerShell 7, the Godot 4.7.2 console build and matching Windows Debug export
templates, ffmpeg, ffprobe, the three hash-pinned opening trial PNGs, and the exact eight-file
legacy validation art profile. The current verified route uses the Standard (non-Mono) Godot
4.7.2 build. It freezes the project first, assembles validation-only legacy stage sidecars into
that frozen copy, generates and byte-stability-checks the media fixture, then runs retained and
opening suites, the normal Save writer/fresh-process reader, the existing package builder, and
package regressions from the extracted archive. The output path must not already exist. Any
missing prerequisite, timeout, parser error, nonzero process exit, or absent result marker fails
the run and prevents later stages. Its automation result never asserts GUI, audiovisual quality,
Owner acceptance, or final PROGRAM_READY status. See README.md for portable invocation details.

.PARAMETER GodotExe
Godot 4.7.2 Windows console executable. Defaults to GODOT_EXE, then the current workstation's
Standard Godot installation. Pass this explicitly or set GODOT_EXE on another machine.

.PARAMETER OutputRoot
New evidence directory. Existing directories are never overwritten.

.PARAMETER ContentProfile
The only profile implemented here is technical-placeholder; it is not approved content.

.PARAMETER SelfTest
Runs bounded harness contract checks without starting Godot or packaging a game.

.EXAMPLE
pwsh -NoProfile -File tools/test/run-program-ready.ps1 -GodotExe D:/tools/Godot_v4.7.2-stable_win64_console.exe -ExportTemplatesRoot D:/tools/Godot/export_templates -OpeningArtRoot D:/inputs/opening-art -LegacyArtRoot D:/inputs/internal_art -OutputRoot D:/verification/gv001-run-001 -ContentProfile technical-placeholder

.EXAMPLE
pwsh -NoProfile -File tools/test/run-program-ready.ps1 -SelfTest

.PARAMETER ProjectPath
Godot project to freeze and verify. Defaults to this script's containing apps/rpg-godot project.

.PARAMETER OpeningArtRoot
The exact three provisional PNG inputs used by the opening technical trial. They are copied and
hash-verified in `frozen-runtime-art` before suites run. May be set by GV001_OPENING_ART_ROOT.

.PARAMETER LegacyArtRoot
Source directory containing the `internal_art` whitelist members. Only the eight exact files
listed in the validation manifest are copied into the frozen test profile. May be set by
GV001_LEGACY_ART_ROOT.

.PARAMETER LegacyArtManifest
Versioned path/size/SHA whitelist and provenance for the validation-only legacy stage fixtures.
May be set by GV001_LEGACY_ART_MANIFEST.

.PARAMETER ExportTemplatesRoot
Godot export template installation root containing matching 4.7.2.stable Windows Debug
templates. May be set by GODOT_EXPORT_TEMPLATES_ROOT.

.PARAMETER TimeoutSeconds
Per-process timeout in seconds. Defaults to 600.

.LINK
README.md
#>
[CmdletBinding()]
param(
	[string]$GodotExe = $env:GODOT_EXE,
	[string]$OutputRoot,
	[ValidateSet("technical-placeholder")][string]$ContentProfile = "technical-placeholder",
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path,
	[string]$OpeningArtRoot = $(if ([string]::IsNullOrWhiteSpace($env:GV001_OPENING_ART_ROOT)) { "D:/Dev/Repos/_verification/pr144-program-review-20261102/art-fixture" } else { $env:GV001_OPENING_ART_ROOT }),
	[string]$LegacyArtRoot = $(if ([string]::IsNullOrWhiteSpace($env:GV001_LEGACY_ART_ROOT)) { "D:/Dev/Repos/_verification/b01-3b560620-windows-20261028/extracted/internal_art" } else { $env:GV001_LEGACY_ART_ROOT }),
	[string]$LegacyArtManifest = $(if ([string]::IsNullOrWhiteSpace($env:GV001_LEGACY_ART_MANIFEST)) { Join-Path $PSScriptRoot "legacy-art-validation-profile.json" } else { $env:GV001_LEGACY_ART_MANIFEST }),
	[string]$ExportTemplatesRoot = $(if ([string]::IsNullOrWhiteSpace($env:GODOT_EXPORT_TEMPLATES_ROOT)) { "D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardProfile/Roaming/Godot/export_templates" } else { $env:GODOT_EXPORT_TEMPLATES_ROOT }),
	[int]$TimeoutSeconds = 600,
	[switch]$SelfTest
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "../r2r/process-capture.ps1")
. (Join-Path $PSScriptRoot "../content/content-process-evidence.ps1")
. (Join-Path $PSScriptRoot "../package/candidate-source-files.ps1")
. (Join-Path $PSScriptRoot "../package/opening-art-runtime-profile.ps1")
. (Join-Path $PSScriptRoot "legacy-art-validation-profile.ps1")

$script:ParserErrorPattern = '(?im)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)'
$script:StageNames = @("preflight", "frozen-source", "regression-suites", "normal-save-process", "windows-debug-package", "extracted-package-regressions")

function Get-SourceManifest([string]$Path, [switch]$ExcludeGeneratedMediaProfile) {
	$files = @(Get-CandidateSourceFiles -ProjectPath $Path)
	if ($ExcludeGeneratedMediaProfile) {
		$generatedProfilePaths = @("tests/fixtures/gv001/program-test.ogv", "tests/fixtures/gv001/program-test.ogv.uid", "tests/fixtures/gv001/program-test.fixture.json")
		$files = @($files | Where-Object {
			$relative = $_.FullName.Substring($Path.TrimEnd('\').Length + 1).Replace('\', '/')
			$relative -notin $generatedProfilePaths
		})
	}
	$entries = @($files | ForEach-Object {
		$relativePath = $_.FullName.Substring($Path.TrimEnd('\').Length + 1).Replace('\', '/')
		"$relativePath`t$((Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant())"
	} | Sort-Object)
	$bytes = [Text.Encoding]::UTF8.GetBytes(($entries -join "`n"))
	$hasher = [Security.Cryptography.SHA256]::Create()
	try { $treeHash = [BitConverter]::ToString($hasher.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant() } finally { $hasher.Dispose() }
	return [ordered]@{ TreeSha256=$treeHash; FileCount=$files.Count; Entries=$entries }
}

function Test-ProcessEvidence($ProcessResult, [string]$Transcript, [string]$MarkerPattern) {
	$parserError = [regex]::IsMatch($Transcript, $script:ParserErrorPattern)
	$markerSeen = [string]::IsNullOrWhiteSpace($MarkerPattern) -or [regex]::IsMatch($Transcript, $MarkerPattern)
	$passed = $ProcessResult.Finished -and $ProcessResult.ExitCodeCaptured `
		-and -not $ProcessResult.TimedOut -and $ProcessResult.ExitCode -is [int] `
		-and $ProcessResult.ExitCode -eq 0 -and -not $parserError -and $markerSeen
	return [ordered]@{
		Passed=$passed
		Finished=[bool]$ProcessResult.Finished
		TimedOut=[bool]$ProcessResult.TimedOut
		ExitCode=$ProcessResult.ExitCode
		ExitCodeCaptured=[bool]$ProcessResult.ExitCodeCaptured
		ParserError=$parserError
		MarkerSeen=$markerSeen
	}
}

function Invoke-CheckedProcess {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)][string]$Name,
		[Parameter(Mandatory=$true)][string]$FilePath,
		[Parameter(Mandatory=$true)][AllowEmptyCollection()][string[]]$Arguments,
		[Parameter(Mandatory=$true)][string]$LogDirectory,
		[Parameter(Mandatory=$true)][int]$Timeout,
		[string]$MarkerPattern,
		[hashtable]$Environment = @{},
		[string]$WorkingDirectory
	)
	$stdoutPath = Join-Path $LogDirectory ($Name + ".stdout.log")
	$stderrPath = Join-Path $LogDirectory ($Name + ".stderr.log")
	$environmentBefore = @{}
	$timer = [System.Diagnostics.Stopwatch]::StartNew()
	try {
		foreach ($key in $Environment.Keys) {
			$environmentBefore[$key] = [Environment]::GetEnvironmentVariable([string]$key, "Process")
			$value = $Environment[$key]
			[Environment]::SetEnvironmentVariable([string]$key, $(if ($null -eq $value) { $null } else { [string]$value }), "Process")
		}
		$process = Invoke-R2RLoggedProcess -FilePath $FilePath -Arguments $Arguments -StdoutPath $stdoutPath -StderrPath $stderrPath -TimeoutSeconds $Timeout -WorkingDirectory $WorkingDirectory
	} finally {
		$timer.Stop()
		foreach ($key in $environmentBefore.Keys) { [Environment]::SetEnvironmentVariable([string]$key, $environmentBefore[$key], "Process") }
	}
	$transcript = [string]$process.Stdout + "`n" + [string]$process.Stderr
	$evidence = Test-ProcessEvidence $process $transcript $MarkerPattern
	$result = [ordered]@{
		name=$Name
		passed=($evidence.Passed -and (Test-TypeProductionRuntimeEvidence $Name $transcript))
		runtime_diagnostics_passed=(Test-TypeProductionRuntimeEvidence $Name $transcript)
		arguments=$Arguments
		duration_ms=$timer.ElapsedMilliseconds
		finished=$evidence.Finished
		timed_out=$evidence.TimedOut
		exit_code=$evidence.ExitCode
		exit_code_captured=$evidence.ExitCodeCaptured
		parser_error=$evidence.ParserError
		marker_pattern=$MarkerPattern
		marker_seen=$evidence.MarkerSeen
		stdout=$stdoutPath
		stderr=$stderrPath
	}
	return $result
}

function Assert-RequiredFiles([string[]]$Paths, [string]$Label) {
	$missing = @($Paths | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Leaf) })
	if ($missing.Count -gt 0) {
		throw "$Label missing required input(s): $($missing -join ', '). Required stage is stopped; no fallback or later stage will run."
	}
}

function Assert-MediaFixtureMatchesManifest([string]$FixturePath, [string]$ManifestPath) {
	Assert-RequiredFiles @($FixturePath, $ManifestPath) "Generated media fixture and provenance"
	$record = Get-Content -Raw -LiteralPath $ManifestPath | ConvertFrom-Json
	$actualSha = (Get-FileHash -LiteralPath $FixturePath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($record.fixture -ne "res://tests/fixtures/gv001/program-test.ogv" -or [string]$record.sha256 -ne $actualSha) {
		throw "Generated media fixture manifest is corrupt or stale: $ManifestPath expected=$($record.sha256) actual=$actualSha"
	}
	return [ordered]@{ Record=$record; Sha256=$actualSha }
}

function Assert-InputHashesStable([object[]]$Expected) {
	foreach ($entry in $Expected) {
		if (-not (Test-Path -LiteralPath $entry.path -PathType Leaf)) { throw "Frozen input disappeared during the pipeline: $($entry.path)" }
		$actual = (Get-FileHash -LiteralPath $entry.path -Algorithm SHA256).Hash.ToLowerInvariant()
		if ($actual -ne $entry.sha256) { throw "Frozen input changed during the pipeline: $($entry.path) expected=$($entry.sha256) actual=$actual" }
	}
}

function Invoke-HarnessSelfTest {
	Assert-TypeProductionRuntimeEvidenceContract
	$cases = @(
		@{ Name="clean-marker-and-zero"; Input=[pscustomobject]@{ Finished=$true; TimedOut=$false; ExitCode=0; ExitCodeCaptured=$true }; Transcript="READY_OK"; Pattern="READY_OK"; Expected=$true },
		@{ Name="nonzero-even-with-marker"; Input=[pscustomobject]@{ Finished=$true; TimedOut=$false; ExitCode=7; ExitCodeCaptured=$true }; Transcript="READY_OK"; Pattern="READY_OK"; Expected=$false },
		@{ Name="missing-marker"; Input=[pscustomobject]@{ Finished=$true; TimedOut=$false; ExitCode=0; ExitCodeCaptured=$true }; Transcript="other output"; Pattern="READY_OK"; Expected=$false },
		@{ Name="parser-error"; Input=[pscustomobject]@{ Finished=$true; TimedOut=$false; ExitCode=0; ExitCodeCaptured=$true }; Transcript="READY_OK`nSCRIPT ERROR: fixture"; Pattern="READY_OK"; Expected=$false },
		@{ Name="timeout"; Input=[pscustomobject]@{ Finished=$false; TimedOut=$true; ExitCode=$null; ExitCodeCaptured=$false }; Transcript="READY_OK"; Pattern="READY_OK"; Expected=$false },
		@{ Name="missing-exit"; Input=[pscustomobject]@{ Finished=$true; TimedOut=$false; ExitCode=$null; ExitCodeCaptured=$false }; Transcript="READY_OK"; Pattern="READY_OK"; Expected=$false }
	)
	$failed = [System.Collections.Generic.List[string]]::new()
	foreach ($case in $cases) {
		$actual = (Test-ProcessEvidence $case.Input $case.Transcript $case.Pattern).Passed
		if ($actual -ne $case.Expected) { $failed.Add($case.Name) }
	}

	$systemRoot = [Environment]::GetEnvironmentVariable("SystemRoot", "Process")
	$cmd = if (-not [string]::IsNullOrWhiteSpace($env:ComSpec) -and (Test-Path -LiteralPath $env:ComSpec -PathType Leaf)) { $env:ComSpec } else { Join-Path $systemRoot "System32/cmd.exe" }
	if (-not (Test-Path -LiteralPath $cmd -PathType Leaf)) { throw "Harness self-test requires cmd.exe to prove actual process exit capture." }
	$selfRoot = Join-Path ([IO.Path]::GetTempPath()) ("gv001-program-ready-selftest-" + [guid]::NewGuid().ToString("N"))
	$logs = Join-Path $selfRoot "logs"
	New-Item -ItemType Directory -Path $logs -Force | Out-Null
	try {
		$actualExitProbe = Invoke-CheckedProcess -Name "real-nonzero-probe" -FilePath $cmd `
			-Arguments @("/d", "/c", "echo GV001_HARNESS_EXIT_7 & exit /b 7") `
			-LogDirectory $logs -Timeout 15 -MarkerPattern "GV001_HARNESS_EXIT_7"
		if ($actualExitProbe.passed -or $actualExitProbe.exit_code -ne 7 -or -not $actualExitProbe.marker_seen) {
			$failed.Add("real-exit-7-is-rejected")
		}
		$previousRoute = [Environment]::GetEnvironmentVariable("GV001_OPENING_FLOW", "Process")
		[Environment]::SetEnvironmentVariable("GV001_OPENING_FLOW", "before-route-probe", "Process")
		try {
			$routeProbe = Invoke-CheckedProcess -Name "route-scope-probe" -FilePath $cmd `
				-Arguments @("/d", "/c", "echo GV001_OPENING_FLOW=%GV001_OPENING_FLOW%") `
				-LogDirectory $logs -Timeout 15 -MarkerPattern "GV001_OPENING_FLOW=opening" `
				-Environment @{ GV001_OPENING_FLOW="opening" }
			if (-not $routeProbe.passed -or [Environment]::GetEnvironmentVariable("GV001_OPENING_FLOW", "Process") -ne "before-route-probe") {
				$failed.Add("route-environment-is-child-scoped-and-restored")
			}
		} finally {
			[Environment]::SetEnvironmentVariable("GV001_OPENING_FLOW", $previousRoute, "Process")
		}
		$missingFixtureDetected = $false
		try { Assert-RequiredFiles @((Join-Path $selfRoot "definitely-missing.ogv")) "negative fixture test" } catch { $missingFixtureDetected = $_.Exception.Message.Contains("missing required input") }
		if (-not $missingFixtureDetected) { $failed.Add("missing-fixture-preflight") }
		$missingGeneratorDetected = $false
		try { Assert-RequiredFiles @((Join-Path $selfRoot "create-program-media-fixture.ps1")) "Project/tool preflight" } catch { $missingGeneratorDetected = $_.Exception.Message.Contains("Project/tool preflight missing required input") }
		if (-not $missingGeneratorDetected) { $failed.Add("missing-media-generator-preflight") }
		$missingLegacyArtDetected = $false
		try {
			Read-LegacyArtValidationProfile -LegacyArtRoot (Join-Path $selfRoot "missing-legacy-art") `
				-LegacyArtManifest (Join-Path $PSScriptRoot "legacy-art-validation-profile.json")
		} catch { $missingLegacyArtDetected = $_.Exception.Message.Contains("source root is missing") }
		if (-not $missingLegacyArtDetected) { $failed.Add("missing-legacy-art-profile-input-rejected") }
		$legacyArtContract = Test-LegacyArtValidationProfileContract `
			-LegacyArtManifest (Join-Path $PSScriptRoot "legacy-art-validation-profile.json") -TemporaryRoot $selfRoot
		if (-not $legacyArtContract.Passed -or $legacyArtContract.FilesInstalled -ne 8 `
			-or -not $legacyArtContract.HashMismatchRejected -or -not $legacyArtContract.MissingArchiveAllowed `
			-or -not $legacyArtContract.OverrideManifestFrozenAndConsumed) {
			$failed.Add("legacy-art-whitelist-copy-and-hash-gate")
		}
		$missingOpeningArtDetected = $false
		try {
			Read-OpeningArtRuntimeProfile -OpeningArtRoot (Join-Path $selfRoot "missing-opening-art") `
				-OpeningArtManifest (Join-Path $PSScriptRoot "../package/opening-art-runtime-profile.json")
		} catch { $missingOpeningArtDetected = $_.Exception.Message.Contains("input root is missing") }
		if (-not $missingOpeningArtDetected) { $failed.Add("missing-opening-runtime-art-rejected") }
		$openingArtContract = Test-OpeningArtRuntimeProfileContract `
			-OpeningArtManifest (Join-Path $PSScriptRoot "../package/opening-art-runtime-profile.json") -TemporaryRoot $selfRoot
		if (-not $openingArtContract.Passed -or $openingArtContract.FilesCopied -ne 3 `
			-or $openingArtContract.PackageFilesCopied -ne 3 -or -not $openingArtContract.HashMismatchRejected) {
			$failed.Add("opening-runtime-art-profile-copy-and-hash-gate")
		}
		$fakeFixture = Join-Path $selfRoot "corrupt.ogv"
		$fakeManifest = Join-Path $selfRoot "corrupt.fixture.json"
		[IO.File]::WriteAllBytes($fakeFixture, [byte[]](1, 2, 3, 4))
		[ordered]@{ fixture="res://tests/fixtures/gv001/program-test.ogv"; sha256=("0" * 64) } | ConvertTo-Json | Set-Content -LiteralPath $fakeManifest -Encoding UTF8
		$corruptFixtureRejected = $false
		try { Assert-MediaFixtureMatchesManifest $fakeFixture $fakeManifest } catch { $corruptFixtureRejected = $_.Exception.Message.Contains("corrupt or stale") }
		if (-not $corruptFixtureRejected) { $failed.Add("corrupt-generated-fixture-rejected") }
	} finally {
		Remove-Item -LiteralPath $selfRoot -Recurse -Force
	}
	if ($failed.Count -gt 0) { throw "Harness self-test failed: $($failed -join ', ')" }
	Write-Output "PROGRAM_READY_HARNESS_SELFTEST_RESULT status=PASS process_exit=7_rejected missing_marker_rejected parser_error_rejected timeout_rejected missing_exit_rejected route_environment_scoped missing_fixture_rejected missing_generator_preflight_rejected missing_legacy_art_profile_input_rejected legacy_art_8file_copy_hash_mismatch_rejected legacy_art_override_manifest_frozen_and_consumed missing_opening_runtime_art_rejected opening_runtime_art_3file_package_copy_hash_mismatch_rejected optional_archive_source corrupt_generated_fixture_rejected"
}

if ($SelfTest) {
	Invoke-HarnessSelfTest
	exit 0
}

if ([string]::IsNullOrWhiteSpace($OutputRoot)) { throw "-OutputRoot is required for a program-readiness run." }

$runRoot = [IO.Path]::GetFullPath($OutputRoot)
$pipelineStages = [System.Collections.Generic.List[object]]::new()
foreach ($stageName in $script:StageNames) { $pipelineStages.Add([ordered]@{ name=$stageName; status="NOT_RUN"; started_utc=$null; duration_ms=$null; details=$null }) }
$currentStage = "preflight"
$previousEnvironment = @{}
$runManifest = $null
$legacyArtValidationProfile = $null
$legacyArtInstallReceipts = @()
	$legacyArtManifestFreezeReceipt = $null
$openingArtRuntimeProfile = $null
$openingArtFreezeReceipts = @()
$programResultPath = Join-Path $runRoot "program-ready-result.json"
$failureMessage = $null
$outputRootCreated = $false
$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")

try {
	if (Test-Path -LiteralPath $runRoot) { throw "OutputRoot already exists; refusing to overwrite: $runRoot" }
	New-Item -ItemType Directory -Path $runRoot | Out-Null
	$outputRootCreated = $true
	$logsRoot = Join-Path $runRoot "logs"
	New-Item -ItemType Directory -Path $logsRoot | Out-Null
	$ExportTemplatesRoot = (Resolve-Path -LiteralPath $ExportTemplatesRoot).Path
	$isolatedRuntimeRoot = Join-Path $runRoot "runtime-profile"
	foreach ($relative in @("appdata", "localappdata", "temp")) { New-Item -ItemType Directory -Path (Join-Path $isolatedRuntimeRoot $relative) -Force | Out-Null }
	$templateLinkParent = Join-Path $isolatedRuntimeRoot "appdata/Godot"
	New-Item -ItemType Directory -Path $templateLinkParent -Force | Out-Null
	$templateLink = Join-Path $templateLinkParent "export_templates"
	New-Item -ItemType Junction -Path $templateLink -Target $ExportTemplatesRoot | Out-Null
	foreach ($name in @("APPDATA", "LOCALAPPDATA", "TEMP", "TMP")) {
		$previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
	}
	[Environment]::SetEnvironmentVariable("APPDATA", (Join-Path $isolatedRuntimeRoot "appdata"), "Process")
	[Environment]::SetEnvironmentVariable("LOCALAPPDATA", (Join-Path $isolatedRuntimeRoot "localappdata"), "Process")
	[Environment]::SetEnvironmentVariable("TEMP", (Join-Path $isolatedRuntimeRoot "temp"), "Process")
	[Environment]::SetEnvironmentVariable("TMP", (Join-Path $isolatedRuntimeRoot "temp"), "Process")
	$markStage = {
		param([string]$Name, [string]$Status, $Details, [long]$DurationMs = 0)
		$index = [Array]::IndexOf($script:StageNames, $Name)
		$item = $pipelineStages[$index]
		$item.status = $Status
		$item.started_utc = $script:CurrentStageStartedUtc
		$item.duration_ms = $DurationMs
		$item.details = $Details
	}

	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$projectRoot = (Resolve-Path -LiteralPath $ProjectPath).Path
	Assert-RequiredFiles @((Join-Path $projectRoot "project.godot"), (Join-Path $projectRoot "export_presets.cfg"), (Join-Path $projectRoot "tools/test/run-regressions.ps1"), (Join-Path $projectRoot "tools/test/run-normal-save-process.ps1"), (Join-Path $projectRoot "tools/test/create-program-media-fixture.ps1"), (Join-Path $projectRoot "tools/test/legacy-art-validation-profile.json"), (Join-Path $projectRoot "tools/package/opening-art-runtime-profile.json")) "Project/tool preflight"
	if ([string]::IsNullOrWhiteSpace($GodotExe)) {
		$godotCommand = Get-Command "Godot_v4.7.2-stable_win64_console.exe" -ErrorAction SilentlyContinue
		if ($godotCommand) { $GodotExe = $godotCommand.Source }
	}
	if ([string]::IsNullOrWhiteSpace($GodotExe)) {
		$knownGodot = "D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardGodot/Godot_v4.7.2-stable_win64_console.exe"
		if (Test-Path -LiteralPath $knownGodot -PathType Leaf) { $GodotExe = $knownGodot }
	}
	Assert-RequiredFiles @($GodotExe) "Godot runtime preflight"
	$GodotExe = (Resolve-Path -LiteralPath $GodotExe).Path
	$legacyArtValidationProfile = Read-LegacyArtValidationProfile -LegacyArtRoot $LegacyArtRoot -LegacyArtManifest $LegacyArtManifest
	$openingArtRuntimeProfile = Read-OpeningArtRuntimeProfile -OpeningArtRoot $OpeningArtRoot `
		-OpeningArtManifest (Join-Path $projectRoot "tools/package/opening-art-runtime-profile.json")
	$ffprobeCommand = Get-Command "ffprobe" -ErrorAction SilentlyContinue
	if (-not $ffprobeCommand) { throw "ffprobe is not installed or not on PATH; refusing to skip media validation." }
	$ffmpegCommand = Get-Command "ffmpeg" -ErrorAction SilentlyContinue
	if (-not $ffmpegCommand) { throw "ffmpeg is not installed or not on PATH; the declared reproducible media-fixture recipe cannot be verified." }
	$pwshCommand = Get-Command "pwsh" -ErrorAction SilentlyContinue
	if (-not $pwshCommand) { throw "PowerShell 7 (pwsh) is required to run the existing regression, media-fixture, and package scripts." }
	$godotVersionResult = Invoke-CheckedProcess -Name "godot-version" -FilePath $GodotExe -Arguments @("--version") -LogDirectory $logsRoot -Timeout 30 -MarkerPattern '^4\.7\.2'
	if (-not $godotVersionResult.passed) { throw "Pinned Godot version probe failed; expected 4.7.2. See $($godotVersionResult.stdout) and $($godotVersionResult.stderr)" }
	$godotVersionText = (Get-Content -Raw -LiteralPath $godotVersionResult.stdout).Trim()
	if ($godotVersionText -notmatch '^4\.7\.2(?:[.-])') { throw "Pinned Godot runtime mismatch: '$godotVersionText'" }
	$usesMonoBuild = $godotVersionText -match '\.mono(?:\.|$)'
	$expectedTemplateVersion = if ($usesMonoBuild) { "4.7.2.stable.mono" } else { "4.7.2.stable" }
	$exportTemplate = Join-Path $ExportTemplatesRoot $expectedTemplateVersion
	Assert-RequiredFiles @((Join-Path $exportTemplate "version.txt"), (Join-Path $exportTemplate "windows_debug_x86_64.exe"), (Join-Path $exportTemplate "windows_debug_x86_64_console.exe")) "Godot Windows Debug export templates for $godotVersionText"
	if ((Get-Content -Raw -LiteralPath (Join-Path $exportTemplate "version.txt")).Trim() -ne $expectedTemplateVersion) { throw "Export template version.txt does not match ${godotVersionText}: $exportTemplate" }
	$repoRoot = (Resolve-Path -LiteralPath (Join-Path $projectRoot "../..")).Path
	$sourceCommit = (& git -C $repoRoot rev-parse HEAD).Trim()
	if ($LASTEXITCODE -ne 0 -or $sourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw "Unable to freeze full source commit from $repoRoot" }
	$sourceBranch = (& git -C $repoRoot branch --show-current).Trim()
	$gitStatus = @(& git -C $repoRoot status --porcelain=v1 --untracked-files=all -- apps/rpg-godot)
	if ($LASTEXITCODE -ne 0) { throw "Unable to snapshot the source working-tree status." }
	$sourceTreeDirty = $gitStatus.Count -gt 0
	$sourceManifest = Get-SourceManifest $projectRoot -ExcludeGeneratedMediaProfile
	$preflight = [ordered]@{
		godot_executable=$GodotExe; godot_version=$godotVersionText
		ffmpeg=$ffmpegCommand.Source; ffprobe=$ffprobeCommand.Source
		ffmpeg_version=((& $ffmpegCommand.Source -version | Select-Object -First 1) -join " ")
		ffprobe_version=((& $ffprobeCommand.Source -version | Select-Object -First 1) -join " ")
		pwsh=$pwshCommand.Source; export_template=$exportTemplate
		media_fixture_generation="DEFERRED_TO_FROZEN_PROJECT"
		opening_art_runtime_profile=[ordered]@{
			profile_id=$openingArtRuntimeProfile.Profile.profile_id
			profile_class=$openingArtRuntimeProfile.Profile.profile_class
			manifest_sha256=$openingArtRuntimeProfile.ManifestSha256
			source_root=$openingArtRuntimeProfile.SourceRoot
			files=@($openingArtRuntimeProfile.Files | ForEach-Object { [ordered]@{ name=$_.FileName; role=$_.Role; bytes=$_.Bytes; sha256=$_.Sha256; width=$_.Width; height=$_.Height } })
		}
		legacy_art_validation=[ordered]@{
			profile_id=$legacyArtValidationProfile.Profile.profile_id
			profile_class=$legacyArtValidationProfile.Profile.profile_class
			manifest_sha256=$legacyArtValidationProfile.ManifestSha256
			source_root=$legacyArtValidationProfile.SourceRoot
			source_commit=$legacyArtValidationProfile.SourceCommit
			source_archive_path=$legacyArtValidationProfile.SourceArchivePath
			source_archive_sha256=$legacyArtValidationProfile.SourceArchiveSha256
			source_archive_exists=$legacyArtValidationProfile.SourceArchiveExists
			source_archive_verified=$legacyArtValidationProfile.SourceArchiveVerified
			files=@($legacyArtValidationProfile.Files | ForEach-Object { [ordered]@{ project_relative_path=$_.ProjectRelativePath; bytes=$_.Bytes; sha256=$_.Sha256 } })
		}
		content_profile=$ContentProfile; checkout_source_tree_sha256=$sourceManifest.TreeSha256; checkout_source_file_count=$sourceManifest.FileCount
	}
	$stageStarted.Stop()
	& $markStage "preflight" "PASS" $preflight $stageStarted.ElapsedMilliseconds

	$currentStage = "frozen-source"
	$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")
	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$frozenRoot = Join-Path $runRoot "frozen-source"
	$frozenProject = Join-Path $frozenRoot "apps/rpg-godot"
	New-Item -ItemType Directory -Path $frozenProject -Force | Out-Null
	$copyLog = Join-Path $logsRoot "frozen-source-copy.log"
	& robocopy $projectRoot $frozenProject /E /XD ".godot" ".git" ".import" "internal_art" /XF "*.import" "program-test.ogv" "program-test.ogv.uid" "program-test.fixture.json" /R:1 /W:1 /NFL /NDL /NJH /NJS /NP *> $copyLog
	$copyExit = $LASTEXITCODE
	if ($copyExit -ge 8) { throw "Frozen source copy failed with robocopy exit $copyExit. See $copyLog" }
	Copy-CandidateRuntimeImportSettings $projectRoot $frozenProject
	$frozenManifest = Get-SourceManifest $frozenProject
	if ($frozenManifest.TreeSha256 -ne $sourceManifest.TreeSha256) { throw "Frozen source SHA mismatch: original=$($sourceManifest.TreeSha256) frozen=$($frozenManifest.TreeSha256). See $copyLog" }
	$legacyArtInstallReceipts = @(Install-LegacyArtValidationProfile -ValidationProfile $legacyArtValidationProfile -ProjectPath $frozenProject)
	$validationInputsRoot = Join-Path $runRoot "validation-inputs"
	$frozenLegacyArtManifest = Join-Path $validationInputsRoot "legacy-art-validation-profile.json"
	$legacyArtManifestFreezeReceipt = Copy-LegacyArtValidationManifest `
		-ValidationProfile $legacyArtValidationProfile -DestinationPath $frozenLegacyArtManifest
	$frozenLegacyArtValidationProfile = Read-LegacyArtValidationProfile `
		-LegacyArtRoot (Join-Path $frozenProject "internal_art") -LegacyArtManifest $frozenLegacyArtManifest
	if ($frozenLegacyArtValidationProfile.ManifestSha256 -ne $legacyArtValidationProfile.ManifestSha256 `
		-or $frozenLegacyArtValidationProfile.SourceCommit -ne $legacyArtValidationProfile.SourceCommit `
		-or $frozenLegacyArtValidationProfile.Files.Count -ne 8) {
		throw "Frozen legacy validation manifest was not consumed as the exact selected eight-file profile."
	}
	$frozenRuntimeArtRoot = Join-Path $runRoot "frozen-runtime-art"
	$openingArtFreezeReceipts = @(Copy-OpeningArtRuntimeProfile -RuntimeProfile $openingArtRuntimeProfile -DestinationRoot $frozenRuntimeArtRoot)
	$mediaGenerator = Join-Path $frozenProject "tools/test/create-program-media-fixture.ps1"
	$mediaFixture = Join-Path $frozenProject "tests/fixtures/gv001/program-test.ogv"
	$mediaFixtureManifest = Join-Path $frozenProject "tests/fixtures/gv001/program-test.fixture.json"
	$generatorArguments = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $mediaGenerator, "-ProjectPath", $frozenProject, "-FfmpegPath", $ffmpegCommand.Source, "-FfprobePath", $ffprobeCommand.Source)
	$mediaGeneration = Invoke-CheckedProcess -Name "media-fixture-generation" -FilePath $pwshCommand.Source `
		-Arguments $generatorArguments -LogDirectory $logsRoot -Timeout 120 -MarkerPattern '"sha256"\s*:\s*"[a-f0-9]{64}"'
	if (-not $mediaGeneration.passed) { throw "Synthetic media fixture generator failed or omitted its output hash marker. See $($mediaGeneration.stdout) and $($mediaGeneration.stderr)" }
	$firstGeneratedFixtureSha = (Get-FileHash -LiteralPath $mediaFixture -Algorithm SHA256).Hash.ToLowerInvariant()
	$mediaGenerationRepeat = Invoke-CheckedProcess -Name "media-fixture-determinism-repeat" -FilePath $pwshCommand.Source `
		-Arguments $generatorArguments -LogDirectory $logsRoot -Timeout 120 -MarkerPattern '"sha256"\s*:\s*"[a-f0-9]{64}"'
	if (-not $mediaGenerationRepeat.passed) { throw "Repeat media fixture generation failed. See $($mediaGenerationRepeat.stdout) and $($mediaGenerationRepeat.stderr)" }
	$mediaReceipt = Assert-MediaFixtureMatchesManifest $mediaFixture $mediaFixtureManifest
	if ($mediaReceipt.Sha256 -ne $firstGeneratedFixtureSha) { throw "Media fixture recipe is not byte-stable across two isolated-source runs: first=$firstGeneratedFixtureSha second=$($mediaReceipt.Sha256)" }
	$ffprobeResult = Invoke-CheckedProcess -Name "media-fixture-probe" -FilePath $ffprobeCommand.Source `
		-Arguments @("-v", "error", "-show_entries", "format=format_name,duration:stream=codec_name,codec_type,sample_rate,channels,width,height,r_frame_rate,avg_frame_rate", "-of", "json", $mediaFixture) `
		-LogDirectory $logsRoot -Timeout 30
	if (-not $ffprobeResult.passed) { throw "Generated media fixture ffprobe failed. See $($ffprobeResult.stdout) and $($ffprobeResult.stderr)" }
	$mediaInfo = Get-Content -Raw -LiteralPath $ffprobeResult.stdout | ConvertFrom-Json
	$videoStream = @($mediaInfo.streams | Where-Object { $_.codec_type -eq "video" }) | Select-Object -First 1
	$audioStream = @($mediaInfo.streams | Where-Object { $_.codec_type -eq "audio" }) | Select-Object -First 1
	$duration = [double]$mediaInfo.format.duration
	if ([string]$mediaInfo.format.format_name -notmatch "ogg" -or [string]$videoStream.codec_name -ne "theora" `
		-or [string]$audioStream.codec_name -ne "vorbis" -or [int]$videoStream.width -ne 320 `
		-or [int]$videoStream.height -ne 180 -or [string]$videoStream.avg_frame_rate -ne "24/1" `
		-or [int]$audioStream.sample_rate -ne 48000 -or [int]$audioStream.channels -lt 1 `
		-or $duration -lt 2.0 -or $duration -gt 10.0 `
		-or [int]$mediaReceipt.Record.ogg_pages -lt 1 -or [int]$mediaReceipt.Record.ogg_logical_streams -ne 2) {
		throw "Generated media fixture does not meet the declared technical profile (Ogg/Theora+Vorbis, 320x180/24 fps, 48 kHz audio, 2–10 s, two canonical Ogg streams). Probe: $($ffprobeResult.stdout)"
	}
	$profileManifest = Get-SourceManifest $frozenProject
	$sourceManifestAfterFreeze = Get-SourceManifest $projectRoot -ExcludeGeneratedMediaProfile
	if ($sourceManifestAfterFreeze.TreeSha256 -ne $sourceManifest.TreeSha256) { throw "The original project source tree changed while creating the frozen profile snapshot." }
	$preflight.media_fixture = [ordered]@{
		path=$mediaFixture; sha256=$mediaReceipt.Sha256; manifest=$mediaFixtureManifest
		generator_sha256=(Get-FileHash -LiteralPath $mediaGenerator -Algorithm SHA256).Hash.ToLowerInvariant()
		format=$mediaInfo.format.format_name; duration_seconds=$duration; width=$videoStream.width; height=$videoStream.height
		frame_rate=$videoStream.avg_frame_rate; video_codec=$videoStream.codec_name; audio_codec=$audioStream.codec_name
		audio_sample_rate=$audioStream.sample_rate; audio_channels=$audioStream.channels
		ogg_pages=$mediaReceipt.Record.ogg_pages; ogg_logical_streams=$mediaReceipt.Record.ogg_logical_streams
		repeat_sha256=$firstGeneratedFixtureSha; determinism="PASS two generated fixture hashes match"
	}
	$frozenOpeningArtManifest = Join-Path $frozenProject "tools/package/opening-art-runtime-profile.json"
	$legacyArtProfileInputs = @(
		[ordered]@{ path=$legacyArtManifestFreezeReceipt.Path; sha256=$legacyArtManifestFreezeReceipt.Sha256; role="frozen selected validation-only legacy art profile provenance" }
	) + @($legacyArtInstallReceipts | ForEach-Object { [ordered]@{ path=$_.destination_path; sha256=$_.sha256; bytes=$_.bytes; role="validation-only legacy art sidecar" } })
	if ($legacyArtValidationProfile.SourceArchiveVerified) {
		$legacyArtProfileInputs += [ordered]@{ path=$legacyArtValidationProfile.SourceArchivePath; sha256=$legacyArtValidationProfile.SourceArchiveSha256; role="optional source archive provenance check" }
	}
	$legacyArtProfileInputs += @($legacyArtValidationProfile.Files | ForEach-Object { [ordered]@{ path=$_.SourcePath; sha256=$_.Sha256; bytes=$_.Bytes; role="validation-only extracted legacy art input" } })
	$openingArtProfileInputs = @(
		[ordered]@{ path=$frozenOpeningArtManifest; sha256=(Get-FileHash -LiteralPath $frozenOpeningArtManifest -Algorithm SHA256).Hash.ToLowerInvariant(); role="technical runtime opening art profile provenance" }
	) + @($openingArtRuntimeProfile.Files | ForEach-Object { [ordered]@{ path=$_.SourcePath; sha256=$_.Sha256; bytes=$_.Bytes; role="opening art source input" } }) `
		+ @($openingArtFreezeReceipts | ForEach-Object { [ordered]@{ path=$_.destination_path; sha256=$_.sha256; bytes=$_.bytes; role="frozen technical runtime opening art input" } })
	$runManifest = [ordered]@{
		schema_version=1; source_commit=$sourceCommit.ToLowerInvariant(); source_branch=$sourceBranch; source_tree_dirty=$sourceTreeDirty
		checkout_source_tree_sha256=$sourceManifest.TreeSha256; checkout_source_file_count=$sourceManifest.FileCount
		frozen_profile_tree_sha256=$profileManifest.TreeSha256; frozen_profile_file_count=$profileManifest.FileCount
		content_profile=$ContentProfile; godot=$godotVersionText
		checkout_source_files=$sourceManifest.Entries; frozen_profile_source_files=$profileManifest.Entries
		profile_inputs=@(
			[ordered]@{ path=$mediaFixture; sha256=$mediaReceipt.Sha256; role="synthetic Ogg/Theora+Vorbis media fixture" },
			[ordered]@{ path=$mediaFixtureManifest; sha256=(Get-FileHash -LiteralPath $mediaFixtureManifest -Algorithm SHA256).Hash.ToLowerInvariant(); role="media recipe and output provenance" }
		) + $legacyArtProfileInputs + $openingArtProfileInputs
		frozen_project=$frozenProject; frozen_base_tree_sha256=$frozenManifest.TreeSha256; frozen_project_file_count=$profileManifest.FileCount
		frozen_runtime_art_root=$frozenRuntimeArtRoot
		art_source_roots=[ordered]@{ opening=$frozenRuntimeArtRoot; walk=$frozenRuntimeArtRoot; project_local='res://local/art_trials (versioned source and verified package sidecars)'; override_policy='explicit bounded child environment, inherited roots restored' }
		opening_art_runtime_profile=[ordered]@{
			profile_id=$openingArtRuntimeProfile.Profile.profile_id
			profile_class=$openingArtRuntimeProfile.Profile.profile_class
			manifest=$frozenOpeningArtManifest
			manifest_sha256=$openingArtRuntimeProfile.ManifestSha256
			source_root=$openingArtRuntimeProfile.SourceRoot
			files=@($openingArtFreezeReceipts)
		}
		legacy_art_validation_profile=[ordered]@{
			profile_id=$legacyArtValidationProfile.Profile.profile_id
			profile_class="validation-only"
			manifest=$frozenLegacyArtManifest
			manifest_source_path=$legacyArtValidationProfile.ManifestPath
			manifest_sha256=$legacyArtManifestFreezeReceipt.Sha256
			source_archive_path=$legacyArtValidationProfile.SourceArchivePath
			source_archive_sha256=$legacyArtValidationProfile.SourceArchiveSha256
			source_archive_verified=$legacyArtValidationProfile.SourceArchiveVerified
			files=@($legacyArtInstallReceipts)
		}
		original_git_status=$gitStatus
	}
	$runManifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $runRoot "program-ready-input-manifest.json") -Encoding UTF8
	$stageStarted.Stop()
	& $markStage "frozen-source" "PASS" ([ordered]@{ source_commit=$sourceCommit; checkout_tree_sha256=$sourceManifest.TreeSha256; profile_tree_sha256=$profileManifest.TreeSha256; media_fixture_sha256=$mediaReceipt.Sha256; media_generation_repeat_sha256=$firstGeneratedFixtureSha; legacy_art_profile_id=$legacyArtValidationProfile.Profile.profile_id; legacy_art_file_count=$legacyArtInstallReceipts.Count; legacy_art_scope="validation-only"; legacy_art_manifest=$legacyArtManifestFreezeReceipt.Path; legacy_art_manifest_sha256=$legacyArtManifestFreezeReceipt.Sha256; opening_art_profile_id=$openingArtRuntimeProfile.Profile.profile_id; opening_art_frozen_count=$openingArtFreezeReceipts.Count; opening_art_scope="technical-placeholder-runtime"; copy_exit=$copyExit; frozen_project=$frozenProject; frozen_runtime_art_root=$frozenRuntimeArtRoot }) $stageStarted.ElapsedMilliseconds

	$currentStage = "regression-suites"
	$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")
	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$regressionRoot = Join-Path $runRoot "regressions"
	$regressionScript = Join-Path $frozenProject "tools/test/run-regressions.ps1"
	$regression = Invoke-CheckedProcess -Name "retained-and-opening-regressions" -FilePath $pwshCommand.Source `
		-Arguments @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $regressionScript, "-GodotExe", $GodotExe, "-TimeoutSeconds", [string]$TimeoutSeconds, "-Suite", "All", "-ProjectPath", $frozenProject, "-SourceCommit", $sourceCommit, "-EvidenceRoot", $regressionRoot, "-OpeningArtRoot", $frozenRuntimeArtRoot, "-LegacyArtRoot", (Join-Path $frozenProject "internal_art"), "-LegacyArtManifest", $legacyArtManifestFreezeReceipt.Path) `
		-LogDirectory $logsRoot -Timeout ($TimeoutSeconds * 70) -MarkerPattern 'REGRESSION_SUITE_RESULT\s+suite=All\s+passed=true\s+cases=\d+\s+failed=0\s+missing_exit_codes=0\s+source=[0-9a-f]{40}'
	if (-not $regression.passed) { throw "Retained+opening regression suite failed (process exit=$($regression.exit_code), marker=$($regression.marker_seen)). See $($regression.stdout) and $($regression.stderr)" }
	# Same CLI as the editor dock; keep the dependency/error reports with this frozen build.
	$batchProject = Join-Path $regressionRoot 'first-import-project'
	$priorBatchArtRoot = [Environment]::GetEnvironmentVariable('OPENING_ART_ROOT', 'Process')
	$priorBatchWalkRoot = [Environment]::GetEnvironmentVariable('OPENING_WALK_ART_ROOT', 'Process')
	try {
	$env:OPENING_ART_ROOT = $frozenRuntimeArtRoot
	$env:OPENING_WALK_ART_ROOT = $frozenRuntimeArtRoot
	foreach ($batchId in @('b1','b2','b3','quality-bindings')) {
		$batchReceipt = Join-Path $runRoot "content-batches/$batchId"
		& (Join-Path $frozenProject 'tools/content/Invoke-ContentAuthor.ps1') -GodotExe $GodotExe -ProjectPath $batchProject -EvidenceRoot $batchReceipt -Arguments @('action=validate-batch',"source=res://content/production/type-engine/$batchId.tres") | Out-Null
		if (!(Test-Path -LiteralPath (Join-Path $batchReceipt 'result.json'))) { throw "Batch receipt missing: $batchId" }
	}
	$play01Receipt = Join-Path $runRoot 'content-batches/play01'
	& (Join-Path $frozenProject 'tools/content/Invoke-ContentAuthor.ps1') -GodotExe $GodotExe -ProjectPath $batchProject -EvidenceRoot $play01Receipt -Arguments @('action=validate-batch','source=res://resources/performances/play01/batch.tres') | Out-Null
	if (!(Test-Path -LiteralPath (Join-Path $play01Receipt 'result.json'))) { throw 'PLAY-01 batch receipt missing.' }
	} finally {
		[Environment]::SetEnvironmentVariable('OPENING_ART_ROOT', $priorBatchArtRoot, 'Process')
		[Environment]::SetEnvironmentVariable('OPENING_WALK_ART_ROOT', $priorBatchWalkRoot, 'Process')
	}
	$productionProfileRoot = Join-Path $runRoot 'production-profile'
	& (Join-Path $frozenProject 'tools/package/test-production-profile.ps1') -GodotExe $GodotExe -ProjectPath $batchProject -EvidenceRoot $productionProfileRoot | Out-Null
	if (!(Test-Path -LiteralPath (Join-Path $productionProfileRoot 'result.json'))) { throw 'Production exclusion receipt missing.' }
	$regressionLegacyArtReceiptPath = Join-Path $regressionRoot "legacy-art-validation-result.json"
	Assert-RequiredFiles @($regressionLegacyArtReceiptPath) "Regression legacy validation profile receipt"
	$regressionLegacyArtReceipt = Get-Content -Raw -LiteralPath $regressionLegacyArtReceiptPath | ConvertFrom-Json
	if ([IO.Path]::GetFullPath([string]$regressionLegacyArtReceipt.manifest_path) -ne [IO.Path]::GetFullPath($legacyArtManifestFreezeReceipt.Path) `
		-or [string]$regressionLegacyArtReceipt.manifest_sha256 -ne $legacyArtManifestFreezeReceipt.Sha256 `
		-or [string]$regressionLegacyArtReceipt.source_commit -ne $legacyArtValidationProfile.SourceCommit `
		-or @($regressionLegacyArtReceipt.files).Count -ne 8) {
		throw "Regression suite did not consume the frozen selected eight-file legacy art manifest. See $regressionLegacyArtReceiptPath"
	}
	Assert-InputHashesStable -Expected @($runManifest.profile_inputs)
	$stageStarted.Stop()
	& $markStage "regression-suites" "PASS" ([ordered]@{ suite="retained+opening"; result_marker=$regression.marker_pattern; stdout=$regression.stdout; stderr=$regression.stderr; evidence_root=$regressionRoot; legacy_art_manifest=$regressionLegacyArtReceipt.manifest_path; legacy_art_manifest_sha256=$regressionLegacyArtReceipt.manifest_sha256; legacy_art_source_commit=$regressionLegacyArtReceipt.source_commit }) $stageStarted.ElapsedMilliseconds

	$currentStage = "normal-save-process"
	$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")
	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$saveProject = Join-Path $runRoot "normal-save-project"
	New-Item -ItemType Directory -Path $saveProject -Force | Out-Null
	$saveCopyLog = Join-Path $logsRoot "normal-save-source-copy.log"
	& robocopy $frozenProject $saveProject /E /XD ".godot" ".git" ".import" "internal_art" /XF "*.import" /R:1 /W:1 /NFL /NDL /NJH /NJS /NP *> $saveCopyLog
	$saveCopyExit = $LASTEXITCODE
	if ($saveCopyExit -ge 8) { throw "Normal-save isolated project copy failed with robocopy exit $saveCopyExit. See $saveCopyLog" }
	Copy-CandidateRuntimeImportSettings $frozenProject $saveProject
	$saveCopyManifest = Get-SourceManifest $saveProject
	if ($saveCopyManifest.TreeSha256 -ne $profileManifest.TreeSha256) { throw "Normal-save project differs from the frozen technical-placeholder profile tree." }
	$saveRoot = Join-Path $runRoot "normal-save-evidence"
	$saveScript = Join-Path $saveProject "tools/test/run-normal-save-process.ps1"
	$save = Invoke-CheckedProcess -Name "normal-save-fresh-process" -FilePath $pwshCommand.Source `
		-Arguments @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $saveScript, "-GodotExe", $GodotExe, "-TimeoutSeconds", [string]$TimeoutSeconds, "-ProjectPath", $saveProject, "-SourceCommit", $sourceCommit, "-SourceBranch", $sourceBranch, "-SourceTreeDirty", ([string]$sourceTreeDirty), "-FrozenSource", "-EvidenceRoot", $saveRoot) `
		-LogDirectory $logsRoot -Timeout ($TimeoutSeconds * 5) -MarkerPattern 'NORMAL_SAVE_PIPELINE_RESULT\s+status=PASS\s+writer_exit=0\s+reader_exit=0\s+writer_marker=True\s+reader_marker=True\s+source=[0-9a-f]{40}' `
		-Environment @{ GV001_OPENING_FLOW="legacy"; GV001_CONTENT_PROFILE=$ContentProfile; OPENING_ART_TRIAL=""; OPENING_ART_ROOT="" }
	if (-not $save.passed) { throw "Normal Save→process-exit→Continue group failed. See $($save.stdout) and $($save.stderr)" }
	Assert-InputHashesStable -Expected @($runManifest.profile_inputs)
	$stageStarted.Stop()
	& $markStage "normal-save-process" "PASS" ([ordered]@{ result_marker=$save.marker_pattern; stdout=$save.stdout; stderr=$save.stderr; evidence_root=$saveRoot; copy_sha256=$saveCopyManifest.TreeSha256 }) $stageStarted.ElapsedMilliseconds

	$currentStage = "windows-debug-package"
	$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")
	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$packageRoot = Join-Path $runRoot "windows-debug-candidate"
	$builder = Join-Path $frozenProject "tools/package/build-windows-debug-candidate.ps1"
	$packageBuild = Invoke-CheckedProcess -Name "windows-debug-package-builder" -FilePath $pwshCommand.Source `
		-Arguments @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $builder, "-GodotExe", $GodotExe, "-ProjectPath", $frozenProject, "-OutputRoot", $packageRoot, "-CandidateName", "GV001-Program-Ready", "-RuntimeBaselineCommit", $sourceCommit, "-ContentProfile", $ContentProfile, "-SourceCommit", $sourceCommit, "-SourceBranch", $sourceBranch, "-SourceTreeDirty", ([string]$sourceTreeDirty), "-SmokeFrames", "120", "-OpeningArtRoot", $frozenRuntimeArtRoot) `
		-LogDirectory $logsRoot -Timeout ($TimeoutSeconds * 20) -MarkerPattern 'Result:\s+.*package-result\.json' `
		-Environment @{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE=$ContentProfile; OPENING_ART_TRIAL=""; OPENING_ART_ROOT="" }
	if (-not $packageBuild.passed) { throw "Windows Debug package builder failed. See $($packageBuild.stdout) and $packageBuild.stderr" }
	$packageResultPath = Join-Path $packageRoot "package-result.json"
	Assert-RequiredFiles @($packageResultPath) "package-builder result"
	$packageResult = Get-Content -Raw -LiteralPath $packageResultPath | ConvertFrom-Json
	if ($packageResult.status -ne "PASS" -or $packageResult.source_commit -ne $sourceCommit.ToLowerInvariant() `
		-or $packageResult.source_project_tree_sha256 -ne $profileManifest.TreeSha256 `
		-or $packageResult.content_profile -ne $ContentProfile -or $packageResult.gui_status -ne "NOT VERIFIED" `
		-or $packageResult.opening_art_profile.profile_id -ne $openingArtRuntimeProfile.Profile.profile_id `
		-or $packageResult.opening_art_profile.profile_manifest_sha256 -ne $openingArtRuntimeProfile.ManifestSha256 `
		-or @($packageResult.opening_art_profile.files).Count -ne 3) {
		throw "Package receipt does not match the frozen source/profile or misstates GUI status: $packageResultPath"
	}
	Assert-InputHashesStable -Expected @($runManifest.profile_inputs)
	$stageStarted.Stop()
	& $markStage "windows-debug-package" "PASS" ([ordered]@{ package_result=$packageResultPath; zip=$packageResult.zip; zip_sha256=$packageResult.zip_sha256; source_tree_sha256=$packageResult.source_project_tree_sha256; builder_stdout=$packageBuild.stdout }) $stageStarted.ElapsedMilliseconds

	$currentStage = "extracted-package-regressions"
	$script:CurrentStageStartedUtc = (Get-Date).ToUniversalTime().ToString("o")
	$stageStarted = [System.Diagnostics.Stopwatch]::StartNew()
	$extractedRoot = Join-Path $packageRoot "extracted"
	$packageConsole = Join-Path $extractedRoot "GV001-Program-Ready.console.exe"
	Assert-RequiredFiles @($packageConsole) "extracted Windows Debug package"
	$packageOpeningArtRoot = Join-Path $extractedRoot "technical-assets/opening"
	$packageOpeningArtManifest = Join-Path $packageOpeningArtRoot "opening-art-runtime-profile.json"
	$packageOpeningArtProfile = Read-OpeningArtRuntimeProfile -OpeningArtRoot $packageOpeningArtRoot -OpeningArtManifest $packageOpeningArtManifest
	if ($packageOpeningArtProfile.ManifestSha256 -ne $openingArtRuntimeProfile.ManifestSha256 `
		-or $packageOpeningArtProfile.Profile.profile_id -ne $openingArtRuntimeProfile.Profile.profile_id `
		-or $packageOpeningArtProfile.Files.Count -ne $openingArtFreezeReceipts.Count) {
		throw "Extracted package opening art inputs do not match the frozen technical runtime art profile."
	}
	foreach ($sourceEntry in @($openingArtFreezeReceipts)) {
		$packageEntry = @($packageResult.opening_art_profile.files | Where-Object { $_.file_name -eq $sourceEntry.file_name }) | Select-Object -First 1
		if ($null -eq $packageEntry -or [string]$packageEntry.sha256 -ne [string]$sourceEntry.sha256 `
			-or [long]$packageEntry.bytes -ne [long]$sourceEntry.bytes) {
			throw "Package opening art receipt differs from frozen source input $($sourceEntry.file_name)."
		}
	}
	$packageLogs = Join-Path $runRoot "extracted-package-regressions"
	New-Item -ItemType Directory -Path $packageLogs | Out-Null
	$packageRuntimeRoot = Join-Path $packageLogs "runtime-profile"
	foreach ($relative in @("appdata", "localappdata", "temp")) { New-Item -ItemType Directory -Path (Join-Path $packageRuntimeRoot $relative) -Force | Out-Null }
	$packageEnv = @{
		APPDATA=(Join-Path $packageRuntimeRoot "appdata"); LOCALAPPDATA=(Join-Path $packageRuntimeRoot "localappdata")
		TEMP=(Join-Path $packageRuntimeRoot "temp"); TMP=(Join-Path $packageRuntimeRoot "temp")
		GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE=$ContentProfile; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$packageOpeningArtRoot; OPENING_WALK_ART_ROOT=$packageOpeningArtRoot; OPENING_EXPECT_ART=""
	}
	$packageCases = @(
		@{ Name="type-play01-video"; Args=@(); Marker='PLAY01_VIDEO_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="type-play01-normal"; Args=@("--", "flow=normal"); Marker='PLAY01_RESULT\s+flow=normal\s+passed=\d+\s+failed=0' },
		@{ Name="type-play01-skip"; Args=@("--", "flow=skip"); Marker='PLAY01_RESULT\s+flow=skip\s+passed=\d+\s+failed=0' },
		@{ Name="type-play01-reader"; Args=@("--", "flow=reader"); Marker='PLAY01_RESULT\s+flow=reader\s+passed=\d+\s+failed=0' },
		@{ Name="opening-home"; Args=@("--", "phase=single"); Marker='FRM_OPENING_HOME_LEVEL_RESULT\s+phase=single\s+passed=\d+\s+failed=0' },
		@{ Name="opening-town"; Args=@("--", "--phase", "full"); Marker='FRM_OPENING_TOWN_RESULT\s+passed=\d+\s+failed=0\s+evidence=synthetic-not-gui' },
		@{ Name="opening-climb"; Args=@(); Marker='QIXUAN_CLIMB_RESULT\s+passed=\d+\s+failed=0\s+save=\S+' },
		@{ Name="opening-training"; Args=@(); Marker='FRM_OPENING_TRAINING_LEVEL_RESULT\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI' },
		@{ Name="opening-ch6-9"; Args=@(); Marker='OPENING_CH6_9_STAGE_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="opening-outcomes"; Args=@(); Marker='OPENING_HOST_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="performance-binding"; Args=@(); Marker='PERFORMANCE_BINDING_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="opening-performance-audio-caption"; Args=@(); Marker='FRM_NPS_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="presentation-recovery-writer"; Args=@("--", "phase=writer"); Marker='PRESENTATION_RECOVERY_RESULT\s+phase=writer\s+passed=\d+\s+failed=0' },
		@{ Name="presentation-recovery-reader"; Args=@("--", "phase=read"); Marker='PRESENTATION_RECOVERY_RESULT\s+phase=read\s+passed=\d+\s+failed=0' },
		@{ Name="video-stage"; Args=@(); Marker='GV001_VIDEO_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="presentation-preferences"; Args=@(); Marker='NPS_PRESENTATION_PREFERENCES_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="settings-reduced-motion"; Args=@(); Marker='SETTINGS_REDUCED_MOTION_RESULT\s+passed=\d+\s+failed=0' },
		@{ Name="opening-bottle"; Args=@("--", "phase=bottle"); Marker='FRM_OPENING_TRAINING_LEVEL_RESULT\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI' },
		@{ Name="opening-bottle-process-writer"; Args=@("--", "phase=bottle_writer"); Marker='FRM_OPENING_BOTTLE_PROCESS_RESULT\s+phase=writer\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI' },
		@{ Name="opening-bottle-process-reader"; Args=@("--", "phase=bottle_reader"); Marker='FRM_OPENING_BOTTLE_PROCESS_RESULT\s+phase=read\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI' },
		@{ Name="opening-family-consumer"; Args=@(); Marker='OPENING_PREVIEW_FAILURES=0' },
		@{ Name="bound-performance-soak-20"; Args=@("--", "mode=bound", "cycles=20"); Marker='GV001_BOUND_SOAK_RESULT\s+cycles=20\s+completed=20\s+aborted=5\s+skipped=15\s+readonly_replays=15\s+failed=0\s+nodes_baseline=\d+\s+nodes_max=\d+\s+nodes_final=\d+\s+active_audio_baseline=\d+\s+active_audio_max=\d+\s+active_audio_final=\d+\s+memory_static_min_bytes=\d+\s+memory_static_max_bytes=\d+\s+memory_static_final_bytes=\d+\s+frame_interval_min_usec=\d+\s+frame_interval_max_usec=\d+\s+process_time_min_usec=\d+\s+process_time_max_usec=\d+\s+frame_samples=\d+\s+cycle_min_usec=\d+\s+cycle_max_usec=\d+' }
	)
	foreach ($feature in @('map-composition','gameplay-composition','stage-composition','text-bindings','art-bindings','world-assembly')) {
		$packageCases += @{ Name="type-$feature"; Args=@(); Marker="TYPE_$($feature.Replace('-','_').ToUpper())_RESULT passed=\d+ failed=0" }
	}
	foreach ($phase in @('writer','reader')) {
		$packageCases += @{ Name="type-production-$phase"; Args=@('--',"phase=$phase"); Marker="TYPE_PRODUCTION_JOURNEY_RESULT phase=$phase passed=\d+ failed=0" }
	}
	$packageResults = [System.Collections.Generic.List[object]]::new()
	$packageCases += @{ Name='type-practice-host'; Args=@(); Marker='TYPE_PRACTICE_HOST_RESULT passed=\d+ failed=0' }
	foreach ($case in $packageCases) {
		$caseUserArgs = @($case.Args)
		if ($caseUserArgs.Count -gt 0 -and $caseUserArgs[0] -eq "--") { $caseUserArgs = @($caseUserArgs | Select-Object -Skip 1) }
		$arguments = @("--headless", "--", ("gv001_case=" + $case.Name)) + $caseUserArgs
		$caseEnvironment = @{} + $packageEnv
		if ($case.Name -like "type-play01-*") { $caseEnvironment["GV001_OPENING_FLOW"] = "play01" }
		if ($case.Name -in @("opening-home", "opening-town", "opening-climb", "opening-training", "opening-bottle", "opening-family-consumer")) { $caseEnvironment["OPENING_ART_TRIAL"] = "1" }
		$result = Invoke-CheckedProcess -Name $case.Name -FilePath $packageConsole -Arguments $arguments -LogDirectory $packageLogs -Timeout $TimeoutSeconds -MarkerPattern $case.Marker -Environment $caseEnvironment -WorkingDirectory $extractedRoot
		$packageResults.Add($result)
		if (-not $result.passed) { throw "Extracted package regression '$($case.Name)' failed or lacked its marker; later package tests were withheld. See $($result.stdout) and $($result.stderr)" }
	}
	foreach ($phase in @("writer", "reader")) {
		$phaseEnvironment = @{} + $packageEnv
		$phaseEnvironment["GV001_OPENING_FLOW"] = "legacy"
		$phaseEnvironment["NORMAL_SAVE_PROCESS_RUN_ID"] = "gv001-package-$runId"
		$saveMarker = "NORMAL_SAVE_PROCESS_RESULT\s+phase=$phase\s+passed=\d+\s+failed=0\s+evidence=synthetic-not-gui"
		$result = Invoke-CheckedProcess -Name ("package-save-" + $phase) -FilePath $packageConsole `
		-Arguments @("--headless", "--", ("gv001_case=package-save-" + $phase), "phase=$phase") `
			-LogDirectory $packageLogs -Timeout $TimeoutSeconds -MarkerPattern $saveMarker -Environment $phaseEnvironment -WorkingDirectory $extractedRoot
		$packageResults.Add($result)
		if (-not $result.passed) { throw "Extracted package Save '$phase' phase failed; later package tests were withheld. See $($result.stdout) and $($result.stderr)" }
	}
	$packageRegressionResult = [ordered]@{
		status="PASS"; source_commit=$sourceCommit.ToLowerInvariant(); source_tree_sha256=$profileManifest.TreeSha256
		package_zip_sha256=$packageResult.zip_sha256; content_profile=$ContentProfile
		opening_art_profile_id=$packageOpeningArtProfile.Profile.profile_id
		opening_art_package_root_relative="technical-assets/opening"
		opening_art_files=@($packageResult.opening_art_profile.files)
		package_startup_status="PASS from builder receipt"; gui_status="NOT VERIFIED"
		results=@($packageResults)
	}
	$packageRegressionPath = Join-Path $packageLogs "package-regression-result.json"
	$packageRegressionResult | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $packageRegressionPath -Encoding UTF8
	Assert-InputHashesStable -Expected @($runManifest.profile_inputs)
	$stageStarted.Stop()
	& $markStage "extracted-package-regressions" "PASS" ([ordered]@{ result=$packageRegressionPath; cases=$packageResults.Count; package_startup="PASS from builder receipt"; gui_status="NOT VERIFIED" }) $stageStarted.ElapsedMilliseconds

	$overallStatus = "TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED"
} catch {
	$failureMessage = $_.Exception.Message
	$index = [Array]::IndexOf($script:StageNames, $currentStage)
	if ($index -ge 0 -and $pipelineStages[$index].status -eq "NOT_RUN") {
		$pipelineStages[$index].status = "FAIL"
		$pipelineStages[$index].started_utc = $script:CurrentStageStartedUtc
		$pipelineStages[$index].details = [ordered]@{ error=$failureMessage }
	}
	$overallStatus = "FAIL"
} finally {
	foreach ($name in $previousEnvironment.Keys) { [Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], "Process") }
}

if ($outputRootCreated -and -not [string]::IsNullOrWhiteSpace($OutputRoot) -and (Test-Path -LiteralPath $runRoot -PathType Container)) {
	$finalPackageResult = $null
	$finalPackageRegressionResult = $null
	$finalPackageResultPath = Join-Path $runRoot "windows-debug-candidate/package-result.json"
	$finalPackageRegressionPath = Join-Path $runRoot "extracted-package-regressions/package-regression-result.json"
	if (Test-Path -LiteralPath $finalPackageResultPath -PathType Leaf) { $finalPackageResult = Get-Content -Raw -LiteralPath $finalPackageResultPath | ConvertFrom-Json }
	if (Test-Path -LiteralPath $finalPackageRegressionPath -PathType Leaf) { $finalPackageRegressionResult = Get-Content -Raw -LiteralPath $finalPackageRegressionPath | ConvertFrom-Json }
	$programResult = [ordered]@{
		schema_version=1; status=$overallStatus; current_stage=$currentStage; failure=$failureMessage
		source=$runManifest; preflight_profile=$preflight; stages=@($pipelineStages)
		package_result=$finalPackageResult
		package_regression_result=$finalPackageRegressionResult
		gui_status="NOT VERIFIED"; owner_content_acceptance="UPSTREAM_PENDING_OR_NOT_REVIEWED"
		program_readiness="NOT ESTABLISHED BY AUTOMATION ALONE"
	}
	$programResult | ConvertTo-Json -Depth 14 | Set-Content -LiteralPath $programResultPath -Encoding UTF8
	Write-Output ("PROGRAM_READY_RESULT status={0} stage={1} gui=NOT_VERIFIED package_regressions={2}" -f $overallStatus, $currentStage, (Test-Path -LiteralPath (Join-Path $runRoot "extracted-package-regressions/package-regression-result.json")))
	Write-Output "Result: $programResultPath"
}
if ($overallStatus -eq "FAIL") {
	[Console]::Error.WriteLine("Program readiness pipeline stopped at '$currentStage': $failureMessage")
	exit 1
}
