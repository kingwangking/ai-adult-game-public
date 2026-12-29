$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "windows-export-log-gate.ps1")

$passed = 0
$failed = 0
function Assert-GateCase([string]$Name, [bool]$ExpectedPass, [int]$ExitCode, [string]$Stdout, [string]$Stderr) {
	$result = Test-WindowsExportLogGate -ExitCode $ExitCode -StdoutText $Stdout -StderrText $Stderr
	$actualPass = $result.status -eq "PASS"
	if ($actualPass -ne $ExpectedPass) {
		$script:failed++
		throw "Export log gate case '$Name' mismatch: expected=$ExpectedPass actual=$($result.status)"
	}
	$script:passed++
	return $result
}

$clean = Assert-GateCase "clean-export" $true 0 "Export complete" ""
if (@($clean.baseline_diagnostics).Count -ne 0) { throw "Clean export was incorrectly attributed a known baseline diagnostic." }

$knownWarning = 'WARNING: 2 ObjectDB instances were leaked at exit (run with `--verbose` for details).'
$knownError = "ERROR: 1 resources still in use at exit (run with --verbose for details)."
$baseline = Assert-GateCase "former-shutdown-whitelist-rejected" $false 0 "Export complete`n$knownWarning`n$knownError" ""
if (@($baseline.unexpected_error_lines).Count -ne 1 -or @($baseline.unexpected_shutdown_warnings).Count -ne 1 -or @($baseline.baseline_diagnostics).Count -ne 0) { throw "Former shutdown whitelist was not rejected as an error and warning." }

$singleWarning = Assert-GateCase "single-objectdb-warning-only" $false 0 "Export complete`nWARNING: 1 ObjectDB instance was leaked at exit (run with ``--verbose`` for details)." ""
if (@($singleWarning.unexpected_shutdown_warnings).Count -ne 1) { throw "Single ObjectDB warning was not rejected." }

$dotnetError = "ERROR: Export .NET Project: This project contains C# files but no solution file was found."
$dotnet = Assert-GateCase "dotnet-error-with-zero-exit" $false 0 "Export complete`n$knownWarning`n$knownError`n$dotnetError" ""
if (@($dotnet.unexpected_error_lines).Count -ne 2 -or @($dotnet.baseline_diagnostics).Count -ne 0) { throw "Zero-exit .NET export errors were not rejected as unexpected." }

$missingPair = Assert-GateCase "baseline-error-without-warning" $false 0 "Export complete`n$knownError" ""
if (@($missingPair.unexpected_error_lines).Count -ne 1) { throw "Unpaired shutdown resource error was not rejected." }

$warningOnlyGrowth = Assert-GateCase "objectdb-warning-only-growth" $false 0 "Export complete`nWARNING: 3 ObjectDB instances were leaked at exit (run with ``--verbose`` for details)." ""
if (@($warningOnlyGrowth.unexpected_shutdown_warnings).Count -ne 1 -or @($warningOnlyGrowth.unexpected_error_lines).Count -ne 0) {
	throw "Unpaired ObjectDB warning growth was not recorded as an unexpected shutdown warning."
}

$increasedLeak = Assert-GateCase "increased-shutdown-leak-count" $false 0 "Export complete`n$knownWarning`nERROR: 2 resources still in use at exit (run with --verbose for details)." ""
if (@($increasedLeak.baseline_diagnostics).Count -ne 0) { throw "Increased shutdown resource count was incorrectly accepted." }

$parseFailure = Assert-GateCase "parser-failure" $false 0 "Export complete`nParse Error: invalid GDScript" ""
if (@($parseFailure.parser_or_resource_failure_lines).Count -ne 1) { throw "Parser failure was not recorded." }

$badExit = Assert-GateCase "nonzero-exit" $false 17 "Export complete" ""
if ($badExit.exit_code -ne 17) { throw "Nonzero export exit was not recorded." }

Write-Output "WINDOWS_EXPORT_LOG_GATE_SELFTEST_RESULT status=PASS passed=$passed failed=$failed zero_exit_dotnet_rejected former_shutdown_pair_rejected single_objectdb_warning_rejected increased_leak_rejected parser_failure_rejected"
