[CmdletBinding()]
param(
	[Parameter(Mandatory = $true)]
	[string]$GodotExe,
	[string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path,
	[string]$OutputRoot,
	[string]$CandidateName = "G08-W5-Internal-Playtest",
	[string]$RuntimeBaselineCommit,
	[int]$SmokeFrames = 120,
	[ValidateSet("technical-placeholder")][string]$ContentProfile = "technical-placeholder",
	[string]$SourceCommit,
	[string]$SourceBranch,
	[ValidateSet("True", "False")][string]$SourceTreeDirty = "False",
	[string]$OpeningArtRoot
)

$ErrorActionPreference = "Stop"
$sourceTreeDirtyArgument = $false
if (-not [bool]::TryParse($SourceTreeDirty, [ref]$sourceTreeDirtyArgument)) {
	throw "-SourceTreeDirty must be True or False."
}
. (Join-Path $PSScriptRoot "../r2r/process-capture.ps1")
. (Join-Path $PSScriptRoot "opening-art-runtime-profile.ps1")

function Invoke-LoggedProcess([string]$FilePath, [string[]]$Arguments, [string]$WorkingDirectory, [string]$LogBase) {
	$stdoutPath = "$LogBase.stdout.log"
	$stderrPath = "$LogBase.stderr.log"
	$process = Invoke-R2RLoggedProcess -FilePath $FilePath -Arguments $Arguments -WorkingDirectory $WorkingDirectory -StdoutPath $stdoutPath -StderrPath $stderrPath
	if (-not $process.Finished -or -not $process.ExitCodeCaptured) {
		throw "Process '$FilePath' did not finish with a captured exit code. See $stdoutPath and $stderrPath"
	}
	[pscustomobject]@{
		ExitCode = $process.ExitCode
		Stdout = $process.StdoutPath
		Stderr = $process.StderrPath
	}
}

function Get-LogText($ProcessResult) {
	$parts = @()
	foreach ($path in @($ProcessResult.Stdout, $ProcessResult.Stderr)) {
		if (Test-Path -LiteralPath $path) { $parts += Get-Content -Raw -LiteralPath $path }
	}
	return ($parts -join "`n")
}

if (-not (Test-Path -LiteralPath $GodotExe)) { throw "Godot executable not found: $GodotExe" }
$GodotExe = (Resolve-Path -LiteralPath $GodotExe).Path
. (Join-Path $PSScriptRoot "candidate-name-validation.ps1")
$CandidateName = Get-ValidatedCandidateName -Name $CandidateName
. (Join-Path $PSScriptRoot "candidate-source-files.ps1")
. (Join-Path $PSScriptRoot "windows-export-log-gate.ps1")
$ProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Test-Path -LiteralPath (Join-Path $ProjectPath "project.godot"))) { throw "ProjectPath is not a Godot project: $ProjectPath" }
$openingArtRuntimeProfile = $null
if (-not [string]::IsNullOrWhiteSpace($OpeningArtRoot)) {
	$openingArtManifest = Join-Path $PSScriptRoot "opening-art-runtime-profile.json"
	$openingArtRuntimeProfile = Read-OpeningArtRuntimeProfile -OpeningArtRoot $OpeningArtRoot -OpeningArtManifest $openingArtManifest
}

