[CmdletBinding()]
param(
	[string]$GodotExe = $env:GODOT_EXE,
	[string]$ProjectPath
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "process-capture.ps1")
if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
	$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
}

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$knownGodot = "D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe"
	if (Test-Path -LiteralPath $knownGodot) { $GodotExe = $knownGodot }
}
if ([string]::IsNullOrWhiteSpace($GodotExe) -or -not (Test-Path -LiteralPath $GodotExe -PathType Leaf)) {
	throw "Godot 4.7.2 console executable not found. Pass -GodotExe or set GODOT_EXE."
}

$commandProcessor = $env:ComSpec
if ([string]::IsNullOrWhiteSpace($commandProcessor) -or -not (Test-Path -LiteralPath $commandProcessor -PathType Leaf)) {
	$systemRoot = [Environment]::GetEnvironmentVariable("SystemRoot", "Process")
	if (-not [string]::IsNullOrWhiteSpace($systemRoot)) {
		$fallbackCommandProcessor = Join-Path $systemRoot "System32\cmd.exe"
		if (Test-Path -LiteralPath $fallbackCommandProcessor -PathType Leaf) { $commandProcessor = $fallbackCommandProcessor }
	}
}
if ([string]::IsNullOrWhiteSpace($commandProcessor) -or -not (Test-Path -LiteralPath $commandProcessor -PathType Leaf)) {
	throw "Process capture check requires cmd.exe."
}

$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
$fixtureRoot = Join-Path $tempRoot ("r2r-process-capture-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $fixtureRoot | Out-Null
$passed = 0
$failed = 0
try {
	$negative = Invoke-R2RLoggedProcess `
		-FilePath $commandProcessor `
		-Arguments @("/d", "/c", "echo R2R_PROCESS_CAPTURE_MARKER & exit /b 7") `
		-WorkingDirectory $fixtureRoot `
		-StdoutPath (Join-Path $fixtureRoot "nonzero.stdout.log") `
		-StderrPath (Join-Path $fixtureRoot "nonzero.stderr.log") `
		-TimeoutSeconds 10
	if ($negative.Finished -and $negative.ExitCodeCaptured -and $negative.ExitCode -eq 7 -and $negative.Stdout.Contains("R2R_PROCESS_CAPTURE_MARKER")) {
		$passed++
	} else {
		$failed++
		Write-Output "R2R_PROCESS_CAPTURE_FAILED expected marker+exit=7, captured exit=$($negative.ExitCode), stdout='$($negative.Stdout)'"
	}

	$godot = Invoke-R2RLoggedProcess `
		-FilePath $GodotExe `
		-Arguments @("--version") `
		-WorkingDirectory $fixtureRoot `
		-StdoutPath (Join-Path $fixtureRoot "godot-version.stdout.log") `
		-StderrPath (Join-Path $fixtureRoot "godot-version.stderr.log") `
		-TimeoutSeconds 15
	if ($godot.Finished -and $godot.ExitCodeCaptured -and $godot.ExitCode -eq 0 -and $godot.Stdout -match '^4\.7\.2') {
		$passed++
	} else {
		$failed++
		Write-Output "R2R_PROCESS_CAPTURE_FAILED expected Godot 4.7.2 exit=0, captured exit=$($godot.ExitCode), stdout='$($godot.Stdout)'"
	}

	$stageRunner = Invoke-R2RLoggedProcess `
		-FilePath $GodotExe `
		-Arguments @("--headless", "--path", $ProjectPath, "--scene", "res://tests/reuse/frm_private_art_trial_loader_runner.tscn") `
		-WorkingDirectory $ProjectPath `
		-StdoutPath (Join-Path $fixtureRoot "stage-runner.stdout.log") `
		-StderrPath (Join-Path $fixtureRoot "stage-runner.stderr.log") `
		-TimeoutSeconds 30
	if ($stageRunner.Finished -and $stageRunner.ExitCodeCaptured -and $stageRunner.ExitCode -eq 0 -and $stageRunner.Stdout -match 'FRM_PRIVATE_ART_TRIAL_RESULT passed=13 failed=0') {
		$passed++
	} else {
		$failed++
		Write-Output "R2R_PROCESS_CAPTURE_FAILED private-art runner exit=$($stageRunner.ExitCode), stdout='$($stageRunner.Stdout)' stderr='$($stageRunner.Stderr)'"
	}

	$timeout = Invoke-R2RLoggedProcess `
		-FilePath $commandProcessor `
		-Arguments @("/d", "/c", "ping -n 6 127.0.0.1 > nul") `
		-WorkingDirectory $fixtureRoot `
		-StdoutPath (Join-Path $fixtureRoot "timeout.stdout.log") `
		-StderrPath (Join-Path $fixtureRoot "timeout.stderr.log") `
		-TimeoutSeconds 1
	if ($timeout.TimedOut -and -not $timeout.Finished -and (Test-Path -LiteralPath $timeout.StdoutPath) -and (Test-Path -LiteralPath $timeout.StderrPath)) {
		$passed++
	} else {
		$failed++
		Write-Output "R2R_PROCESS_CAPTURE_FAILED expected bounded timeout, timed_out=$($timeout.TimedOut), finished=$($timeout.Finished)"
	}
} finally {
	$resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
	if ($resolvedFixture.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase) -and (Split-Path -Leaf $resolvedFixture) -match '^r2r-process-capture-[0-9a-f]{32}$') {
		Remove-Item -LiteralPath $resolvedFixture -Recurse -Force -ErrorAction SilentlyContinue
	}
}

Write-Output "R2R_PROCESS_CAPTURE_RESULT passed=$passed failed=$failed"
if ($failed -gt 0) { exit 1 }
