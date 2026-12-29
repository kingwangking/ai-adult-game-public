<#
.SYNOPSIS
Runs the retained RPG regression matrix and the GV-001 opening program suite.

.DESCRIPTION
The default remains the inherited 51-case retained matrix. Retained/All assemble only the
eight hash-pinned legacy art validation sidecars into the clean first-import project; the full
private directory is never copied. -Suite Opening selects the ordered
home/town/climb/training/CH6-9/outcomes/binding/recovery/video/preferences/bottle checks, and
-Suite All runs both. Old retained cases receive GV001_OPENING_FLOW=legacy only in their child
processes; opening cases receive GV001_OPENING_FLOW=opening. -Case/-ListCases remain supported.
Opening/All generate the synthetic media fixture in the isolated first-import copy. Every
selected scene/script and media prerequisite must exist before Godot is launched. The first
cold-import failure stops the suite. PASS means bounded headless automation only, not GUI or
Owner acceptance. See README.md for independent setup, portable input configuration, and examples.

.PARAMETER GodotExe
Godot 4.7.2 Windows console executable. Defaults to GODOT_EXE, then the current workstation's
Standard Godot installation.

.PARAMETER TimeoutSeconds
Per-process timeout in seconds. Defaults to 180.

.PARAMETER CaseNames
One or more independent cases marked FOCUSED by -ListCases. Ordered save/recovery groups are
full-suite only. The -Case alias is retained.

.PARAMETER ListCases
Prints the selected suite's case names and FOCUSED/FULL_ONLY classification, then exits without
launching Godot. It still resolves the Godot path and prepares an isolated source copy; Opening
and All also require the configured opening art directory.

.PARAMETER Suite
Retained (default), Opening, or All.

.PARAMETER ProjectPath
Godot project to copy for clean import and regression execution. Defaults to apps/rpg-godot.

.PARAMETER SourceCommit
Optional full source commit recorded in the result summary.

.PARAMETER EvidenceRoot
Optional new evidence directory. It must not exist before the run; omitted runs use a unique
temporary directory.

.PARAMETER SelfTest
Checks media/profile preflight, whitelist copy/hash behavior, and missing-input failures without launching Godot.

.PARAMETER OpeningArtRoot
Directory containing the three hash-pinned opening trial PNGs. May be set by
GV001_OPENING_ART_ROOT.

.PARAMETER LegacyArtRoot
Source directory containing the `internal_art` whitelist members needed by the retained old-stage suite.
May be set by GV001_LEGACY_ART_ROOT.

.PARAMETER LegacyArtManifest
Versioned exact path/size/SHA whitelist. A source archive at the recorded path is hash-checked when present.
May be set by GV001_LEGACY_ART_MANIFEST.

.EXAMPLE
pwsh -NoProfile -File tools/test/run-regressions.ps1 -SelfTest

.EXAMPLE
pwsh -NoProfile -File tools/test/run-regressions.ps1 -Suite Opening -Case performance-binding -GodotExe D:/tools/Godot_v4.7.2-stable_win64_console.exe -ProjectPath . -EvidenceRoot D:/verification/gv001-binding-001 -OpeningArtRoot D:/inputs/opening-art

.LINK
README.md
#>
[CmdletBinding()]
param(
	[string]$GodotExe = $env:GODOT_EXE,
	[int]$TimeoutSeconds = 180,
	[Alias("Case")][string[]]$CaseNames,
	[switch]$ListCases,
	[ValidateSet("Retained", "Opening", "All")][string]$Suite = "Retained",
	[string]$ProjectPath,
	[string]$SourceCommit,
	[string]$EvidenceRoot,
	[string]$OpeningArtRoot = $(if ([string]::IsNullOrWhiteSpace($env:GV001_OPENING_ART_ROOT)) { "D:/Dev/Repos/_verification/pr144-program-review-20261102/art-fixture" } else { $env:GV001_OPENING_ART_ROOT }),
	[string]$LegacyArtRoot = $(if ([string]::IsNullOrWhiteSpace($env:GV001_LEGACY_ART_ROOT)) { "D:/Dev/Repos/_verification/b01-3b560620-windows-20261028/extracted/internal_art" } else { $env:GV001_LEGACY_ART_ROOT }),
	[string]$LegacyArtManifest = $(if ([string]::IsNullOrWhiteSpace($env:GV001_LEGACY_ART_MANIFEST)) { Join-Path $PSScriptRoot "legacy-art-validation-profile.json" } else { $env:GV001_LEGACY_ART_MANIFEST }),
	[switch]$SelfTest
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "../r2r/process-capture.ps1")
. (Join-Path $PSScriptRoot "../content/content-process-evidence.ps1")
. (Join-Path $PSScriptRoot "../package/candidate-source-files.ps1")
. (Join-Path $PSScriptRoot "legacy-art-validation-profile.ps1")

function Test-SuiteNeedsOpeningMedia([string]$SuiteName) {
	return $SuiteName -in @("Opening", "All")
}

function Test-SuiteNeedsLegacyArt([string]$SuiteName, [bool]$ListOnly) {
	return -not $ListOnly -and $SuiteName -in @("Retained", "All")
}

function Get-RequiredExecutablePath([string]$Name) {
	$command = Get-Command $Name -ErrorAction SilentlyContinue
	if (-not $command -or [string]::IsNullOrWhiteSpace($command.Source) -or -not (Test-Path -LiteralPath $command.Source -PathType Leaf)) {
		throw "Opening regression suite requires '$Name' on PATH; media preflight stopped before Godot launch."
	}
	return (Resolve-Path -LiteralPath $command.Source).Path
}

function Resolve-OpeningMediaPrerequisites([string]$ProjectRoot) {
	$generator = Join-Path $ProjectRoot "tools/test/create-program-media-fixture.ps1"
	if (-not (Test-Path -LiteralPath $generator -PathType Leaf)) {
		throw "Opening regression suite requires media fixture generator: $generator. Media preflight stopped before Godot launch."
	}
	return [ordered]@{
		Generator = (Resolve-Path -LiteralPath $generator).Path
		PowerShell = Get-RequiredExecutablePath "pwsh"
		Ffmpeg = Get-RequiredExecutablePath "ffmpeg"
		Ffprobe = Get-RequiredExecutablePath "ffprobe"
	}
}

