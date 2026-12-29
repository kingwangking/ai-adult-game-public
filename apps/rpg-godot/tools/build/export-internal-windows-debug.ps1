[CmdletBinding()]
param(
	[string]$GodotExe = $env:GODOT_EXE,
	[string]$GodotAppDataRoot = $env:APPDATA,
	[string]$OutputRoot = "",
	[int]$GodotTimeoutSeconds = 300,
	[int]$StartupTimeoutSeconds = 30,
	[switch]$SkipGuiSmoke
)

$ErrorActionPreference = "Stop"
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$repositoryRoot = (Resolve-Path (Join-Path $projectRoot "../..")).Path
$separator = [System.IO.Path]::DirectorySeparatorChar

if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
	$runId = Get-Date -Format "yyyyMMdd-HHmmss"
	$OutputRoot = Join-Path $env:TEMP ("g07-g08-internal-playtest-" + $runId)
}
$OutputRoot = [System.IO.Path]::GetFullPath($OutputRoot)
$repositoryPrefix = $repositoryRoot.TrimEnd('\', '/') + $separator
if ($OutputRoot.StartsWith($repositoryPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or
	$OutputRoot.Equals($repositoryRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
	throw "OutputRoot must be outside the repository so internal packages cannot be committed accidentally: $OutputRoot"
}
if (Test-Path -LiteralPath $OutputRoot) {
	$existingItems = @(Get-ChildItem -LiteralPath $OutputRoot -Force)
	if ($existingItems.Count -gt 0) {
		throw "OutputRoot must be a new or empty directory: $OutputRoot"
	}
}

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$godotCommand = Get-Command "Godot_v4.7.2-stable_win64_console.exe" -ErrorAction SilentlyContinue
	if ($godotCommand) { $GodotExe = $godotCommand.Source }
}
if ([string]::IsNullOrWhiteSpace($GodotExe)) {
	$knownGodot = "D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe"
	if (Test-Path -LiteralPath $knownGodot) { $GodotExe = $knownGodot }
}
if ([string]::IsNullOrWhiteSpace($GodotExe) -or -not (Test-Path -LiteralPath $GodotExe)) {
	throw "Godot 4.7.2 console executable not found. Pass -GodotExe or set GODOT_EXE."
}
$GodotExe = (Resolve-Path -LiteralPath $GodotExe).Path
if ([string]::IsNullOrWhiteSpace($GodotAppDataRoot)) {
	$GodotAppDataRoot = "D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardProfile\Roaming"
}
if (-not (Test-Path -LiteralPath $GodotAppDataRoot)) {
	throw "Godot app-data root not found. Pass -GodotAppDataRoot with a profile containing Godot\export_templates\4.7.2.stable."
}
$GodotAppDataRoot = (Resolve-Path -LiteralPath $GodotAppDataRoot).Path
$templateRoot = Join-Path $GodotAppDataRoot "Godot\export_templates\4.7.2.stable"
foreach ($template in @("windows_debug_x86_64.exe", "windows_release_x86_64.exe")) {
	if (-not (Test-Path -LiteralPath (Join-Path $templateRoot $template))) {
		throw "Expected Godot 4.7.2 Windows template is missing: $(Join-Path $templateRoot $template)"
	}
}

$presetPath = Join-Path $projectRoot "export_presets.cfg"
if (-not (Test-Path -LiteralPath $presetPath)) {
	throw "The checked-in Windows export preset is missing: $presetPath"
}
$presetText = Get-Content -Raw -LiteralPath $presetPath
if ($presetText -notmatch '(?m)^name="Windows Desktop"\r?$' -or
	$presetText -notmatch '(?m)^binary_format/architecture="x86_64"\r?$' -or
	$presetText -notmatch '(?m)^binary_format/embed_pck=true\r?$' -or
	$presetText -notmatch '(?m)^debug/export_console_wrapper=1\r?$') {
	throw "Expected the Windows Desktop x86_64 Debug preset with an embedded PCK and console wrapper. Review $presetPath before exporting."
}

$packageRoot = Join-Path $OutputRoot "package"
$logsRoot = Join-Path $OutputRoot "logs"
$engineProfileRoot = Join-Path $OutputRoot "engine-profile"
$engineLocalAppData = Join-Path $engineProfileRoot "localappdata"
$engineTemp = Join-Path $engineProfileRoot "temp"
$profileRoot = Join-Path $packageRoot "profile"
$profileAppData = Join-Path $profileRoot "appdata"
$profileLocalAppData = Join-Path $profileRoot "localappdata"
$profileTemp = Join-Path $profileRoot "temp"
$exeName = "G07-G08-Internal-Playtest.exe"
$consoleWrapperName = "G07-G08-Internal-Playtest.console.exe"
$exePath = Join-Path $packageRoot $exeName
$consoleWrapperPath = Join-Path $packageRoot $consoleWrapperName
$launcherPath = Join-Path $packageRoot "Run-Internal-Playtest.cmd"
$readmePath = Join-Path $packageRoot "PLAYTEST-ONLY.txt"
$manifestPath = Join-Path $packageRoot "manifest.json"
$zipPath = Join-Path $OutputRoot "G07-G08-Internal-Playtest-Windows-x64-Debug.zip"

New-Item -ItemType Directory -Force -Path $OutputRoot, $packageRoot, $logsRoot, $engineLocalAppData, $engineTemp, $profileAppData, $profileLocalAppData, $profileTemp | Out-Null

function ConvertTo-QuotedArgument([string]$Value) {
	return '"' + $Value.Replace('"', '\"') + '"'
}

function Invoke-CapturedProcess([string]$Executable, [string[]]$Arguments, [string]$Name, [int]$TimeoutSeconds) {
	$stdoutPath = Join-Path $logsRoot ($Name + ".stdout.log")
	$stderrPath = Join-Path $logsRoot ($Name + ".stderr.log")
	$argumentString = (($Arguments | ForEach-Object { ConvertTo-QuotedArgument ([string]$_) }) -join " ")
	$process = Start-Process -FilePath $Executable -ArgumentList $argumentString -NoNewWindow -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
	$finished = $process.WaitForExit($TimeoutSeconds * 1000)
	$process.Refresh()
	if (-not $finished -and -not $process.HasExited) {
		$process.Kill()
	}
	$process.WaitForExit()
	$process.Refresh()
	$finished = $process.HasExited
	$exitCode = if ($finished) { [int]$process.ExitCode } else { -999 }
	$transcript = ""
	if (Test-Path -LiteralPath $stdoutPath) { $transcript += Get-Content -Raw -LiteralPath $stdoutPath }
	if (Test-Path -LiteralPath $stderrPath) { $transcript += "`n" + (Get-Content -Raw -LiteralPath $stderrPath) }
	[pscustomobject]@{ Name=$Name; Finished=$finished; ExitCode=$exitCode; Stdout=$stdoutPath; Stderr=$stderrPath; Transcript=$transcript }
}

$previousEnvironment = @{}
foreach ($name in @("APPDATA", "LOCALAPPDATA", "TEMP", "TMP")) {
	$previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
}
$gameProcess = $null

try {
	[Environment]::SetEnvironmentVariable("APPDATA", $GodotAppDataRoot, "Process")
	[Environment]::SetEnvironmentVariable("LOCALAPPDATA", $engineLocalAppData, "Process")
	[Environment]::SetEnvironmentVariable("TEMP", $engineTemp, "Process")
	[Environment]::SetEnvironmentVariable("TMP", $engineTemp, "Process")
	$versionResult = Invoke-CapturedProcess $GodotExe @("--version") "godot-version" $GodotTimeoutSeconds
	$versionTranscript = [string]$versionResult.Transcript
	$versionMatches = [regex]::IsMatch($versionTranscript, '4\.7\.2')
	$versionValid = [bool]$versionResult.Finished -and [int]$versionResult.ExitCode -eq 0 -and $versionMatches
	if (-not $versionValid) {
		throw "Expected Godot 4.7.2 (finished=$($versionResult.Finished), exit=$($versionResult.ExitCode), match=$versionMatches). See $($versionResult.Stdout) and $($versionResult.Stderr)"
	}

	$importResult = Invoke-CapturedProcess $GodotExe @("--headless", "--editor", "--path", $projectRoot, "--import", "--quit") "godot-import" $GodotTimeoutSeconds
	if (-not $importResult.Finished -or $importResult.ExitCode -ne 0) {
		throw "Godot import failed (finished=$($importResult.Finished), exit=$($importResult.ExitCode)). See $($importResult.Stdout) and $($importResult.Stderr)"
	}

	$exportResult = Invoke-CapturedProcess $GodotExe @("--headless", "--path", $projectRoot, "--export-debug", "Windows Desktop", $exePath) "godot-windows-debug-export" $GodotTimeoutSeconds
	if (-not $exportResult.Finished -or $exportResult.ExitCode -ne 0) {
		throw "Windows Debug export failed with exit $($exportResult.ExitCode). See $($exportResult.Stdout) and $($exportResult.Stderr)"
	}
	if (-not (Test-Path -LiteralPath $exePath) -or (Get-Item -LiteralPath $exePath).Length -le 0) {
		throw "Godot returned success but did not create the expected package executable: $exePath"
	}
	if (-not (Test-Path -LiteralPath $consoleWrapperPath) -or (Get-Item -LiteralPath $consoleWrapperPath).Length -le 0) {
		throw "Godot returned success but did not create the preset's console wrapper executable: $consoleWrapperPath"
	}

	$launcher = @'
@echo off
setlocal
set "APPDATA=%~dp0profile\appdata"
set "LOCALAPPDATA=%~dp0profile\localappdata"
set "TEMP=%~dp0profile\temp"
set "TMP=%~dp0profile\temp"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%LOCALAPPDATA%" mkdir "%LOCALAPPDATA%"
if not exist "%TEMP%" mkdir "%TEMP%"
"%~dp0G07-G08-Internal-Playtest.exe"
endlocal
'@
	$launcher | Set-Content -LiteralPath $launcherPath -Encoding ASCII

	$playtestNotice = @'
G07-G08 INTERNAL WINDOWS DEBUG PLAYTEST

This package is for private technical validation inside the project team only.
Do not publish, upload, mirror, or redistribute this executable or its contents.
Successful export and launch verify technical runnability only. They do not grant
rights to distribute the adapted source material, inherited artwork, tiles,
fonts, audio, add-ons, or other third-party content. Distribution and commercial
rights remain unresolved and require separate review and authorization.

For a clean, isolated save profile, launch with Run-Internal-Playtest.cmd.
'@
	$playtestNotice | Set-Content -LiteralPath $readmePath -Encoding UTF8

	$gitHead = "unknown"
	$gitBranch = "unknown"
	$headOutput = & git -C $repositoryRoot rev-parse HEAD 2>$null
	if ($LASTEXITCODE -eq 0 -and $headOutput) { $gitHead = ([string]$headOutput).Trim() }
	$branchOutput = & git -C $repositoryRoot branch --show-current 2>$null
	if ($LASTEXITCODE -eq 0 -and $branchOutput) { $gitBranch = ([string]$branchOutput).Trim() }
	$exeHash = (Get-FileHash -LiteralPath $exePath -Algorithm SHA256).Hash.ToLowerInvariant()
	$consoleWrapperHash = (Get-FileHash -LiteralPath $consoleWrapperPath -Algorithm SHA256).Hash.ToLowerInvariant()
	$godotExeHash = (Get-FileHash -LiteralPath $GodotExe -Algorithm SHA256).Hash.ToLowerInvariant()
	$exportScriptPath = $MyInvocation.MyCommand.Path
	$exportScriptHash = (Get-FileHash -LiteralPath $exportScriptPath -Algorithm SHA256).Hash.ToLowerInvariant()
	$versionText = ($versionTranscript -split "`r?`n" | Where-Object { $_ -match '4\.7\.2' } | Select-Object -First 1).Trim()
	$manifest = [ordered]@{
		artifact = "G07-G08 internal Windows x64 Debug playtest"
		distribution = "INTERNAL_ONLY_NOT_CLEARED_FOR_REDISTRIBUTION"
		created_utc = (Get-Date).ToUniversalTime().ToString("o")
		source_branch = $gitBranch
		source_commit = $gitHead
		godot_version = $versionText
		godot_executable_sha256 = $godotExeHash
		export_preset = "Windows Desktop"
		architecture = "x86_64"
		debug_export = $true
		pck_embedded = $true
		executable = $exeName
		executable_bytes = (Get-Item -LiteralPath $exePath).Length
		executable_sha256 = $exeHash
		console_wrapper_executable = $consoleWrapperName
		console_wrapper_bytes = (Get-Item -LiteralPath $consoleWrapperPath).Length
		console_wrapper_sha256 = $consoleWrapperHash
		export_script_sha256 = $exportScriptHash
		asset_distribution_rights = "NOT_ESTABLISHED_BY_THIS_TECHNICAL_EXPORT"
		verification = [ordered]@{
			project_import_exit_code = $importResult.ExitCode
				windows_debug_export_exit_code = $exportResult.ExitCode
				gui_startup_smoke = "PENDING"
			headless_startup_smoke = "NOT_RUN"
		}
	}

	foreach ($directory in @($profileAppData, $profileLocalAppData, $profileTemp)) {
		if (-not (Test-Path -LiteralPath $directory)) { New-Item -ItemType Directory -Force -Path $directory | Out-Null }
	}
	[Environment]::SetEnvironmentVariable("APPDATA", $profileAppData, "Process")
	[Environment]::SetEnvironmentVariable("LOCALAPPDATA", $profileLocalAppData, "Process")
	[Environment]::SetEnvironmentVariable("TEMP", $profileTemp, "Process")
	[Environment]::SetEnvironmentVariable("TMP", $profileTemp, "Process")

	$windowTitle = ""
	$startupResultText = ""
	if ($SkipGuiSmoke) {
		$headlessSmoke = Invoke-CapturedProcess $exePath @("--headless", "--quit-after", "120") "package-headless-startup" $StartupTimeoutSeconds
		$headlessParserError = [regex]::IsMatch([string]$headlessSmoke.Transcript, '(?im)(SCRIPT ERROR:|Parse Error:|Parser Error:|Failed to load script|Failed to compile|Compile Error:)')
		if (-not $headlessSmoke.Finished -or $headlessSmoke.ExitCode -ne 0 -or $headlessParserError) {
			throw "Packaged headless startup smoke failed (finished=$($headlessSmoke.Finished), exit=$($headlessSmoke.ExitCode), parser_error=$headlessParserError). See $($headlessSmoke.Stdout) and $($headlessSmoke.Stderr)"
		}
		$manifest.verification.gui_startup_smoke = "SKIPPED_BY_OWNER_REQUEST"
		$manifest.verification.headless_startup_smoke = "PASS: exported runtime exited cleanly after 120 headless frames"
		$startupResultText = "Packaged startup: headless PASS; GUI skipped by Owner request"
	} else {
		$smokeStdout = Join-Path $logsRoot "package-startup.stdout.log"
		$smokeStderr = Join-Path $logsRoot "package-startup.stderr.log"
		$gameProcess = Start-Process -FilePath $exePath -WorkingDirectory $packageRoot -PassThru -RedirectStandardOutput $smokeStdout -RedirectStandardError $smokeStderr
		$windowFound = $false
		for ($attempt = 0; $attempt -lt ($StartupTimeoutSeconds * 2); $attempt++) {
			Start-Sleep -Milliseconds 500
			$gameProcess.Refresh()
			if ($gameProcess.HasExited) { break }
			if ($gameProcess.MainWindowHandle -ne [IntPtr]::Zero) {
				$windowFound = $true
				break
			}
		}
		$gameProcess.Refresh()
		$responding = $false
		$windowHandle = ""
		if ($windowFound -and -not $gameProcess.HasExited) {
			Start-Sleep -Seconds 2
			$gameProcess.Refresh()
			$responding = $gameProcess.Responding
			$windowTitle = $gameProcess.MainWindowTitle
			$windowHandle = $gameProcess.MainWindowHandle.ToString()
		}
		$startupTranscript = ""
		if (Test-Path -LiteralPath $smokeStdout) { $startupTranscript += Get-Content -Raw -LiteralPath $smokeStdout }
		if (Test-Path -LiteralPath $smokeStderr) { $startupTranscript += "`n" + (Get-Content -Raw -LiteralPath $smokeStderr) }
		$parserError = [regex]::IsMatch($startupTranscript, '(?im)(SCRIPT ERROR:|Parse Error:|Parser Error:|Failed to load script|Failed to compile|Compile Error:)')
		$smokePassed = $windowFound -and $responding -and -not $parserError
		if ($gameProcess -and -not $gameProcess.HasExited) {
			$null = $gameProcess.CloseMainWindow()
			if (-not $gameProcess.WaitForExit(5000)) {
				$gameProcess.Kill()
				$gameProcess.WaitForExit()
			}
		}
		$gameProcess = $null
		if (-not $smokePassed) {
			throw "Packaged GUI startup smoke failed (window=$windowFound responding=$responding parser_error=$parserError). See $smokeStdout and $smokeStderr"
		}
		$manifest.verification.gui_startup_smoke = "PASS: main window appeared, responded, and showed no parser/compile error"
		$manifest.verification.gui_window_title = $windowTitle
		$manifest.verification.gui_window_handle = $windowHandle
		$startupResultText = "Packaged GUI startup: window='$windowTitle' responding=$responding parser_error=$parserError"
	}

	$manifestPathText = $manifest | ConvertTo-Json -Depth 6
	$manifestPathText | Set-Content -LiteralPath $manifestPath -Encoding UTF8

	Compress-Archive -LiteralPath @($exePath, $consoleWrapperPath, $launcherPath, $readmePath, $manifestPath) -DestinationPath $zipPath -CompressionLevel Optimal
	Add-Type -AssemblyName System.IO.Compression.FileSystem
	$archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
	try {
		$archiveNames = @($archive.Entries | ForEach-Object { $_.FullName })
		foreach ($requiredName in @($exeName, $consoleWrapperName, "Run-Internal-Playtest.cmd", "PLAYTEST-ONLY.txt", "manifest.json")) {
			if ($archiveNames -notcontains $requiredName) { throw "Package archive is missing $requiredName" }
		}
	} finally {
		$archive.Dispose()
	}
	$zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
	$summary = @(
		"Result: PASS",
		"Godot: $versionText",
		"Godot executable SHA-256: $godotExeHash",
		"Godot app-data root: $GodotAppDataRoot",
		"Source branch: $gitBranch",
		"Source commit: $gitHead",
		"Preset: Windows Desktop / x86_64 / Debug / embedded PCK",
		"Import: exit $($importResult.ExitCode)",
		"Export: exit $($exportResult.ExitCode)",
		$startupResultText,
		"Executable: $exePath",
		"Executable SHA-256: $exeHash",
		"Console wrapper: $consoleWrapperPath",
		"Console wrapper SHA-256: $consoleWrapperHash",
		"Exporter script SHA-256: $exportScriptHash",
		"ZIP: $zipPath",
		"ZIP SHA-256: $zipHash",
		"Rights: technical runnability only; asset distribution authorization not established"
	)
	$summary | Set-Content -LiteralPath (Join-Path $OutputRoot "summary.txt") -Encoding UTF8
	$summary | ForEach-Object { Write-Host $_ }
} finally {
	if ($gameProcess -and -not $gameProcess.HasExited) {
		$gameProcess.Kill()
		$gameProcess.WaitForExit()
	}
	foreach ($name in $previousEnvironment.Keys) {
		[Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], "Process")
	}
}
