[CmdletBinding()]
param(
	[string]$GodotExe = $env:GODOT_EXE,
	[int]$TimeoutSeconds = 180,
	[string]$ProjectPath,
	[string]$SourceCommit,
	[string]$SourceBranch,
	[switch]$FrozenSource,
	[ValidateSet("True", "False")][string]$SourceTreeDirty = "False",
	[string]$EvidenceRoot
)

$ErrorActionPreference = "Stop"
$sourceTreeDirtyValue = $false
if (-not [bool]::TryParse($SourceTreeDirty, [ref]$sourceTreeDirtyValue)) {
	throw "-SourceTreeDirty must be True or False."
}
$script:SourceTreeDirtyValue = $sourceTreeDirtyValue
$requiredBase = "18e377b708a1c3fcf23ba76b606e2d119ad209de"
$projectRoot = if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
	(Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
} else {
	(Resolve-Path -LiteralPath $ProjectPath).Path
}
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot "project.godot") -PathType Leaf)) {
	throw "ProjectPath is not a Godot project: $projectRoot"
}
$repoRoot = (Resolve-Path (Join-Path $projectRoot "../..")).Path
$tempRoot = [Environment]::GetEnvironmentVariable("TEMP", "Process")
if ([string]::IsNullOrWhiteSpace($tempRoot)) {
	$tempRoot = [System.IO.Path]::GetTempPath()
}
$runId = "{0}-{1}" -f (Get-Date -Format "yyyyMMdd-HHmmss"), ([guid]::NewGuid().ToString("N").Substring(0, 8))
$runRoot = if ([string]::IsNullOrWhiteSpace($EvidenceRoot)) {
	Join-Path $tempRoot ("normal-save-process-" + $runId)
} else {
	[IO.Path]::GetFullPath($EvidenceRoot)
}
if (Test-Path -LiteralPath $runRoot) { throw "Normal-save EvidenceRoot already exists; refusing to overwrite: $runRoot" }
$logRoot = Join-Path $runRoot "logs"
$profileRoot = Join-Path $runRoot "profile"
$appDataRoot = Join-Path $profileRoot "appdata"
$localAppDataRoot = Join-Path $profileRoot "localappdata"
$processTempRoot = Join-Path $profileRoot "temp"
$metadataPath = Join-Path $runRoot "run-metadata.json"
$sourceStatusPath = Join-Path $runRoot "source-status.txt"
$sourceManifestPath = Join-Path $runRoot "source-content-manifest.tsv"

New-Item -ItemType Directory -Force -Path $logRoot, $appDataRoot, $localAppDataRoot, $processTempRoot | Out-Null

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$godotCommand = Get-Command "Godot_v4.7.2-stable_win64_console.exe" -ErrorAction SilentlyContinue
	if ($godotCommand) { $GodotExe = $godotCommand.Source }
}
if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$knownGodot = "D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe"
	if (Test-Path -LiteralPath $knownGodot) { $GodotExe = $knownGodot }
}
if ([string]::IsNullOrWhiteSpace($GodotExe) -or -not (Test-Path -LiteralPath $GodotExe)) {
	throw "Godot console executable not found. Pass -GodotExe or set GODOT_EXE. Run evidence directory: $runRoot"
}
$GodotExe = (Resolve-Path -LiteralPath $GodotExe).Path

function Invoke-GitText([string[]]$GitArguments) {
	$output = & git -C $script:repoRoot @GitArguments 2>&1
	$exit = $LASTEXITCODE
	if ($exit -ne 0) {
		throw "git $($GitArguments -join ' ') failed with exit ${exit}: $($output -join ' ')"
	}
	return ($output -join "`n").TrimEnd()
}

function Get-GitObjectId([string]$Expression) {
	$output = & git -C $script:repoRoot rev-parse --verify --quiet $Expression 2>$null
	if ($LASTEXITCODE -ne 0) { return "" }
	return ($output -join "").Trim()
}

function Get-RelativePathStatus([string[]]$StatusLines) {
	$result = @{}
	foreach ($line in $StatusLines) {
		if ([string]::IsNullOrWhiteSpace($line) -or $line.Length -lt 4) { continue }
		$relative = $line.Substring(3).Trim()
		if ($relative.Contains(" -> ")) { $relative = $relative.Split(" -> ")[-1].Trim() }
		$relative = $relative.Replace('"', '')
		$result[$relative] = $line.Substring(0, 2).Trim()
	}
	return $result
}