function Assert-GeneratedOpeningMediaFixture([string]$ProjectRoot) {
	$fixture = Join-Path $ProjectRoot "tests/fixtures/gv001/program-test.ogv"
	$manifestPath = Join-Path $ProjectRoot "tests/fixtures/gv001/program-test.fixture.json"
	foreach ($path in @($fixture, $manifestPath)) {
		if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
			throw "Opening media fixture generation omitted a required output: $path"
		}
	}
	$manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
	$actualSha = (Get-FileHash -LiteralPath $fixture -Algorithm SHA256).Hash.ToLowerInvariant()
	$actualBytes = (Get-Item -LiteralPath $fixture).Length
	if ($manifest.fixture -ne "res://tests/fixtures/gv001/program-test.ogv" -or [string]$manifest.sha256 -ne $actualSha -or [long]$manifest.bytes -ne $actualBytes -or $actualBytes -le 0) {
		throw "Opening media fixture manifest is missing or stale: $manifestPath expected_sha=$($manifest.sha256) actual_sha=$actualSha actual_bytes=$actualBytes"
	}
	return [ordered]@{ Fixture=$fixture; Manifest=$manifestPath; Sha256=$actualSha; Bytes=$actualBytes }
}

function Invoke-OpeningMediaFixtureGeneration([string]$ProjectRoot, [string]$LogRoot, $Toolchain, [int]$TimeoutSeconds) {
	$generator = Join-Path $ProjectRoot "tools/test/create-program-media-fixture.ps1"
	if (-not (Test-Path -LiteralPath $generator -PathType Leaf)) {
		throw "Media fixture generator was not copied into isolated test project: $generator"
	}
	$arguments = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $generator, "-ProjectPath", $ProjectRoot, "-FfmpegPath", $Toolchain.Ffmpeg, "-FfprobePath", $Toolchain.Ffprobe)
	$result = Invoke-R2RLoggedProcess -FilePath $Toolchain.PowerShell -Arguments $arguments `
		-StdoutPath (Join-Path $LogRoot "media-fixture-generation.stdout.log") `
		-StderrPath (Join-Path $LogRoot "media-fixture-generation.stderr.log") -WorkingDirectory $ProjectRoot -TimeoutSeconds $TimeoutSeconds
	if (-not $result.Finished -or -not $result.ExitCodeCaptured -or $result.TimedOut -or $result.ExitCode -ne 0) {
		throw "Opening media fixture generator failed (finished=$($result.Finished), timeout=$($result.TimedOut), exit=$($result.ExitCode)). See $($result.StdoutPath) and $($result.StderrPath)"
	}
	$receipt = Assert-GeneratedOpeningMediaFixture $ProjectRoot
	Write-Host "OPENING_MEDIA_FIXTURE_RESULT status=PASS project=$ProjectRoot sha256=$($receipt.Sha256) bytes=$($receipt.Bytes)"
	return $receipt
}

function Invoke-RegressionHarnessSelfTest {
	Assert-TypeProductionRuntimeEvidenceContract
	if ((Test-SuiteNeedsOpeningMedia "Retained") -or -not (Test-SuiteNeedsOpeningMedia "Opening") -or -not (Test-SuiteNeedsOpeningMedia "All")) {
		throw "Suite/media gating contract failed."
	}
	$selfRoot = Join-Path ([IO.Path]::GetTempPath()) ("gv001-regression-media-selftest-" + [guid]::NewGuid().ToString("N"))
	New-Item -ItemType Directory -Path $selfRoot | Out-Null
	$missingGeneratorRejected = $false
	try { Resolve-OpeningMediaPrerequisites $selfRoot } catch { $missingGeneratorRejected = $_.Exception.Message.Contains("requires media fixture generator") }
	$missingToolRejected = $false
	try { Get-RequiredExecutablePath ("gv001-missing-tool-" + [guid]::NewGuid().ToString("N")) } catch { $missingToolRejected = $_.Exception.Message.Contains("media preflight stopped before Godot launch") }
	$missingLegacyArtRejected = $false
	try {
		Read-LegacyArtValidationProfile -LegacyArtRoot (Join-Path $selfRoot "missing-legacy-art") `
			-LegacyArtManifest (Join-Path $PSScriptRoot "legacy-art-validation-profile.json")
	} catch { $missingLegacyArtRejected = $_.Exception.Message.Contains("source root is missing") }
	$legacyArtContract = Test-LegacyArtValidationProfileContract `
		-LegacyArtManifest (Join-Path $PSScriptRoot "legacy-art-validation-profile.json") -TemporaryRoot $selfRoot
	if (-not $missingGeneratorRejected -or -not $missingToolRejected -or -not $missingLegacyArtRejected `
		-or -not $legacyArtContract.Passed -or $legacyArtContract.FilesInstalled -ne 8 `
		-or -not $legacyArtContract.HashMismatchRejected -or -not $legacyArtContract.MissingArchiveAllowed) {
		Remove-Item -LiteralPath $selfRoot -Force
		throw "Regression preflight self-test failed (missing_generator=$missingGeneratorRejected missing_media_tool=$missingToolRejected missing_legacy_art=$missingLegacyArtRejected legacy_art_contract=$($legacyArtContract.Passed))."
	}
	Remove-Item -LiteralPath $selfRoot -Force
	Write-Output "REGRESSION_OPENING_MEDIA_SELFTEST_RESULT status=PASS retained_skips_media opening_requires_media all_requires_media missing_generator_rejected missing_media_tool_rejected missing_legacy_art_profile_input_rejected legacy_art_8file_copy_hash_mismatch_rejected optional_archive_source"
}

if ($SelfTest) {
	Invoke-RegressionHarnessSelfTest
	exit 0
}

$projectRoot = if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
	(Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
} else {
	(Resolve-Path -LiteralPath $ProjectPath).Path
}
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot "project.godot") -PathType Leaf)) {
	throw "ProjectPath is not a Godot project: $projectRoot"
}
$repoName = Split-Path -Leaf (Resolve-Path (Join-Path $projectRoot "../..")).Path
$runId = "{0}-{1}" -f (Get-Date -Format "yyyyMMdd-HHmmss"), ([guid]::NewGuid().ToString("N").Substring(0, 8))
$profileRoot = if ([string]::IsNullOrWhiteSpace($EvidenceRoot)) {
	Join-Path $env:TEMP ("g07-g08-ui-qa-" + $repoName)
} else {
	[IO.Path]::GetFullPath($EvidenceRoot)
}
$runRoot = if ([string]::IsNullOrWhiteSpace($EvidenceRoot)) { Join-Path $profileRoot $runId } else { $profileRoot }
if (Test-Path -LiteralPath $runRoot) { throw "Regression EvidenceRoot already exists; refusing to overwrite: $runRoot" }
$logRoot = Join-Path $runRoot "logs"
New-Item -ItemType Directory -Force -Path $logRoot, (Join-Path $runRoot "appdata"), (Join-Path $runRoot "localappdata"), (Join-Path $runRoot "temp") | Out-Null

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$godotCommand = Get-Command "Godot_v4.7.2-stable_win64_console.exe" -ErrorAction SilentlyContinue
	if ($godotCommand) {
		$GodotExe = $godotCommand.Source
	}
}
if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$knownGodot = "D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe"
	if (Test-Path -LiteralPath $knownGodot) { $GodotExe = $knownGodot }
}
if ([string]::IsNullOrWhiteSpace($GodotExe) -or -not (Test-Path -LiteralPath $GodotExe)) {
	throw "Godot 4.7.2 console executable not found. Pass -GodotExe or set GODOT_EXE."
}
$GodotExe = (Resolve-Path -LiteralPath $GodotExe).Path

