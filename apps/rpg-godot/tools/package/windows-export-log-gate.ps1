function Test-WindowsExportLogGate {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory = $true)][int]$ExitCode,
		[string]$StdoutText = "",
		[string]$StderrText = ""
	)

	$combined = "$StdoutText`n$StderrText"
	$lines = @($combined -split "`r?`n")
	$errorLines = @($lines | Where-Object { $_ -match '^\s*ERROR:' } | ForEach-Object { $_.Trim() })
	$warningLines = @($lines | Where-Object { $_ -match '^\s*WARNING:' } | ForEach-Object { $_.Trim() })
	$failureLines = @($lines | Where-Object {
		$_ -match '(?i)(SCRIPT ERROR:|Parse Error:\s|Parser Error:|Failed to load script|Failed to compile|Compile Error:|ERROR: Failed loading resource)'
	} | ForEach-Object { $_.Trim() })

	$objectDbLeakWarnings = @($warningLines | Where-Object { $_ -match 'ObjectDB.*leaked at exit' })
	$unexpectedErrorLines = @($errorLines)
	$unexpectedShutdownWarnings = @($objectDbLeakWarnings)
	$baselineDiagnostics = @()
	$status = if ($ExitCode -eq 0 -and $failureLines.Count -eq 0 -and $unexpectedErrorLines.Count -eq 0 -and $unexpectedShutdownWarnings.Count -eq 0) { "PASS" } else { "FAIL" }

	[pscustomobject]@{
		status = $status
		exit_code = $ExitCode
		error_lines = $errorLines
		warning_lines = $warningLines
		unexpected_error_lines = $unexpectedErrorLines
		unexpected_shutdown_warnings = $unexpectedShutdownWarnings
		parser_or_resource_failure_lines = $failureLines
		baseline_diagnostics = $baselineDiagnostics
	}
}