function Write-SourceSnapshot {
	if ($script:FrozenSource) {
		if ($script:SourceCommit -notmatch '^[0-9a-fA-F]{40}$') {
			throw "-FrozenSource requires -SourceCommit with a full 40-character Git object ID."
		}
		$sourceFilesScript = Join-Path $script:projectRoot "tools/package/candidate-source-files.ps1"
		if (-not (Test-Path -LiteralPath $sourceFilesScript -PathType Leaf)) { throw "Frozen-source manifest helper is missing: $sourceFilesScript" }
		. $sourceFilesScript
		$sourceFiles = @(Get-CandidateSourceFiles -ProjectPath $script:projectRoot)
		$manifestLines = @("path`tstatus`tworking_tree_sha256`tindex_object_id`thead_object_id")
		foreach ($file in $sourceFiles) {
			$relative = $file.FullName.Substring($script:projectRoot.TrimEnd('\').Length + 1).Replace('\', '/')
			$hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
			$manifestLines += "$relative`tFROZEN_COPY`t$hash`tunavailable`tunavailable"
		}
		[System.IO.File]::WriteAllLines($script:sourceStatusPath, @("frozen_source_commit=$script:SourceCommit", "source_tree_dirty=$script:SourceTreeDirtyValue"), [System.Text.UTF8Encoding]::new($false))
		[System.IO.File]::WriteAllLines($script:sourceManifestPath, $manifestLines, [System.Text.UTF8Encoding]::new($false))
		return [ordered]@{
			RepositoryRoot = "FROZEN_COPY_NO_GIT_METADATA"
			ProjectRoot = $script:projectRoot
			Head = $script:SourceCommit.ToLowerInvariant()
			Branch = $script:SourceBranch
			RequiredBase = "NOT_CHECKED_FOR_FROZEN_COPY"
			RequiredBaseIsAncestor = $null
			FrozenCopy = $true
			Dirty = $script:SourceTreeDirtyValue
			PorcelainStatus = @("source_tree_dirty=$script:SourceTreeDirtyValue")
			StatusFile = $script:sourceStatusPath
			StatusFileSha256 = (Get-FileHash -LiteralPath $script:sourceStatusPath -Algorithm SHA256).Hash.ToLowerInvariant()
			ContentManifest = $script:sourceManifestPath
			ContentManifestSha256 = (Get-FileHash -LiteralPath $script:sourceManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
			TrackedOrUntrackedContentHashes = $manifestLines
		}
	}
	$head = Invoke-GitText @("rev-parse", "HEAD")
	$branch = Invoke-GitText @("branch", "--show-current")
	$baseCheckOutput = & git -C $script:repoRoot merge-base --is-ancestor $script:requiredBase $head 2>&1
	$baseIsAncestor = $LASTEXITCODE -eq 0
	if (-not $baseIsAncestor) {
		throw "Required source base $script:requiredBase is not an ancestor of HEAD $head."
	}
	$statusLines = @(& git -C $script:repoRoot status --porcelain=v1 --untracked-files=all)
	if ($LASTEXITCODE -ne 0) { throw "Unable to record Git working-tree status." }
	[System.IO.File]::WriteAllText($script:sourceStatusPath, (($statusLines -join "`n") + "`n"), [System.Text.UTF8Encoding]::new($false))
	$statusMap = Get-RelativePathStatus $statusLines
	$paths = [System.Collections.Generic.List[string]]::new()
	foreach ($relative in $statusMap.Keys) { $paths.Add([string]$relative) }
	foreach ($relative in @(
		"apps/rpg-godot/tests/ui/normal_save_process_runner.gd",
		"apps/rpg-godot/tests/ui/normal_save_process_runner.tscn",
		"apps/rpg-godot/tools/test/run-normal-save-process.ps1"
	)) {
		if (-not $paths.Contains($relative)) { $paths.Add($relative) }
	}
	$manifestLines = @("path`tstatus`tworking_tree_sha256`tindex_object_id`thead_object_id")
	foreach ($relative in ($paths | Sort-Object -Unique)) {
		$nativePath = Join-Path $script:repoRoot ($relative.Replace('/', '\'))
		$worktreeHash = "absent"
		if (Test-Path -LiteralPath $nativePath -PathType Leaf) {
			$worktreeHash = (Get-FileHash -LiteralPath $nativePath -Algorithm SHA256).Hash.ToLowerInvariant()
		}
		$gitPath = $relative.Replace('\', '/')
		$indexId = Get-GitObjectId (":" + $gitPath)
		$headId = Get-GitObjectId ("HEAD:" + $gitPath)
		$status = "clean"
		if ($statusMap.ContainsKey($relative)) { $status = [string]$statusMap[$relative] }
		$manifestLines += "$gitPath`t$status`t$worktreeHash`t$indexId`t$headId"
	}
	[System.IO.File]::WriteAllLines($script:sourceManifestPath, $manifestLines, [System.Text.UTF8Encoding]::new($false))
	return [ordered]@{
		RepositoryRoot = $script:repoRoot
		ProjectRoot = $script:projectRoot
		Head = $head
		Branch = $branch
		RequiredBase = $script:requiredBase
		RequiredBaseIsAncestor = $baseIsAncestor
		Dirty = ($statusLines.Count -gt 0)
		PorcelainStatus = $statusLines
		StatusFile = $script:sourceStatusPath
		StatusFileSha256 = (Get-FileHash -LiteralPath $script:sourceStatusPath -Algorithm SHA256).Hash.ToLowerInvariant()
		ContentManifest = $script:sourceManifestPath
		ContentManifestSha256 = (Get-FileHash -LiteralPath $script:sourceManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
		TrackedOrUntrackedContentHashes = $manifestLines
	}
}

function ConvertTo-StartProcessArgument([string]$Value) {
	if ($Value -match '[\s"]') { return '"' + $Value.Replace('"', '\"') + '"' }
	return $Value
}

function Invoke-GodotProcess([string]$Name, [string[]]$Arguments, [int]$LimitSeconds) {
	$stdoutPath = Join-Path $script:logRoot ($Name + ".stdout.log")
	$stderrPath = Join-Path $script:logRoot ($Name + ".stderr.log")
	[System.IO.File]::WriteAllText($stdoutPath, "", [System.Text.UTF8Encoding]::new($false))
	[System.IO.File]::WriteAllText($stderrPath, "", [System.Text.UTF8Encoding]::new($false))
	$result = [ordered]@{
		Name = $Name
		Arguments = $Arguments
		ProcessId = $null
		Started = $false
		TimedOut = $false
		TimeoutLimitSeconds = $LimitSeconds
		ExitCode = $null
		ExitCodeCaptured = $false
		Stdout = $stdoutPath
		Stderr = $stderrPath
		StartError = ""
	}
	$process = $null
	try {
		$argumentLine = (($Arguments | ForEach-Object { ConvertTo-StartProcessArgument ([string]$_) }) -join " ")
		$startInfo = [System.Diagnostics.ProcessStartInfo]::new()
		$startInfo.FileName = $script:GodotExe
		$startInfo.Arguments = $argumentLine
		$startInfo.WorkingDirectory = $script:projectRoot
		$startInfo.UseShellExecute = $false
		$startInfo.CreateNoWindow = $true
		$startInfo.RedirectStandardOutput = $true
		$startInfo.RedirectStandardError = $true
		# This retained driver validates the legacy village route even if its
		# caller runs under the new Debug opening route.
		$startInfo.Environment["GV001_OPENING_FLOW"] = "legacy"
		$process = [System.Diagnostics.Process]::new()
		$process.StartInfo = $startInfo
		if (-not $process.Start()) { throw "Godot process failed to start." }
		$result.Started = $true
		$result.ProcessId = $process.Id
		$stdoutTask = $process.StandardOutput.ReadToEndAsync()
		$stderrTask = $process.StandardError.ReadToEndAsync()
		$finished = $process.WaitForExit($LimitSeconds * 1000)
		if (-not $finished) {
			$result.TimedOut = $true
			try { $process.Kill() } catch { $result.StartError = "Timeout kill error: $($_.Exception.Message)" }
			$finished = $process.WaitForExit(10000)
		}
		if ($finished) {
			$process.WaitForExit()
			$result.ExitCode = $process.ExitCode
			$result.ExitCodeCaptured = $true
		}
		[System.IO.File]::WriteAllText($stdoutPath, $stdoutTask.GetAwaiter().GetResult(), [System.Text.UTF8Encoding]::new($false))
		[System.IO.File]::WriteAllText($stderrPath, $stderrTask.GetAwaiter().GetResult(), [System.Text.UTF8Encoding]::new($false))
	} catch {
		$result.StartError = $_.Exception.Message
		[System.IO.File]::AppendAllText($stderrPath, "PROCESS START/WAIT ERROR: $($result.StartError)`n", [System.Text.UTF8Encoding]::new($false))
	} finally {
		if ($null -ne $process) { $process.Dispose() }
	}
	return [pscustomobject]$result
}

function Get-PhaseEvidence($ProcessResult, [string]$PhaseName) {
	$stdout = if (Test-Path -LiteralPath $ProcessResult.Stdout) { Get-Content -Raw -LiteralPath $ProcessResult.Stdout } else { "" }
	$stderr = if (Test-Path -LiteralPath $ProcessResult.Stderr) { Get-Content -Raw -LiteralPath $ProcessResult.Stderr } else { "" }
	$combined = $stdout + "`n" + $stderr
	$startMarker = "NORMAL_SAVE_PROCESS_PHASE phase=$PhaseName run_id=$script:runId evidence=synthetic-not-gui"
	$startMarkerSeen = $combined.Contains($startMarker)
	$resultPattern = "NORMAL_SAVE_PROCESS_RESULT phase=$PhaseName passed=(?<passed>\d+) failed=0 evidence=synthetic-not-gui"
	$resultMatch = [regex]::Match($combined, $resultPattern)
	$passedCount = if ($resultMatch.Success) { [int]$resultMatch.Groups["passed"].Value } else { 0 }
	$parserErrors = Get-ParserErrors $ProcessResult
	$shutdownDiagnostics = @([regex]::Matches($combined,
		'(?im)^(?:WARNING:\s.*ObjectDB.*leaked at exit|ERROR:\s*\d+\s+resources?\s+still in use at exit)\b.*$') |
		ForEach-Object { $_.Value.Trim() })
	$success = $ProcessResult.Started -and $ProcessResult.ExitCodeCaptured -and $ProcessResult.ExitCode -eq 0 `
		-and -not $ProcessResult.TimedOut -and $startMarkerSeen -and $resultMatch.Success `
		-and $passedCount -gt 0 -and $parserErrors.Count -eq 0 -and $shutdownDiagnostics.Count -eq 0
	return [ordered]@{
		StartMarkerSeen = $startMarkerSeen
		ResultMarkerSeen = $resultMatch.Success
		PassedCount = $passedCount
		ParserErrors = $parserErrors
		ShutdownDiagnostics = $shutdownDiagnostics
		Success = $success
	}
}

function Get-ParserErrors($ProcessResult) {
	$parserPattern = '(?im)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)'
	$parserErrors = @()
	foreach ($entry in @(
		@{ Stream = "stdout"; Path = $ProcessResult.Stdout },
		@{ Stream = "stderr"; Path = $ProcessResult.Stderr }
	)) {
		$text = ""
		if (Test-Path -LiteralPath $entry.Path) {
			$contents = Get-Content -Raw -LiteralPath $entry.Path
			if ($null -ne $contents) { $text = [string]$contents }
		}
		foreach ($match in [regex]::Matches([string]$text, $parserPattern)) {
			$parserErrors += "$($entry.Stream): $($match.Value.Trim())"
		}
	}
	return ,$parserErrors
}

function Save-RunMetadata($Metadata) {
	$json = $Metadata | ConvertTo-Json -Depth 10
	[System.IO.File]::WriteAllText($script:metadataPath, $json, [System.Text.UTF8Encoding]::new($false))
}

$source = Write-SourceSnapshot
$godotBinaryHash = (Get-FileHash -LiteralPath $GodotExe -Algorithm SHA256).Hash.ToLowerInvariant()
$metadata = [ordered]@{
	SchemaVersion = 1
	EvidenceClassification = "Synthetic authored-state/process-boundary test; not GUI evidence."
	RunId = $runId
	Source = $source
	Godot = [ordered]@{ Executable = $GodotExe; BinarySha256 = $godotBinaryHash; Version = ""; VersionExitCode = $null; VersionExitCodeCaptured = $false }
	NativeImport = [ordered]@{ Process = $null; ParserErrors = @(); Success = $false }
	Isolation = [ordered]@{
		RunRoot = $runRoot
		ProfileRoot = $profileRoot
		Environment = [ordered]@{ APPDATA = $appDataRoot; LOCALAPPDATA = $localAppDataRoot; TEMP = $processTempRoot; TMP = $processTempRoot; GV001_OPENING_FLOW = "legacy" }
		SharedDurableSavePath = "user://normal-save-process.tres"
	}
	Phases = [ordered]@{
		Writer = [ordered]@{ Process = $null; Evidence = $null }
		Reader = [ordered]@{ Process = $null; Evidence = $null }
	}
	OverallSuccess = $false
}

$previousEnvironment = @{}
foreach ($name in @("APPDATA", "LOCALAPPDATA", "TEMP", "TMP", "NORMAL_SAVE_PROCESS_RUN_ID", "GV001_OPENING_FLOW")) {
	$previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
}

try {
	[Environment]::SetEnvironmentVariable("APPDATA", $appDataRoot, "Process")
	[Environment]::SetEnvironmentVariable("LOCALAPPDATA", $localAppDataRoot, "Process")
	[Environment]::SetEnvironmentVariable("TEMP", $processTempRoot, "Process")
	[Environment]::SetEnvironmentVariable("TMP", $processTempRoot, "Process")
	[Environment]::SetEnvironmentVariable("NORMAL_SAVE_PROCESS_RUN_ID", $runId, "Process")
	[Environment]::SetEnvironmentVariable("GV001_OPENING_FLOW", "legacy", "Process")

	$versionProcess = Invoke-GodotProcess "godot-version" @("--version") 30
	$versionText = Get-Content -Raw -LiteralPath $versionProcess.Stdout
	if ([string]::IsNullOrWhiteSpace($versionText)) { $versionText = Get-Content -Raw -LiteralPath $versionProcess.Stderr }
	$metadata.Godot.Version = (($versionText) -replace '\s+', ' ').Trim()
	$metadata.Godot.VersionExitCode = $versionProcess.ExitCode
	$metadata.Godot.VersionExitCodeCaptured = $versionProcess.ExitCodeCaptured

	# A fresh checkout has no global script class cache. Import it before the
	# normal game processes so their typed GDScript references resolve reliably.
	$importProcess = Invoke-GodotProcess "native-import" @("--headless", "--editor", "--path", $projectRoot, "--import", "--quit") $TimeoutSeconds
	$importParserErrors = Get-ParserErrors $importProcess
	$metadata.NativeImport.Process = $importProcess
	$metadata.NativeImport.ParserErrors = $importParserErrors
	$metadata.NativeImport.Success = ($importProcess.Started -and $importProcess.ExitCodeCaptured `
		-and $importProcess.ExitCode -eq 0 -and -not $importProcess.TimedOut -and $importParserErrors.Count -eq 0)
	Save-RunMetadata $metadata

	if ($metadata.NativeImport.Success) {
		$sceneArgs = @("--headless", "--path", $projectRoot, "--scene", "res://tests/ui/normal_save_process_runner.tscn", "--")
		$writerProcess = Invoke-GodotProcess "writer" ($sceneArgs + @("phase=writer")) $TimeoutSeconds
		$writerEvidence = Get-PhaseEvidence $writerProcess "writer"
		$metadata.Phases.Writer.Process = $writerProcess
		$metadata.Phases.Writer.Evidence = $writerEvidence
		Save-RunMetadata $metadata

		if ($writerProcess.ExitCodeCaptured -and $writerProcess.ExitCode -eq 0 -and $writerEvidence.Success) {
			# Only launch the reader after a successful writer has fully terminated.
			$readerProcess = Invoke-GodotProcess "reader" ($sceneArgs + @("phase=reader")) $TimeoutSeconds
			$readerEvidence = Get-PhaseEvidence $readerProcess "reader"
			$metadata.Phases.Reader.Process = $readerProcess
			$metadata.Phases.Reader.Evidence = $readerEvidence
			$metadata.OverallSuccess = ($writerEvidence.Success -and $readerEvidence.Success `
				-and $metadata.Godot.VersionExitCodeCaptured -and $metadata.Godot.VersionExitCode -eq 0)
		} else {
			$metadata.Phases.Reader.Evidence = [ordered]@{
				Skipped = $true
				Reason = "Writer did not complete successfully, so Continue was withheld because no valid save is available."
			}
		}
	}
	Save-RunMetadata $metadata
} finally {
	foreach ($name in $previousEnvironment.Keys) {
		[Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], "Process")
	}
}

if (-not $metadata.OverallSuccess) {
	throw "Normal Save→process exit→Continue evidence failed. Inspect separate logs and metadata under $runRoot"
}
Write-Output "Normal Save→process exit→Continue evidence passed. Run root: $runRoot"
Write-Output "Writer ExitCode=$($metadata.Phases.Writer.Process.ExitCode) captured=$($metadata.Phases.Writer.Process.ExitCodeCaptured); Reader ExitCode=$($metadata.Phases.Reader.Process.ExitCode) captured=$($metadata.Phases.Reader.Process.ExitCodeCaptured)"
Write-Output ("NORMAL_SAVE_PIPELINE_RESULT status=PASS writer_exit={0} reader_exit={1} writer_marker={2} reader_marker={3} source={4}" -f $metadata.Phases.Writer.Process.ExitCode, $metadata.Phases.Reader.Process.ExitCode, $metadata.Phases.Writer.Evidence.ResultMarkerSeen, $metadata.Phases.Reader.Evidence.ResultMarkerSeen, $metadata.Source.Head)