$mediaToolchain = $null
if ((Test-SuiteNeedsOpeningMedia $Suite) -and -not $ListCases) {
	$mediaToolchain = Resolve-OpeningMediaPrerequisites $projectRoot
}
$legacyArtValidationProfile = $null
if (Test-SuiteNeedsLegacyArt $Suite ([bool]$ListCases)) {
	$legacyArtValidationProfile = Read-LegacyArtValidationProfile -LegacyArtRoot $LegacyArtRoot -LegacyArtManifest $LegacyArtManifest
}

$parserError = '(?im)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)'
$cleanImportProject = Join-Path $runRoot "first-import-project"
$cleanImportCopyLog = Join-Path $logRoot "native-import-copy.log"
New-Item -ItemType Directory -Force -Path $cleanImportProject | Out-Null
$copyArguments = @($projectRoot, $cleanImportProject, "/E", "/XD", ".godot", ".git", ".import", "internal_art", "/XF", "*.import")
if (Test-SuiteNeedsOpeningMedia $Suite) {
	$copyArguments += @("program-test.ogv", "program-test.ogv.uid", "program-test.fixture.json")
}
$copyArguments += @("/R:1", "/W:1", "/NFL", "/NDL", "/NJH", "/NJS", "/NP")
& robocopy @copyArguments *> $cleanImportCopyLog
$copyExitCode = $LASTEXITCODE
if ($copyExitCode -ge 8) {
	throw "Failed to prepare clean first-import project copy (robocopy exit $copyExitCode). See $cleanImportCopyLog"
}
Copy-CandidateRuntimeImportSettings $projectRoot $cleanImportProject
$legacyArtInstallReceipts = @()
if ($null -ne $legacyArtValidationProfile) {
	$legacyArtInstallReceipts = @(Install-LegacyArtValidationProfile -ValidationProfile $legacyArtValidationProfile -ProjectPath $cleanImportProject)
	$legacyArtResult = [ordered]@{
		schema_version=1
		profile_id=$legacyArtValidationProfile.Profile.profile_id
		profile_class="validation-only"
		content_scope=$legacyArtValidationProfile.Profile.content_scope
		manifest_path=$legacyArtValidationProfile.ManifestPath
		manifest_sha256=$legacyArtValidationProfile.ManifestSha256
		source_commit=$legacyArtValidationProfile.SourceCommit
		source_root=$legacyArtValidationProfile.SourceRoot
		source_archive_path=$legacyArtValidationProfile.SourceArchivePath
		source_archive_sha256=$legacyArtValidationProfile.SourceArchiveSha256
		source_archive_exists=$legacyArtValidationProfile.SourceArchiveExists
		source_archive_verified=$legacyArtValidationProfile.SourceArchiveVerified
		files=@($legacyArtInstallReceipts)
	}
	$legacyArtResult | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $runRoot "legacy-art-validation-result.json") -Encoding UTF8
	Write-Host "LEGACY_ART_VALIDATION_PROFILE_RESULT status=PASS profile=$($legacyArtValidationProfile.Profile.profile_id) class=validation-only files=$($legacyArtInstallReceipts.Count) archive_verified=$($legacyArtValidationProfile.SourceArchiveVerified)"
}
$cleanImportCache = Join-Path $cleanImportProject ".godot"
if (Test-Path -LiteralPath $cleanImportCache) {
	throw "Clean first-import copy unexpectedly contains a .godot cache: $cleanImportCache"
}
if (Test-Path -LiteralPath (Join-Path $cleanImportProject ".import")) {
	throw "Clean first-import copy unexpectedly contains a legacy .import cache directory. See $cleanImportCopyLog"
}
$cleanImportInitialCacheAbsent = -not (Test-Path -LiteralPath $cleanImportCache)
$mediaFixtureEvidence = $null
$nativeImportArgs = @("--headless", "--editor", "--path", $cleanImportProject, "--import", "--quit")
$testProject = $cleanImportProject
$cases = @(
	@{ Name="native-import"; Args=$nativeImportArgs; Marker=$null; ExpectedKill=$false; FirstImportCachePath=$cleanImportCache; FirstImportCacheInitiallyAbsent=$cleanImportInitialCacheAbsent },
	@{ Name="nps-smoke"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/smoke_runner.tscn"); Marker='NPS_SMOKE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="rpg-controls"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/rpg_controls.gd"); Marker='RPG_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="g08-input-map"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/frm/integration/g08_input_map_runner.gd"); Marker='G08_INPUT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="g08-combat-cultivation"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/combat/g08_combat_cultivation_runner.tscn"); Marker='G08_COMBAT_CULTIVATION_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="g08-combat-patterns"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/combat/g08_combat_patterns_runner.tscn"); Marker='G08_COMBAT_PATTERNS_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="g08-practice-loadout"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/combat/g08_practice_loadout_runner.tscn"); Marker='G08_PRACTICE_LOADOUT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="p2-integration"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_integration.gd"); Marker='P2_E2E_RESULT\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2-rejection"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_rejection.gd"); Marker='G06_REJECT_RESULT\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2-persistence-phase1"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_persistence.gd", "--", "phase=phase1"); Marker='P2_RESULT\s+phase=phase1\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2-persistence-phase2"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_persistence.gd", "--", "phase=phase2"); Marker='P2_RESULT\s+phase=phase2\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2-persistence-phase3"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_persistence.gd", "--", "phase=phase3"); Marker='P2_RESULT\s+phase=phase3\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2-crash-kill-after-effect"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_crash.gd", "--", "phase=kill_after_effect"); Marker='CRASH_INJECTION_EFFECT_SAVED'; ExpectedKill=$true },
	@{ Name="p2-crash-kill-after-commit"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_crash.gd", "--", "phase=kill_after_commit"); Marker='CRASH_INJECTION_OUTCOME_SAVED'; ExpectedKill=$true },
	@{ Name="p2-crash-verify"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2_crash.gd", "--", "phase=verify"); Marker='CRASH_RESULT\s+phase=verify\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2b-business-write"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2b_business.gd", "--", "mode=write"); Marker='P2B_RESULT\s+mode=write\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2b-business-read"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2b_business.gd", "--", "mode=read"); Marker='P2B_RESULT\s+mode=read\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="p2b-catalog-contract"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2b_contract_adversarial.gd"); Marker='CATALOG_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="p2b-level-flow"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/p2b_level_flow.gd"); Marker='P2B_LEVEL_RESULT\s+pass=\d+\s+fail=0'; ExpectedKill=$false },
	@{ Name="frm-story-host"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/nps/frm_story_host_runner.gd"); Marker='FRM_HOST_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-campaign-state"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/frm/integration/frm_campaign_state_runner.gd"); Marker='FRM_STATE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-story-conductor"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_story_conductor_runner.tscn"); Marker='FRM_CONDUCTOR_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-li-stream-contract"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_li_stream_aid_contract_runner.tscn"); Marker='FRM_LI_CONTRACT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-li-stream-playback"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_li_stream_aid_playback_runner.tscn"); Marker='FRM_LI_PLAYBACK_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-equipment-persistence"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_equipment_persistence_runner.tscn"); Marker='FRM_EQUIP_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-world-flow"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_world_flow_runner.tscn"); Marker='FRM_WORLD_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-exploration"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_exploration_runner.tscn"); Marker='FRM_EXPLORATION_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-u3-world-arc"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_world_arc_runner.tscn"); Marker='FRM_WORLD_ARC_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-u4-world-flow"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_world_u4_flow_runner.tscn"); Marker='FRM_U4_FLOW_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-wind-art-runtime"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/techniques/frm_wind_art_runner.tscn"); Marker='FRM_WIND_ART_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-li-chang-treatment"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_li_chang_treatment_runner.tscn"); Marker='FRM_LI_CHANG_TREATMENT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-wind-art-training"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_wind_art_training_runner.tscn"); Marker='FRM_WIND_STAGE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-caixia-raid"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_caixia_raid_runner.tscn"); Marker='FRM_CAIXIA_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-return-home"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_return_home_runner.tscn"); Marker='FRM_RETURN_HOME_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w4-nps-cleanup"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_w4_soak_runner.tscn"); Marker='W4_SOAK_RESULT\s+cycles=\d+\s+seconds=\d+\.\d+\s+nodes_baseline=\d+\s+nodes_max=\d+\s+nodes_final=\d+\s+audio_baseline=\d+\s+audio_max=\d+\s+audio_final=\d+\s+max_cycle_ms=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-character-lane"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/frm/characters/frm_character_lane_test.gd"); Marker='FRM_CHARACTER_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-npc-presence"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/frm/characters/frm_npc_presence_test.gd"); Marker='FRM_NPC_PRESENCE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="frm-scoped-agent"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/agents/frm_agent_contract.gd"); Marker='FRM_AGENT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="ui-flow"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/ui_flow_runner.tscn", "--quit-after", "900"); Marker='UI_QA_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w4-ui-accessibility"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/player_rpg_ui_accessibility_runner.tscn", "--quit-after", "900"); Marker='W4_UI_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w4-prefs-process-write"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/user_prefs_process_runner.tscn", "--", "mode=write"); Marker='W4_PREFS_RESULT\s+mode=write\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w4-prefs-process-reopen"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/user_prefs_process_runner.tscn", "--", "mode=read"); Marker='W4_PREFS_RESULT\s+mode=read\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w2-process-save"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--", "mode=process-write"); Marker='W2_START_SCREEN_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w2-process-continue"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--", "mode=process-continue"); Marker='W2_START_SCREEN_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w3-legacy-save-write"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--", "mode=w3-legacy-write"); Marker='W3_SAVE_COMPAT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w3-legacy-save-continue"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--", "mode=w3-legacy-continue"); Marker='W3_SAVE_COMPAT_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w2-start-screen-continue"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--quit-after", "3600"); Marker='W2_START_SCREEN_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="w1-chapter-flow"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/w1_chapter_flow_runner.tscn", "--quit-after", "2400"); Marker='W1_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false }
)
$w4BaselineCaseCount = $cases.Count
$w5AdditionalCases = @(
	@{ Name="w5-package-profile"; Args=@("--headless", "--path", $testProject, "--script", "res://tests/w5/w5_package_profile_runner.gd"); Marker='W5_PACKAGE_PROFILE_RESULT\s+passed=2\s+failed=0'; ExpectedKill=$false }
)
$cases += $w5AdditionalCases
$expectedCaseCount = $w4BaselineCaseCount + $w5AdditionalCases.Count
$priorMatrixCaseCount = $expectedCaseCount
$r4AdditionalCases = @(
	@{ Name="r4-practice-recovery-process-write"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_world_u4_flow_runner.tscn", "--", "mode=practice-process-write"); Marker='FRM_U4_PRACTICE_PROCESS_WRITE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false },
	@{ Name="r4-practice-recovery-process-continue"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/start_screen_continue_runner.tscn", "--", "mode=practice-process-continue"); Marker='FRM_U4_PRACTICE_PROCESS_CONTINUE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false }
)
$cases += $r4AdditionalCases
$expectedCaseCount = $priorMatrixCaseCount + $r4AdditionalCases.Count

# The retained suite is intentionally pinned to the old route on a per-process
# basis. This keeps the 51-case baseline truthful when the ordinary Debug
# StartScreen route changes to the new opening flow.
foreach ($case in $cases) {
	$case.Environment = @{ GV001_OPENING_FLOW = "legacy"; GV001_CONTENT_PROFILE = "technical-placeholder"; OPENING_ART_TRIAL = ""; OPENING_ART_ROOT = "" }
}

$openingCases = @(
	@{ Name="presentation-routes"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/presentation_routes_runner.tscn"); Marker='PRESENTATION_ROUTES_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="content-map"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/content_map_runner.tscn"); Marker='FRM_CONTENT_MAP_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="content-map-identity"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/content_map_identity_runner.tscn"); Marker='FRM_CONTENT_MAP_IDENTITY_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="type-play01-video"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/play01_video_runner.tscn"); Marker='PLAY01_VIDEO_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="play01"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="type-play01-normal"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/play01_runner.tscn", "--", "flow=normal"); Marker='PLAY01_RESULT\s+flow=normal\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="play01"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="type-play01-skip"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/play01_runner.tscn", "--", "flow=skip"); Marker='PLAY01_RESULT\s+flow=skip\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="play01"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="type-play01-reader"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/play01_runner.tscn", "--", "flow=reader"); Marker='PLAY01_RESULT\s+flow=reader\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="play01"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="performance-score"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/performance_score_runner.tscn"); Marker='PERFORMANCE_SCORE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-home"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/frm_opening_home_runner.tscn", "--", "phase=single"); Marker='FRM_OPENING_HOME_LEVEL_RESULT\s+phase=single\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL="1"; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-town"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/prototypes/frm_opening_town_runner.tscn", "--", "--phase", "full"); Marker='FRM_OPENING_TOWN_RESULT\s+passed=\d+\s+failed=0\s+evidence=synthetic-not-gui'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL="1"; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-climb"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_qixuan_climb_trial_runner.tscn"); Marker='QIXUAN_CLIMB_RESULT\s+passed=\d+\s+failed=0\s+save=\S+'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL="1"; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-training"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_opening_training_level_runner.tscn"); Marker='FRM_OPENING_TRAINING_LEVEL_RESULT\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL="1"; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-ch6-9"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_opening_ch6_9_stage_runner.tscn"); Marker='OPENING_CH6_9_STAGE_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-outcomes"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_opening_outcomes_runner.tscn"); Marker='OPENING_HOST_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="performance-binding"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/performance_binding_runner.tscn"); Marker='PERFORMANCE_BINDING_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-performance-audio-caption"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_performance_runner.tscn"); Marker='FRM_NPS_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="presentation-recovery-writer"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/presentation_recovery_process_runner.tscn", "--", "phase=writer"); Marker='PRESENTATION_RECOVERY_RESULT\s+phase=writer\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="presentation-recovery-reader"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/presentation_recovery_process_runner.tscn", "--", "phase=read"); Marker='PRESENTATION_RECOVERY_RESULT\s+phase=read\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="video-stage"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/video_stage_runner.tscn"); Marker='GV001_VIDEO_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="presentation-preferences"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/presentation_preferences_runner.tscn"); Marker='NPS_PRESENTATION_PREFERENCES_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="settings-reduced-motion"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/ui/reduced_motion_settings_runner.tscn"); Marker='SETTINGS_REDUCED_MOTION_RESULT\s+passed=\d+\s+failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-bottle"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_opening_training_level_runner.tscn", "--", "phase=bottle"); Marker='FRM_OPENING_TRAINING_LEVEL_RESULT\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-bottle-process-writer"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_opening_training_level_runner.tscn", "--", "phase=bottle_writer"); Marker='FRM_OPENING_BOTTLE_PROCESS_RESULT\s+phase=writer\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-bottle-process-reader"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/frm/world/frm_opening_training_level_runner.tscn", "--", "phase=bottle_reader"); Marker='FRM_OPENING_BOTTLE_PROCESS_RESULT\s+phase=read\s+passed=\d+\s+failed=0\s+evidence=technical-headless-not-GUI'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } },
	@{ Name="opening-family-consumer"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/opening_departure_preview_runner.tscn"); Marker='OPENING_PREVIEW_FAILURES=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL="1"; OPENING_ART_ROOT=$OpeningArtRoot; OPENING_EXPECT_ART="" } },
	@{ Name="bound-performance-soak-20"; Args=@("--headless", "--path", $testProject, "--scene", "res://tests/nps/frm_w4_soak_runner.tscn", "--", "mode=bound", "cycles=20"); Marker='GV001_BOUND_SOAK_RESULT\s+cycles=20\s+completed=20\s+aborted=5\s+skipped=15\s+readonly_replays=15\s+failed=0\s+nodes_baseline=\d+\s+nodes_max=\d+\s+nodes_final=\d+\s+active_audio_baseline=\d+\s+active_audio_max=\d+\s+active_audio_final=\d+\s+memory_static_min_bytes=\d+\s+memory_static_max_bytes=\d+\s+memory_static_final_bytes=\d+\s+frame_interval_min_usec=\d+\s+frame_interval_max_usec=\d+\s+process_time_min_usec=\d+\s+process_time_max_usec=\d+\s+frame_samples=\d+\s+cycle_min_usec=\d+\s+cycle_max_usec=\d+'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW="opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot } }
)

$openingCases += @{
	Name='type-content-preflight'; Args=@('--headless','--path',$testProject,'--scene','res://tests/nps/type_content_preflight_runner.tscn'); Marker='TYPE_CONTENT_PREFLIGHT_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$openingCases += @{
	Name='type-art-bindings'; Args=@('--headless','--path',$testProject,'--scene','res://tests/nps/type_art_bindings_runner.tscn'); Marker='TYPE_ART_BINDINGS_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$openingCases += @{
	Name='type-world-assembly'; Args=@('--headless','--path',$testProject,'--scene','res://tests/nps/type_world_assembly_runner.tscn'); Marker='TYPE_WORLD_ASSEMBLY_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$openingCases += @{
	Name='type-state-completion'; Args=@('--headless','--path',$testProject,'--scene','res://tests/state_machine/state_completion_validation_runner.tscn'); Marker='STATE_COMPLETION_VALIDATION_RESULT passed=7 failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$nativeImportCase = $cases[0]
foreach ($phase in @('writer','reader')) {
	$openingCases += @{
		Name="type-production-$phase"; Args=@('--headless','--path',$testProject,'--scene','res://tests/frm/type_production_journey_runner.tscn','--',"phase=$phase"); Marker="TYPE_PRODUCTION_JOURNEY_RESULT phase=$phase passed=\d+ failed=0"; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
	}
}
foreach ($feature in @('stage-composition','text-bindings','content-upgrade')) {
	$openingCases += @{
		Name="type-$feature"; Args=@('--headless','--path',$testProject,'--scene',"res://tests/nps/type_$($feature.Replace('-','_'))_runner.tscn"); Marker="TYPE_$($feature.Replace('-','_').ToUpper())_RESULT passed=\d+ failed=0"; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
	}
}
$openingCases += @{
	Name='type-gameplay-composition'; Args=@('--headless','--path',$testProject,'--scene','res://tests/frm/type_gameplay_composition_runner.tscn'); Marker='TYPE_GAMEPLAY_COMPOSITION_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$openingCases += @{
	Name='type-practice-host'; Args=@('--headless','--path',$testProject,'--scene','res://tests/frm/type_practice_host_runner.tscn'); Marker='TYPE_PRACTICE_HOST_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
$openingCases += @{
	Name='type-map-composition'; Args=@('--headless','--path',$testProject,'--scene','res://tests/frm/type_map_composition_runner.tscn'); Marker='TYPE_MAP_COMPOSITION_RESULT passed=\d+ failed=0'; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
}
foreach ($variant in @('material','cue','stage','edition','unknown','missing')) {
	$openingCases += @{
		Name="type-upgrade-$variant"; Args=@('--headless','--path',$testProject,'--scene','res://tests/nps/type_upgrade_variant_runner.tscn','--',"variant=$variant"); Marker="TYPE_UPGRADE_VARIANT_RESULT variant=$variant passed=\d+ failed=0"; ExpectedKill=$false; Environment=@{ GV001_OPENING_FLOW='opening'; GV001_CONTENT_PROFILE='technical-placeholder'; OPENING_ART_TRIAL=''; OPENING_ART_ROOT=$OpeningArtRoot }
	}
}
if ($Suite -eq "Opening") {
	$nativeImportCase.Environment = @{ GV001_OPENING_FLOW = "opening"; GV001_CONTENT_PROFILE="technical-placeholder"; OPENING_ART_TRIAL=""; OPENING_ART_ROOT=$OpeningArtRoot }
	$cases = @($nativeImportCase) + @($openingCases)
	$expectedCaseCount = $cases.Count
} elseif ($Suite -eq "All") {
	$cases = @($cases) + @($openingCases)
	$expectedCaseCount = $cases.Count
}

if ($Suite -in @("Opening", "All")) {
	if ([string]::IsNullOrWhiteSpace($OpeningArtRoot) -or -not (Test-Path -LiteralPath $OpeningArtRoot -PathType Container)) {
		throw "Opening art fixture root is missing for required suite '$Suite': $OpeningArtRoot"
	}
	$OpeningArtRoot = (Resolve-Path -LiteralPath $OpeningArtRoot).Path
	foreach ($case in $openingCases) {
		$case.Environment.OPENING_ART_ROOT = $OpeningArtRoot
		$case.Environment.OPENING_WALK_ART_ROOT = $OpeningArtRoot
	}
}

# Check all suite scene/script paths before launching Godot. A not-yet-delivered
# required runner is a visible prerequisite failure, not a skipped case.
foreach ($case in $cases) {
	$sceneIndex = [Array]::IndexOf($case.Args, "--scene")
	$scriptIndex = [Array]::IndexOf($case.Args, "--script")
	$resource = if ($sceneIndex -ge 0) { $case.Args[$sceneIndex + 1] } elseif ($scriptIndex -ge 0) { $case.Args[$scriptIndex + 1] } else { "" }
	if ($resource.StartsWith("res://")) {
		$relativePath = $resource.Substring(6).Replace('/', '\\')
		$nativePath = Join-Path $projectRoot $relativePath
		if (-not (Test-Path -LiteralPath $nativePath -PathType Leaf)) {
			throw "Required regression fixture is missing for suite '$Suite', case '$($case.Name)': $resource. The suite will not continue."
		}
	}
}

# The focused path deliberately permits only independent cases. Ordered process
# groups (save/read, crash/recovery, prefs, practice recovery) require the full run.
$focusableCases = @(
	"type-art-bindings",
	"type-world-assembly",
	"type-play01-video", "type-play01-normal", "type-play01-skip", "type-play01-reader",
	"type-content-preflight",
	"type-map-composition",
	"type-gameplay-composition",
	"type-practice-host",
	"type-stage-composition", "type-text-bindings",
	"type-content-upgrade",
	"nps-smoke", "rpg-controls", "g08-input-map", "g08-combat-cultivation",
	"g08-combat-patterns", "g08-practice-loadout", "frm-story-host",
	"frm-campaign-state", "frm-story-conductor", "frm-world-flow",
	"frm-exploration", "frm-u3-world-arc", "frm-u4-world-flow",
	"frm-character-lane", "frm-npc-presence", "ui-flow", "w4-ui-accessibility",
	"performance-binding", "presentation-routes", "content-map", "content-map-identity", "performance-score"
)
if ($ListCases) {
	$cases | ForEach-Object { "$(if ($_.Name -in $focusableCases) {'FOCUSED'} else {'FULL_ONLY'}) $($_.Name)" }
	exit 0
}
$focusableCases += @('material','cue','stage','edition','unknown','missing') | ForEach-Object { "type-upgrade-$_" }
if ($PSBoundParameters.ContainsKey("CaseNames")) {
	if ('type-play01-reader' -in $CaseNames -and 'type-play01-skip' -notin $CaseNames) {
		throw 'PLAY-01 reader requires its skip writer in the same ordered invocation.'
	}
	if ($null -eq $CaseNames -or $CaseNames.Count -eq 0 -or @($CaseNames | Where-Object { [string]::IsNullOrWhiteSpace($_) }).Count -gt 0) {
		throw "-Case needs at least one nonempty case name."
	}
	$unknown = @($CaseNames | Where-Object { $_ -notin @($cases | ForEach-Object Name) })
	if ($unknown.Count -gt 0) { throw "Unknown regression case: $($unknown -join ', ')" }
	$unsafe = @($CaseNames | Where-Object { $_ -notin $focusableCases })
	if ($unsafe.Count -gt 0) { throw "These cases require the ordered full suite: $($unsafe -join ', ')" }
	$selected = @("native-import") + @($CaseNames | Select-Object -Unique)
	$cases = @($cases | Where-Object { $_.Name -in $selected })
	$expectedCaseCount = $cases.Count
}

$previousEnvironment = @{}
foreach ($name in @("APPDATA", "LOCALAPPDATA", "TEMP", "TMP")) {
	$previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
}
[Environment]::SetEnvironmentVariable("APPDATA", (Join-Path $runRoot "appdata"), "Process")
[Environment]::SetEnvironmentVariable("LOCALAPPDATA", (Join-Path $runRoot "localappdata"), "Process")
[Environment]::SetEnvironmentVariable("TEMP", (Join-Path $runRoot "temp"), "Process")
[Environment]::SetEnvironmentVariable("TMP", (Join-Path $runRoot "temp"), "Process")

function Assert-RegressionCasesUseImportedProject() {
	foreach ($case in $cases) {
		$pathIndex = [Array]::IndexOf($case.Args, "--path")
		if ($pathIndex -lt 0 -or $pathIndex + 1 -ge $case.Args.Count) {
			throw "Regression case '$($case.Name)' does not specify a Godot project path."
		}
		if ($case.Args[$pathIndex + 1] -ne $cleanImportProject) {
			throw "Regression case '$($case.Name)' does not use the imported clean project: $($case.Args[$pathIndex + 1])"
		}
	}
}

function Test-GodotCaseSuccess([bool]$Finished, $ExitCode, [bool]$HasParserError, [bool]$HasMarker, [bool]$ExpectedKill) {
	if ($ExpectedKill) {
		# Intentional OS.kill cases are defined by the durable marker, not exit code.
		return ($Finished -and -not $HasParserError -and $HasMarker)
	}
	if ($null -eq $ExitCode -or $ExitCode -isnot [int]) { return $false }
	return ($Finished -and -not $HasParserError -and $HasMarker -and $ExitCode -eq 0)
}

function Assert-RegressionHarnessContract() {
	$probeStdout = Join-Path $logRoot "runner-contract-nonzero.stdout.log"
	$probeStderr = Join-Path $logRoot "runner-contract-nonzero.stderr.log"
	$commandProcessor = $env:ComSpec
	if ([string]::IsNullOrWhiteSpace($commandProcessor) -or -not (Test-Path -LiteralPath $commandProcessor -PathType Leaf)) {
		$systemRoot = [Environment]::GetEnvironmentVariable("SystemRoot", "Process")
		if (-not [string]::IsNullOrWhiteSpace($systemRoot)) {
			$fallbackCommandProcessor = Join-Path $systemRoot "System32\cmd.exe"
			if (Test-Path -LiteralPath $fallbackCommandProcessor -PathType Leaf) {
				$commandProcessor = $fallbackCommandProcessor
			}
		}
	}
	if ([string]::IsNullOrWhiteSpace($commandProcessor) -or -not (Test-Path -LiteralPath $commandProcessor -PathType Leaf)) {
		throw "Regression runner contract requires cmd.exe. Set ComSpec to a valid executable or provide SystemRoot\System32\cmd.exe."
	}
	$commandProcessor = (Resolve-Path -LiteralPath $commandProcessor).Path
	$probe = Invoke-R2RLoggedProcess -FilePath $commandProcessor -Arguments @("/d", "/c", "echo G08_REGRESSION_EXPECTED_MARKER & exit /b 7") -StdoutPath $probeStdout -StderrPath $probeStderr -TimeoutSeconds $TimeoutSeconds
	$probeHasMarker = [regex]::IsMatch(($probe.Stdout + "`n" + $probe.Stderr), "G08_REGRESSION_EXPECTED_MARKER")
	if (-not $probe.Finished -or -not $probe.ExitCodeCaptured -or $probe.ExitCode -ne 7 -or -not $probeHasMarker) {
		throw "Regression runner contract failed: real marker+exit-7 probe was not captured faithfully. See $probeStdout and $probeStderr"
	}
	if (Test-GodotCaseSuccess $probe.Finished $probe.ExitCode $false $probeHasMarker $false) {
		throw "Regression runner contract failed: a real marker with nonzero exit must fail."
	}
	if (Test-GodotCaseSuccess $true $null $false $true $false) {
		throw "Regression runner contract failed: an unavailable exit code must fail."
	}
	if (-not (Test-GodotCaseSuccess $true 0 $false $true $false)) {
		throw "Regression runner contract failed: a clean marked case must pass."
	}
	if (-not (Test-GodotCaseSuccess $true 7 $false $true $true)) {
		throw "Regression runner contract failed: an expected hard-kill case uses its durable marker."
	}
	Write-Host "runner-contract PASS cmd=$commandProcessor captured real marker+exit=7 and rejected it; missing exit rejected; expected-kill marker policy retained"
}

function Invoke-GodotCase($Case) {
	$stdoutPath = Join-Path $logRoot ($Case.Name + ".stdout.log")
	$stderrPath = Join-Path $logRoot ($Case.Name + ".stderr.log")
	$timer = [System.Diagnostics.Stopwatch]::StartNew()
	$environmentBefore = @{}
	try {
		foreach ($name in $Case.Environment.Keys) {
			$environmentBefore[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
			[Environment]::SetEnvironmentVariable($name, [string]$Case.Environment[$name], "Process")
		}
		$processResult = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments $Case.Args -StdoutPath $stdoutPath -StderrPath $stderrPath -TimeoutSeconds $TimeoutSeconds
	} finally {
		foreach ($name in $environmentBefore.Keys) { [Environment]::SetEnvironmentVariable($name, $environmentBefore[$name], "Process") }
	}
	$timer.Stop()
	$transcript = $processResult.Stdout + "`n" + $processResult.Stderr
	$hasParserError = [regex]::IsMatch($transcript, $parserError)
	$hasMarker = $null -eq $Case.Marker -or [regex]::IsMatch($transcript, $Case.Marker)
	$firstImportCacheCreated = $true
	if ($Case.Name -eq "native-import") {
		$firstImportCacheCreated = $Case.FirstImportCacheInitiallyAbsent -and (Test-Path -LiteralPath $Case.FirstImportCachePath)
	}
	$runtimeDiagnosticsPassed = Test-TypeProductionRuntimeEvidence $Case.Name $transcript
	$ok = (Test-GodotCaseSuccess $processResult.Finished $processResult.ExitCode $hasParserError $hasMarker $Case.ExpectedKill) -and $processResult.ExitCodeCaptured -and $firstImportCacheCreated -and $runtimeDiagnosticsPassed
	[pscustomobject]@{ Name=$Case.Name; Passed=$ok; ExitCode=$processResult.ExitCode; ExitCodeCaptured=$processResult.ExitCodeCaptured; ExpectedKill=$Case.ExpectedKill; TimedOut=$processResult.TimedOut; DurationMs=$timer.ElapsedMilliseconds; Log=$stdoutPath; ParserError=$hasParserError; Marker=$hasMarker; RuntimeDiagnosticsPassed=$runtimeDiagnosticsPassed; FirstImportCacheCreated=$firstImportCacheCreated }
}

try {
	Assert-RegressionCasesUseImportedProject
	if (Test-SuiteNeedsOpeningMedia $Suite) {
		$mediaFixtureEvidence = Invoke-OpeningMediaFixtureGeneration $cleanImportProject $logRoot $mediaToolchain 120
	}
	Assert-RegressionHarnessContract
	if ($w4BaselineCaseCount -ne 48) { throw "Expected the inherited W4 baseline to contain exactly 48 cases, found $w4BaselineCaseCount." }
	if ($priorMatrixCaseCount -ne 49) { throw "Expected the retained W4+W5 matrix to contain 49 cases, found $priorMatrixCaseCount." }
	if ($r4AdditionalCases.Count -ne 2) { throw "Expected two R4 practice recovery process cases, found $($r4AdditionalCases.Count)." }
	if (-not $PSBoundParameters.ContainsKey("CaseNames") -and $Suite -eq "Retained" -and ($cases.Count -ne 51 -or $cases.Count -ne $expectedCaseCount)) { throw "Expected 51 total W4+W5+R4 cases, found $($cases.Count)." }
	if (-not $PSBoundParameters.ContainsKey("CaseNames") -and $Suite -eq "Opening" -and $cases.Count -ne ($openingCases.Count + 1)) { throw "Expected $($openingCases.Count + 1) opening cases including cold import, found $($cases.Count)." }
	if (-not $PSBoundParameters.ContainsKey("CaseNames") -and $Suite -eq "All" -and $cases.Count -ne (51 + $openingCases.Count)) { throw "Expected $(51 + $openingCases.Count) total retained+opening cases, found $($cases.Count)." }
	$versionLog = Join-Path $logRoot "godot-version.log"
	& $GodotExe --version *> $versionLog
	if ($LASTEXITCODE -ne 0 -or -not (Get-Content -Raw $versionLog).Contains("4.7.2")) {
		throw "Expected the pinned Godot 4.7.2 runtime. See $versionLog"
	}
	$results = @()
	$sourceHead = $SourceCommit
	if ([string]::IsNullOrWhiteSpace($sourceHead)) {
		$sourceHead = (& git -C (Resolve-Path (Join-Path $projectRoot "../..")) rev-parse HEAD).Trim()
		if ($LASTEXITCODE -ne 0) { throw "Could not resolve source HEAD; pass -SourceCommit for a frozen source snapshot." }
	}
	$orderedReaderAfterWriter = @{
		"presentation-recovery-reader" = "presentation-recovery-writer"
		"opening-bottle-process-reader" = "opening-bottle-process-writer"
		"w4-prefs-process-reopen" = "w4-prefs-process-write"
		"w2-process-continue" = "w2-process-save"
		"w3-legacy-save-continue" = "w3-legacy-save-write"
		"r4-practice-recovery-process-continue" = "r4-practice-recovery-process-write"
	}
	foreach ($case in $cases) {
		if ($orderedReaderAfterWriter.ContainsKey($case.Name)) {
			$writerName = $orderedReaderAfterWriter[$case.Name]
			$writerResult = @($results | Where-Object { $_.Name -eq $writerName } | Select-Object -Last 1)
			if ($writerResult.Count -eq 0 -or -not $writerResult[0].Passed) {
				Write-Host "WITHHELD $($case.Name): prerequisite writer '$writerName' did not pass in this process group."
				$results += [pscustomobject]@{
					Name=$case.Name; Passed=$false; ExitCode=$null; ExitCodeCaptured=$false
					ExpectedKill=$false; TimedOut=$false; DurationMs=0
					Log="WITHHELD after failed/missing writer $writerName"; ParserError=$false
					Marker=$false; FirstImportCacheCreated=$true; Skipped=$true
				}
				break
			}
		}
		$result = Invoke-GodotCase $case
		$results += $result
		$label = if ($result.Passed) { "PASS" } else { "FAIL" }
		$exitCodeLabel = if ($result.ExitCodeCaptured) { [string]$result.ExitCode } elseif ($result.TimedOut) { "TIMEOUT" } else { "<missing>" }
		Write-Host ("{0,-33} {1} exit={2} duration_ms={3} exit_captured={4} timed_out={5} parser_error={6} marker={7} first_import={8}" -f $result.Name, $label, $exitCodeLabel, $result.DurationMs, $result.ExitCodeCaptured, $result.TimedOut, $result.ParserError, $result.Marker, $result.FirstImportCacheCreated)
		if (-not $result.Passed) { Write-Host "  log: $($result.Log)" }
		if ($case.Name -eq "native-import" -and -not $result.Passed) {
			Write-Host "Stopping regression suite immediately because the cold import did not pass."
			break
		}
	}
	$failed = @($results | Where-Object { -not $_.Passed })
	$missingExitCodes = @($results | Where-Object { -not $_.ExitCodeCaptured })
	$summaryPath = Join-Path $runRoot "summary.txt"
	@("Source HEAD: $sourceHead", "Godot: $GodotExe", "Profile: $runRoot", "Suite: $Suite", "Harness contract: PASS real marker+exit-7 rejected; missing exit rejected; expected-kill marker retained", "Native import source: $cleanImportProject", "Regression cases project: $cleanImportProject", "All regression cases use imported clean project: True", "Native import cache absent before run: $cleanImportInitialCacheAbsent", "Legacy validation art: $(if ($null -eq $legacyArtValidationProfile) {'NOT_REQUIRED'} else { $legacyArtValidationProfile.Profile.profile_id + ' files=' + $legacyArtInstallReceipts.Count })", "Opening media fixture: $(if ($null -eq $mediaFixtureEvidence) {'NOT_REQUIRED'} else { $mediaFixtureEvidence.Sha256 })", "W4 baseline cases: $w4BaselineCaseCount", "W5 additional cases: $($w5AdditionalCases.Count)", "Retained W4+W5 matrix cases: $priorMatrixCaseCount", "R4 additional cases: $($r4AdditionalCases.Count)", "Opening cases: $($openingCases.Count)", "Expected cases: $expectedCaseCount", "Cases: $($results.Count)", "Passed: $($results.Count - $failed.Count)", "Failed: $($failed.Count)", "Exit codes captured: $($results.Count - $missingExitCodes.Count)", "Exit codes missing: $($missingExitCodes.Count)") +
		@($results | ForEach-Object { $exitCodeLabel = if ($_.ExitCodeCaptured) { [string]$_.ExitCode } elseif ($_.TimedOut) { "TIMEOUT" } else { "<missing>" }; "$(if ($_.Passed) {'PASS'} else {'FAIL'}) $($_.Name) exit=$exitCodeLabel duration_ms=$($_.DurationMs) exit_captured=$($_.ExitCodeCaptured) expected_kill=$($_.ExpectedKill) timed_out=$($_.TimedOut) parser_error=$($_.ParserError) marker=$($_.Marker) first_import=$($_.FirstImportCacheCreated) log=$($_.Log)" }) |
		Set-Content -LiteralPath $summaryPath -Encoding UTF8
	Write-Host "Summary: $summaryPath"
	$suitePassed = $failed.Count -eq 0 -and $results.Count -eq $expectedCaseCount -and $missingExitCodes.Count -eq 0
	Write-Host ("REGRESSION_SUITE_RESULT suite={0} passed={1} cases={2} failed={3} missing_exit_codes={4} source={5}" -f $Suite, $suitePassed.ToString().ToLowerInvariant(), $results.Count, $failed.Count, $missingExitCodes.Count, $sourceHead)
	if (-not $suitePassed) { exit 1 }
} finally {
	foreach ($name in $previousEnvironment.Keys) {
		[Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], "Process")
	}
}
