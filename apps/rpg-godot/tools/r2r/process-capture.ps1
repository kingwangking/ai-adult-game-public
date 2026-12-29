<#
.SYNOPSIS
Runs a child process and captures its output, timeout, and exit status.

.DESCRIPTION
Dot-source this file from an existing build or regression script, then call
Invoke-R2RLoggedProcess. The caller remains responsible for interpreting the
exit code and deciding whether a test or build passed.

.EXAMPLE
 . .\process-capture.ps1
 $result = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--version') `
   -StdoutPath $stdout -StderrPath $stderr -TimeoutSeconds 15
#>

function ConvertTo-R2RProcessArgument {
	[CmdletBinding()]
	param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Value)

	$quote = [char]34
	$backslash = [char]92
	if ($Value.Length -gt 0 -and $Value -notmatch '[\s"]') { return $Value }

	$builder = [Text.StringBuilder]::new()
	[void]$builder.Append($quote)
	$backslashCount = 0
	foreach ($character in $Value.ToCharArray()) {
		if ($character -eq $backslash) {
			$backslashCount++
			continue
		}
		if ($character -eq $quote) {
			[void]$builder.Append(([string]$backslash * (2 * $backslashCount + 1)))
			[void]$builder.Append($quote)
			$backslashCount = 0
			continue
		}
		if ($backslashCount -gt 0) {
			[void]$builder.Append(([string]$backslash * $backslashCount))
			$backslashCount = 0
		}
		[void]$builder.Append($character)
	}
	if ($backslashCount -gt 0) {
		[void]$builder.Append(([string]$backslash * (2 * $backslashCount)))
	}
	[void]$builder.Append($quote)
	return $builder.ToString()
}


function Invoke-R2RLoggedProcess {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory = $true)][string]$FilePath,
		[Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Arguments,
		[Parameter(Mandatory = $true)][string]$StdoutPath,
		[Parameter(Mandatory = $true)][string]$StderrPath,
		[string]$WorkingDirectory,
		[string]$CancellationFile,
		[ValidateRange(0, 86400)][int]$TimeoutSeconds = 0
	)

	if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
		throw "Process executable not found: $FilePath"
	}
	$FilePath = (Resolve-Path -LiteralPath $FilePath).Path
	if (-not [string]::IsNullOrWhiteSpace($WorkingDirectory)) {
		if (-not (Test-Path -LiteralPath $WorkingDirectory -PathType Container)) {
			throw "Process working directory not found: $WorkingDirectory"
		}
		$WorkingDirectory = (Resolve-Path -LiteralPath $WorkingDirectory).Path
	}
	foreach ($logPath in @($StdoutPath, $StderrPath)) {
		$logDirectory = Split-Path -Parent $logPath
		if (-not [string]::IsNullOrWhiteSpace($logDirectory) -and -not (Test-Path -LiteralPath $logDirectory -PathType Container)) {
			New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
		}
	}

	$startInfo = [System.Diagnostics.ProcessStartInfo]::new()
	$startInfo.FileName = $FilePath
	$startInfo.UseShellExecute = $false
	$startInfo.CreateNoWindow = $true
	$startInfo.RedirectStandardOutput = $true
	$startInfo.RedirectStandardError = $true
	$startInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8
	$startInfo.StandardErrorEncoding = [System.Text.Encoding]::UTF8
	if (-not [string]::IsNullOrWhiteSpace($WorkingDirectory)) {
		$startInfo.WorkingDirectory = $WorkingDirectory
	}

	$argumentListProperty = $startInfo.GetType().GetProperty("ArgumentList")
	if ($null -ne $argumentListProperty) {
		$argumentList = $argumentListProperty.GetValue($startInfo)
		foreach ($argument in $Arguments) { [void]$argumentList.Add([string]$argument) }
	} else {
		$startInfo.Arguments = (($Arguments | ForEach-Object { ConvertTo-R2RProcessArgument ([string]$_) }) -join " ")
	}

	$process = [System.Diagnostics.Process]::new()
	$process.StartInfo = $startInfo
	$finished = $false
	$timedOut = $false
	$exitCode = $null
	$exitCodeCaptured = $false
	$stdout = ""
	$stderr = ""
	$stdoutTask = $null
	$stderrTask = $null
	try {
		try {
			if (-not $process.Start()) { throw "Process.Start returned false for '$FilePath'." }
		} catch {
			$stderr = "PROCESS START ERROR: $($_.Exception.Message)"
			[System.IO.File]::WriteAllText($StdoutPath, $stdout, [System.Text.Encoding]::UTF8)
			[System.IO.File]::WriteAllText($StderrPath, $stderr, [System.Text.Encoding]::UTF8)
			return [pscustomobject]@{
				Finished = $false; TimedOut = $false; ExitCode = $null; ExitCodeCaptured = $false
				Stdout = $stdout; Stderr = $stderr; StdoutPath = $StdoutPath; StderrPath = $StderrPath
			}
		}

		$stdoutTask = $process.StandardOutput.ReadToEndAsync()
		$stderrTask = $process.StandardError.ReadToEndAsync()
		$cancelled = $false
		if ($CancellationFile) {
			$clock = [Diagnostics.Stopwatch]::StartNew()
			while (!($finished = $process.WaitForExit(100))) {
				if (Test-Path -LiteralPath $CancellationFile) { $cancelled = $true; break }
				if ($TimeoutSeconds -gt 0 -and $clock.Elapsed.TotalSeconds -ge $TimeoutSeconds) { break }
			}
		} elseif ($TimeoutSeconds -gt 0) {
			$finished = $process.WaitForExit($TimeoutSeconds * 1000)
		} else {
			$process.WaitForExit()
			$finished = $true
		}
		if (-not $finished) {
			$timedOut = !$cancelled
			try {
				$process.Kill($true)
			} catch {
				if (-not $process.HasExited) { $process.Kill() }
			}
			$process.WaitForExit()
		}
		$stdout = $stdoutTask.GetAwaiter().GetResult()
		$stderr = $stderrTask.GetAwaiter().GetResult()
		if ($finished) {
			try {
				$exitCode = [int]$process.ExitCode
				$exitCodeCaptured = $true
			} catch {
				$stderr += "`nEXIT CODE CAPTURE ERROR: $($_.Exception.Message)"
			}
		}
		[System.IO.File]::WriteAllText($StdoutPath, $stdout, [System.Text.Encoding]::UTF8)
		[System.IO.File]::WriteAllText($StderrPath, $stderr, [System.Text.Encoding]::UTF8)
		return [pscustomobject]@{
			Finished = $finished; TimedOut = $timedOut; Cancelled = $cancelled; ExitCode = $exitCode; ExitCodeCaptured = $exitCodeCaptured
			Stdout = $stdout; Stderr = $stderr; StdoutPath = $StdoutPath; StderrPath = $StderrPath
		}
	} finally {
		$process.Dispose()
	}
}