$repoRoot = (Resolve-Path (Join-Path $ProjectPath "../..")).Path
if ([string]::IsNullOrWhiteSpace($SourceCommit)) {
	$sourceCommit = (& git -C $repoRoot rev-parse HEAD).Trim()
	if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($sourceCommit)) { throw "Could not resolve the source commit from $repoRoot; pass -SourceCommit for a frozen source copy." }
	$sourceBranch = (& git -C $repoRoot branch --show-current).Trim()
	$sourceStatus = (& git -C $repoRoot status --short -- apps/rpg-godot | Out-String).Trim()
	$resolvedSourceTreeDirty = -not [string]::IsNullOrWhiteSpace($sourceStatus)
} else {
	if ($SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw "-SourceCommit must be a full 40-character Git object ID." }
	$sourceCommit = $SourceCommit.ToLowerInvariant()
	$sourceBranch = if ([string]::IsNullOrWhiteSpace($SourceBranch)) { "frozen-source-copy" } else { $SourceBranch }
	$resolvedSourceTreeDirty = $sourceTreeDirtyArgument
}
if ([string]::IsNullOrWhiteSpace($RuntimeBaselineCommit)) { $RuntimeBaselineCommit = $sourceCommit }
if ($RuntimeBaselineCommit -notmatch '^[0-9a-fA-F]{40}$') { throw "-RuntimeBaselineCommit must be a full 40-character Git object ID; omit it to use the exact source SHA." }
$sourceFiles = @(Get-CandidateSourceFiles -ProjectPath $ProjectPath)
$sourceEntries = @($sourceFiles | ForEach-Object {
	$relativePath = $_.FullName.Substring($ProjectPath.TrimEnd('\').Length + 1).Replace('\', '/')
	"$relativePath`t$((Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant())"
} | Sort-Object)
$sourceTreeBytes = [Text.Encoding]::UTF8.GetBytes(($sourceEntries -join "`n"))
$sha256 = [Security.Cryptography.SHA256]::Create()
try { $sourceTreeSha256 = [BitConverter]::ToString($sha256.ComputeHash($sourceTreeBytes)).Replace('-', '') } finally { $sha256.Dispose() }
$godotVersion = (& $GodotExe --version 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $godotVersion -notmatch '^4\.7\.2') { throw "Expected Godot 4.7.2; got '$godotVersion'" }

if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
	$OutputRoot = Join-Path $env:TEMP ("g08-w5-f-package-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
}
$OutputRoot = [IO.Path]::GetFullPath($OutputRoot)
if (Test-Path -LiteralPath $OutputRoot) { throw "OutputRoot already exists; refusing to overwrite: $OutputRoot" }

$workRoot = Join-Path $OutputRoot "work"
$workProject = Join-Path $workRoot "project"
$packageRoot = Join-Path $OutputRoot "package"
$zipFileName = if ($CandidateName -eq "G08-W5-Internal-Playtest") { "G08-W5-Internal-Candidate.zip" } else { "$CandidateName-Internal-Candidate.zip" }
$manifestFileName = if ($CandidateName -eq "G08-W5-Internal-Playtest") { "W5-Candidate-Manifest.json" } else { "$CandidateName-Manifest.json" }
$zipPath = Join-Path $OutputRoot $zipFileName
$logsRoot = Join-Path $OutputRoot "logs"
New-Item -ItemType Directory -Path $workRoot, $packageRoot, $logsRoot | Out-Null

$copyLog = Join-Path $logsRoot "source-copy.log"
& robocopy $ProjectPath $workProject /E /XD ".godot" ".git" ".import" "internal_art" /XF "*.import" /R:1 /W:1 /NFL /NDL /NJH /NJS /NP *> $copyLog
$copyExitCode = $LASTEXITCODE
if ($copyExitCode -ge 8) { throw "Source copy failed with robocopy exit $copyExitCode. See $copyLog" }
Copy-CandidateRuntimeImportSettings $ProjectPath $workProject
if (Test-Path -LiteralPath (Join-Path $workProject ".godot")) { throw "Clean package source unexpectedly contains a .godot cache" }
if (Test-Path -LiteralPath (Join-Path $workProject "internal_art")) { throw "Clean package source unexpectedly contains private art" }
$openingArtPackageReceipts = @()
$openingArtPackageManifestReceipts = @()
$openingArtPackageManifestPath = $null
$openingArtPackageManifestSha256 = $null
if ($null -ne $openingArtRuntimeProfile) {
	$openingArtPackageReceipts = @(Copy-OpeningArtRuntimeProfile -RuntimeProfile $openingArtRuntimeProfile -DestinationRoot $packageRoot -PackageLayout)
	$openingArtPackageManifestReceipts = @($openingArtPackageReceipts | ForEach-Object {
		[ordered]@{
			file_name=$_.file_name
			role=$_.role
			destination_relative_path=$_.destination_relative_path.Replace('\', '/')
			bytes=$_.bytes
			sha256=$_.sha256
			width=$_.width
			height=$_.height
			profile_class=$_.profile_class
		}
	})
	$openingArtPackageManifestPath = Join-Path $packageRoot "technical-assets/opening/opening-art-runtime-profile.json"
	Copy-Item -LiteralPath $openingArtRuntimeProfile.ManifestPath -Destination $openingArtPackageManifestPath
	$openingArtPackageManifestSha256 = (Get-FileHash -LiteralPath $openingArtPackageManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($openingArtPackageManifestSha256 -ne $openingArtRuntimeProfile.ManifestSha256) {
		throw "Opening art package profile manifest changed while copying: expected=$($openingArtRuntimeProfile.ManifestSha256) actual=$openingArtPackageManifestSha256"
	}
}

# The PCK contains imported textures, but the strict trial loader reads source PNG
# bytes beside the exported executable. Copy only the reviewed flat source PNG set.
$repositoryArtSidecarWhitelist = @(
	"local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-idle-down-A-ART-PROVISIONAL.png",
	"local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png",
	"local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-idle-down-A-ART-PROVISIONAL.png",
	"local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-overhead-stand-B-ART-PROVISIONAL.png",
	"local/art_trials/20261029-hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.png",
	"local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png",
	"local/art_trials/title02_b_dusk_640x360_v01.png"
) | Sort-Object -CaseSensitive
$candidateRepositoryArtSidecarSources = @($sourceFiles | ForEach-Object {
	$relativePath = $_.FullName.Substring($ProjectPath.TrimEnd('\').Length + 1).Replace('\', '/')
	if ($relativePath -match '^local/art_trials/[^/]+\.png$') {
		[pscustomobject]@{ File=$_; RelativePath=$relativePath }
	}
} | Sort-Object RelativePath)
$candidateRepositoryArtSidecarPaths = @($candidateRepositoryArtSidecarSources | ForEach-Object RelativePath | Sort-Object -CaseSensitive)
$missingRepositoryArtSidecars = @($repositoryArtSidecarWhitelist | Where-Object { $_ -cnotin $candidateRepositoryArtSidecarPaths })
$unexpectedRepositoryArtSidecars = @($candidateRepositoryArtSidecarPaths | Where-Object { $_ -cnotin $repositoryArtSidecarWhitelist })
if ($missingRepositoryArtSidecars.Count -gt 0 -or $unexpectedRepositoryArtSidecars.Count -gt 0 `
	-or ($candidateRepositoryArtSidecarPaths -join "`n") -cne ($repositoryArtSidecarWhitelist -join "`n")) {
	throw "Candidate source art sidecars differ from the explicit seven-file allow-list; missing=[$($missingRepositoryArtSidecars -join ', ')]; unexpected=[$($unexpectedRepositoryArtSidecars -join ', ')]. Refusing implicit inclusion."
}
$repositoryArtSidecarSources = @()
foreach ($whitelistedPath in $repositoryArtSidecarWhitelist) {
	$sourceMatch = @($candidateRepositoryArtSidecarSources | Where-Object { $_.RelativePath -ceq $whitelistedPath })
	if ($sourceMatch.Count -ne 1) { throw "Whitelisted repository art sidecar must appear exactly once in candidate source files: $whitelistedPath" }
	$repositoryArtSidecarSources += $sourceMatch[0]
}
$repositoryArtSidecarReceipts = @()
$repositoryArtSidecarNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($entry in $repositoryArtSidecarSources) {
	if (-not $repositoryArtSidecarNames.Add($entry.RelativePath)) {
		throw "Duplicate candidate source art sidecar path: $($entry.RelativePath)"
	}
	$sourcePath = $entry.File.FullName
	$sourceManifestPrefix = $entry.RelativePath + "`t"
	$sourceManifestEntry = @($sourceEntries | Where-Object { $_.StartsWith($sourceManifestPrefix, [StringComparison]::Ordinal) })
	if ($sourceManifestEntry.Count -ne 1) {
		throw "Repository art sidecar is not present exactly once in the candidate source manifest: $($entry.RelativePath)"
	}
	$expectedSourceSha = $sourceManifestEntry[0].Substring($sourceManifestPrefix.Length).ToLowerInvariant()
	$sourceBytesBefore = (Get-Item -LiteralPath $sourcePath).Length
	$sourceShaBefore = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($sourceShaBefore -ne $expectedSourceSha) {
		throw "Repository art sidecar changed after source manifest hashing: $($entry.RelativePath) expected=$expectedSourceSha actual=$sourceShaBefore"
	}
	$destinationPath = Join-Path $packageRoot $entry.RelativePath.Replace('/', '\')
	if (Test-Path -LiteralPath $destinationPath) {
		throw "Repository art sidecar package destination already exists: $destinationPath"
	}
	New-Item -ItemType Directory -Path (Split-Path -Parent $destinationPath) -Force | Out-Null
	Copy-Item -LiteralPath $sourcePath -Destination $destinationPath
	$sourceBytesAfter = (Get-Item -LiteralPath $sourcePath).Length
	$sourceShaAfter = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
	$destinationBytes = (Get-Item -LiteralPath $destinationPath).Length
	$destinationSha = (Get-FileHash -LiteralPath $destinationPath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($sourceBytesBefore -ne $sourceBytesAfter -or $sourceShaBefore -ne $sourceShaAfter `
		-or $destinationBytes -ne $sourceBytesBefore -or $destinationSha -ne $sourceShaBefore) {
		throw "Repository art sidecar source/copy hash or size mismatch: $($entry.RelativePath) source=$sourceShaAfter/$sourceBytesAfter package=$destinationSha/$destinationBytes"
	}
	$repositoryArtSidecarReceipts += [ordered]@{
		source_relative_path=$entry.RelativePath
		destination_relative_path=$entry.RelativePath
		bytes=$destinationBytes
		sha256=$destinationSha
		profile_class="repository-art-sidecar"
	}
}

$import = Invoke-LoggedProcess $GodotExe @("--headless", "--editor", "--path", $workProject, "--import", "--quit") $workProject (Join-Path $logsRoot "native-import")
if ($import.ExitCode -ne 0) { throw "Clean import exited $($import.ExitCode). See $($import.Stdout) and $($import.Stderr)" }
$importText = Get-LogText $import
if ($importText -match '(?im)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)') {
	throw "Clean import reported a parser/script/failed-resource error. See the import logs."
}

$profileProbeRoot = Join-Path $OutputRoot "profile-probe"
foreach ($relative in @("appdata", "localappdata", "temp")) {
	New-Item -ItemType Directory -Path (Join-Path $profileProbeRoot $relative) -Force | Out-Null
}
$previousEnvironment = @{}
foreach ($name in @("APPDATA", "LOCALAPPDATA", "TEMP", "TMP")) {
	$previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
}
try {
	[Environment]::SetEnvironmentVariable("APPDATA", (Join-Path $profileProbeRoot "appdata"), "Process")
	[Environment]::SetEnvironmentVariable("LOCALAPPDATA", (Join-Path $profileProbeRoot "localappdata"), "Process")
	[Environment]::SetEnvironmentVariable("TEMP", (Join-Path $profileProbeRoot "temp"), "Process")
	[Environment]::SetEnvironmentVariable("TMP", (Join-Path $profileProbeRoot "temp"), "Process")
	$profileTest = Invoke-LoggedProcess $GodotExe @("--headless", "--path", $workProject, "--script", "res://tests/w5/w5_package_profile_runner.gd") $workProject (Join-Path $logsRoot "package-profile")
} finally {
	foreach ($name in $previousEnvironment.Keys) {
		[Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], "Process")
	}
}
$profileTestText = Get-LogText $profileTest
if ($profileTest.ExitCode -ne 0 -or $profileTestText -notmatch 'W5_PACKAGE_PROFILE_RESULT\s+passed=2\s+failed=0') {
	throw "Isolated profile check failed (exit=$($profileTest.ExitCode)). See $($profileTest.Stdout) and $($profileTest.Stderr)"
}

$exeName = "$CandidateName.exe"
$consoleName = "$CandidateName.console.exe"
$exePath = Join-Path $packageRoot $exeName
$export = Invoke-LoggedProcess $GodotExe @("--headless", "--path", $workProject, "--export-debug", "Windows Desktop", $exePath) $workProject (Join-Path $logsRoot "windows-export")
$exportGate = Test-WindowsExportLogGate -ExitCode $export.ExitCode `
	-StdoutText (Get-Content -Raw -LiteralPath $export.Stdout) `
	-StderrText (Get-Content -Raw -LiteralPath $export.Stderr)
$exportStatus = $exportGate.status
$exportReceipt = [ordered]@{
	status = $exportStatus
	godot = $godotVersion
	exit_code = $export.ExitCode
	error_lines = $exportGate.error_lines
	warning_lines = $exportGate.warning_lines
	unexpected_error_lines = $exportGate.unexpected_error_lines
	parser_or_resource_failure_lines = $exportGate.parser_or_resource_failure_lines
	baseline_diagnostics = $exportGate.baseline_diagnostics
	stdout = $export.Stdout
	stderr = $export.Stderr
}
$exportReceiptPath = Join-Path $OutputRoot "export-result.json"
$exportReceipt | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $exportReceiptPath -Encoding UTF8
if ($exportStatus -ne "PASS") {
	throw "Windows Debug export failed closed (exit=$($export.ExitCode), ERROR lines=$(@($exportGate.error_lines).Count), unexpected ERROR lines=$(@($exportGate.unexpected_error_lines).Count), parser/resource failures=$(@($exportGate.parser_or_resource_failure_lines).Count)). See $exportReceiptPath, $($export.Stdout), and $($export.Stderr)"
}
$consolePath = Join-Path $packageRoot $consoleName
foreach ($required in @($exePath, $consolePath)) {
	if (-not (Test-Path -LiteralPath $required)) { throw "Expected exported package file is missing: $required" }
}

$launcher = @"
@echo off
setlocal
set "PACKAGE_ROOT=%~dp0"
set "PROFILE_ROOT=%PACKAGE_ROOT%profile"
if not exist "%PROFILE_ROOT%\appdata" mkdir "%PROFILE_ROOT%\appdata"
if not exist "%PROFILE_ROOT%\localappdata" mkdir "%PROFILE_ROOT%\localappdata"
if not exist "%PROFILE_ROOT%\temp" mkdir "%PROFILE_ROOT%\temp"
if not exist "%PROFILE_ROOT%\logs" mkdir "%PROFILE_ROOT%\logs"
set "APPDATA=%PROFILE_ROOT%\appdata"
set "LOCALAPPDATA=%PROFILE_ROOT%\localappdata"
set "TEMP=%PROFILE_ROOT%\temp"
set "TMP=%PROFILE_ROOT%\temp"
$(@(if ($null -ne $openingArtRuntimeProfile) { 'set "OPENING_ART_TRIAL=1"'; 'set "OPENING_ART_ROOT=%PACKAGE_ROOT%technical-assets\opening"' } else { 'set "OPENING_ART_TRIAL="'; 'set "OPENING_ART_ROOT="' }) -join "`r`n")
start "Internal Debug Playtest" /wait "%PACKAGE_ROOT%$CandidateName.exe" --log-file "%PROFILE_ROOT%\logs\godot.log" %*
exit /b %ERRORLEVEL%
"@
Set-Content -LiteralPath (Join-Path $packageRoot "Start-Internal-Playtest.cmd") -Value $launcher -Encoding ASCII

$readme = @"
$CandidateName internal Windows x64 Debug candidate

Content profile: $ContentProfile (technical fixture profile; not approved content).

$(if ($null -ne $openingArtRuntimeProfile) { "Three hash-pinned provisional opening images are in technical-assets/opening and are enabled by this launcher's package-relative OPENING_ART_ROOT." } else { "No provisional opening runtime art was included; this launcher leaves OPENING_ART_TRIAL disabled." })

This is a private development package for local technical verification. It is not cleared for redistribution, adaptation or release. Novel and inherited media rights remain unresolved.

Run Start-Internal-Playtest.cmd. The launcher stores application data and logs under the package-local profile directory. Keep each extraction separate when testing independent routes.

This build is a Debug export. A successful headless package smoke proves startup only; it does not prove a GUI route, Save/Continue, audiovisual quality, FPS, Owner acceptance or release readiness.
"@
Set-Content -LiteralPath (Join-Path $packageRoot "README.txt") -Value $readme -Encoding UTF8

# Exporting all_resources does not include extensionless LICENSE files.
# Keep readable notices beside the unchanged executable/embedded PCK.
$noticeRoot = Join-Path $packageRoot "LICENSES"
New-Item -ItemType Directory -Path $noticeRoot | Out-Null
if ($godotVersion -notmatch '^4\.7\.2(?:[.-])') {
	throw "Regenerate the pinned Godot notices for this engine version before packaging: $godotVersion"
}
$notices = @(
	@{ Source = (Join-Path $ProjectPath "LICENSE"); Name = "Application-and-template.txt" },
	@{ Source = (Join-Path $ProjectPath "addons/dialogue_manager/LICENSE"); Name = "Dialogue-Manager.txt" },
	@{ Source = (Join-Path $PSScriptRoot "godot-4.7.2-notices.txt"); Name = "Godot-4.7.2.txt" }
)
foreach ($notice in $notices) {
	if (-not (Test-Path -LiteralPath $notice.Source -PathType Leaf)) {
		throw "Required software notice is missing: $($notice.Source)"
	}
	Copy-Item -LiteralPath $notice.Source -Destination (Join-Path $noticeRoot $notice.Name)
}
Add-Content -LiteralPath (Join-Path $packageRoot "README.txt") -Encoding UTF8 -Value @"

Software attribution and full third-party license texts are in LICENSES/.
These notices do not grant novel, character, provisional art or release rights.
"@

$binaryNames = @($exeName, $consoleName)
$binaries = @($binaryNames | ForEach-Object {
	$filePath = Join-Path $packageRoot $_
	$file = Get-Item -LiteralPath $filePath
	[pscustomobject]@{ file = $_; bytes = $file.Length; sha256 = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash }
})
$manifest = [pscustomobject]@{
	 candidate = "$CandidateName internal Windows x64 Debug"
	source_commit = $sourceCommit
	source_project_tree_sha256 = $sourceTreeSha256
	source_project_file_count = $sourceFiles.Count
	source_tree_dirty = $resolvedSourceTreeDirty
	branch = $sourceBranch
	runtime_baseline_commit = $RuntimeBaselineCommit
	content_profile = $ContentProfile
	godot = $godotVersion
	export_preset = "Windows Desktop"
	mode = "Debug"
	architecture = "x86_64"
	embedded_pck = $true
	story_ceiling = "CH0099"
	release_status = "private internal candidate; not cleared for redistribution"
	gui_status = "NOT VERIFIED by package builder"
	assets_rights = "inherited asset provenance and adaptation rights unresolved"
	opening_art_profile = if ($null -eq $openingArtRuntimeProfile) { $null } else { [ordered]@{
		profile_id=$openingArtRuntimeProfile.Profile.profile_id
		profile_class=$openingArtRuntimeProfile.Profile.profile_class
		profile_manifest="technical-assets/opening/opening-art-runtime-profile.json"
		profile_manifest_sha256=$openingArtPackageManifestSha256
		source_reference=$openingArtRuntimeProfile.Profile.source_reference
		files=@($openingArtPackageManifestReceipts)
	} }
	repository_art_sidecars = @($repositoryArtSidecarReceipts)
	binaries = $binaries
}
$manifestPath = Join-Path $packageRoot $manifestFileName
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding UTF8

Compress-Archive -Path (Join-Path $packageRoot "*") -DestinationPath $zipPath -CompressionLevel Optimal
Expand-Archive -LiteralPath $zipPath -DestinationPath (Join-Path $OutputRoot "extracted")
$extractedRoot = Join-Path $OutputRoot "extracted"
$packageManifest = Get-Content -Raw -LiteralPath (Join-Path $extractedRoot $manifestFileName) | ConvertFrom-Json
foreach ($binary in $packageManifest.binaries) {
	$extractedBinary = Join-Path $extractedRoot $binary.file
	if (-not (Test-Path -LiteralPath $extractedBinary)) { throw "ZIP is missing $($binary.file)" }
	$actualHash = (Get-FileHash -LiteralPath $extractedBinary -Algorithm SHA256).Hash
	if ($actualHash -ne $binary.sha256) { throw "ZIP binary hash mismatch for $($binary.file)" }
}
if ($null -ne $packageManifest.opening_art_profile) {
	$extractedOpeningArtRoot = Join-Path $extractedRoot "technical-assets/opening"
	$extractedOpeningArtManifest = Join-Path $extractedRoot $packageManifest.opening_art_profile.profile_manifest
	$extractedOpeningArtProfile = Read-OpeningArtRuntimeProfile -OpeningArtRoot $extractedOpeningArtRoot -OpeningArtManifest $extractedOpeningArtManifest
	if ($extractedOpeningArtProfile.ManifestSha256 -ne [string]$packageManifest.opening_art_profile.profile_manifest_sha256 `
		-or $extractedOpeningArtProfile.Profile.profile_id -ne [string]$packageManifest.opening_art_profile.profile_id `
		-or $extractedOpeningArtProfile.Files.Count -ne @($packageManifest.opening_art_profile.files).Count) {
		throw "Extracted opening art profile does not match its package manifest receipt."
	}
	foreach ($entry in @($packageManifest.opening_art_profile.files)) {
		$extractedPath = Join-Path $extractedRoot ([string]$entry.destination_relative_path).Replace('/', '\')
		if (-not (Test-Path -LiteralPath $extractedPath -PathType Leaf)) { throw "ZIP is missing opening art sidecar: $($entry.destination_relative_path)" }
		$actualHash = (Get-FileHash -LiteralPath $extractedPath -Algorithm SHA256).Hash.ToLowerInvariant()
		if ($actualHash -ne ([string]$entry.sha256).ToLowerInvariant() -or (Get-Item -LiteralPath $extractedPath).Length -ne [long]$entry.bytes) {
			throw "Extracted opening art hash/size mismatch: $($entry.destination_relative_path)"
		}
	}
}
$packageSidecars = @($packageManifest.repository_art_sidecars)
if ($packageSidecars.Count -ne $repositoryArtSidecarReceipts.Count -or $packageSidecars.Count -eq 0) {
	throw "Package manifest repository-art-sidecar count does not match the source receipt."
}
$packageSidecarNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($entry in $packageSidecars) {
	$sourceRelativePath = ([string]$entry.source_relative_path).Replace('\', '/')
	$destinationRelativePath = ([string]$entry.destination_relative_path).Replace('\', '/')
	if ($sourceRelativePath -cnotmatch '^local/art_trials/[^/]+\.png$' `
		-or $destinationRelativePath -cne $sourceRelativePath `
		-or -not $packageSidecarNames.Add($sourceRelativePath) `
		-or [string]$entry.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$entry.bytes -le 0) {
		throw "Package manifest contains an unsafe or incomplete repository art sidecar receipt: $sourceRelativePath"
	}
	$extractedPath = Join-Path $extractedRoot $destinationRelativePath.Replace('/', '\')
	if (-not (Test-Path -LiteralPath $extractedPath -PathType Leaf)) {
		throw "ZIP is missing repository art sidecar: $destinationRelativePath"
	}
	$actualHash = (Get-FileHash -LiteralPath $extractedPath -Algorithm SHA256).Hash.ToLowerInvariant()
	$actualBytes = (Get-Item -LiteralPath $extractedPath).Length
	if ($actualHash -ne ([string]$entry.sha256).ToLowerInvariant() -or $actualBytes -ne [long]$entry.bytes) {
		throw "Extracted repository art sidecar hash/size mismatch: $destinationRelativePath"
	}
}
$extractedSidecarRoot = Join-Path $extractedRoot "local/art_trials"
$extractedSidecarNames = if (Test-Path -LiteralPath $extractedSidecarRoot -PathType Container) {
	@(Get-ChildItem -LiteralPath $extractedSidecarRoot -File -Filter "*.png" | ForEach-Object Name | Sort-Object)
} else { @() }
$expectedSidecarNames = @($packageSidecars | ForEach-Object { Split-Path -Leaf ([string]$_.destination_relative_path) } | Sort-Object)
if (($extractedSidecarNames -join "`n") -cne ($expectedSidecarNames -join "`n")) {
	throw "Extracted repository art sidecar set differs from the package manifest."
}

$launcherPath = Join-Path $extractedRoot "Start-Internal-Playtest.cmd"
$packageLog = Join-Path $extractedRoot "profile\logs\godot.log"
$smokeStdout = Join-Path $logsRoot "packaged-headless-startup.stdout.log"
$smokeStderr = Join-Path $logsRoot "packaged-headless-startup.stderr.log"
Push-Location -LiteralPath $extractedRoot
try {
	& $launcherPath --headless --quit-after $SmokeFrames 1> $smokeStdout 2> $smokeStderr
	$smokeExitCode = $LASTEXITCODE
} finally {
	Pop-Location
}
if ($smokeExitCode -ne 0) { throw "Packaged launcher headless smoke exited $smokeExitCode. See $smokeStdout and $smokeStderr" }
if (-not (Test-Path -LiteralPath $packageLog)) { throw "Packaged launcher did not create its isolated Godot log: $packageLog" }
$packageLogText = Get-Content -Raw -LiteralPath $packageLog
if ($packageLogText -match '(?im)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)') {
	throw "Packaged headless startup reported a parser/script/failed-resource error. See $packageLog"
}

$result = [pscustomobject]@{
	status = "PASS"
	source_commit = $sourceCommit
	source_project_tree_sha256 = $sourceTreeSha256
	source_project_file_count = $sourceFiles.Count
	source_tree_dirty = $resolvedSourceTreeDirty
	runtime_baseline_commit = $RuntimeBaselineCommit
	content_profile = $ContentProfile
	opening_art_profile = $packageManifest.opening_art_profile
	repository_art_sidecars = $packageManifest.repository_art_sidecars
	branch = $sourceBranch
	godot = $godotVersion
	clean_import_exit = $import.ExitCode
	package_profile_test_exit = $profileTest.ExitCode
	debug_export_exit = $export.ExitCode
	debug_export_status = $exportStatus
	debug_export_error_lines = $exportGate.error_lines
	debug_export_baseline_diagnostics = $exportGate.baseline_diagnostics
	zip = $zipPath
	zip_bytes = (Get-Item -LiteralPath $zipPath).Length
	zip_sha256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
	package_headless_startup_exit = $smokeExitCode
	package_log = $packageLog
	profile_root = (Join-Path $extractedRoot "profile")
	gui_status = "NOT VERIFIED"
}
$resultPath = Join-Path $OutputRoot "package-result.json"
$result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $resultPath -Encoding UTF8
$result | Format-List | Out-String | Write-Host
Write-Host "Result: $resultPath"
