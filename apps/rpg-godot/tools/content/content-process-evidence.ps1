# Shared strict diagnostic policy for the author and rehearsal consumers.
function Get-ContentProcessDiagnostics([string]$Transcript) {
    $lines = @($Transcript -split "`n" | ForEach-Object { $_.Trim() })
    $warning = 'WARNING: 2 ObjectDB instances were leaked at exit (run with `--verbose` for details).'
    $resourceError = 'ERROR: 1 resources still in use at exit (run with --verbose for details).'
    $formerPairObserved = @($lines | Where-Object { $_ -eq $warning }).Count -eq 1 -and @($lines | Where-Object { $_ -eq $resourceError }).Count -eq 1
    $errors = @($lines | Where-Object { $_ -match 'SCRIPT ERROR:|ERROR:|Parse Error:|Compile Error:' })
    $shutdownWarnings = @($lines | Where-Object { $_ -match '^WARNING:.*ObjectDB.*leaked at exit' })
    $shutdownResourceErrors = @($lines | Where-Object { $_ -match '^ERROR:\s*\d+\s+resources?\s+still in use at exit\b' })
    $unexpected = @($errors + $shutdownWarnings)
    return [pscustomobject]@{
        BaselineShutdownDiagnostic=$formerPairObserved
        FormerShutdownPairObserved=$formerPairObserved
        UnexpectedErrors=$errors
        UnexpectedShutdownWarnings=$shutdownWarnings
        UnexpectedShutdownResourceErrors=$shutdownResourceErrors
        UnexpectedDiagnostics=$unexpected
    }
}

# Every regression case rejects ObjectDB and Resource shutdown leftovers. New
# type-production cases additionally reject all errors; legacy negative cases
# retain their case-specific ERROR handling.
function Test-TypeProductionRuntimeEvidence([string]$CaseName, [string]$Transcript) {
    $diagnostics = Get-ContentProcessDiagnostics $Transcript
    if ($CaseName -notlike 'type-*') {
        return @($diagnostics.UnexpectedShutdownWarnings).Count -eq 0 `
            -and @($diagnostics.UnexpectedShutdownResourceErrors).Count -eq 0
    }
    return @($diagnostics.UnexpectedDiagnostics).Count -eq 0
}

function Assert-TypeProductionRuntimeEvidenceContract {
    $pair = 'WARNING: 2 ObjectDB instances were leaked at exit (run with `--verbose` for details).' + "`n" + 'ERROR: 1 resources still in use at exit (run with --verbose for details).'
    if (!(Test-TypeProductionRuntimeEvidence 'type-stage-composition' 'RESULT passed=1 failed=0') -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "RESULT passed=1 failed=0`n$pair") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "RESULT passed=1 failed=0`nWARNING: 1 ObjectDB instance was leaked at exit (run with ``--verbose`` for details).") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "RESULT passed=1 failed=0`nWARNING: 2 ObjectDB instances were leaked at exit (run with ``--verbose`` for details).") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "RESULT passed=1 failed=0`nERROR: 1 resources still in use at exit (run with --verbose for details).") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "RESULT passed=1 failed=0`nERROR: Tween invalid.") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "$pair`nERROR: Another failure") -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' 'WARNING: 3 ObjectDB instances were leaked at exit (run with `--verbose` for details).') -or
        (Test-TypeProductionRuntimeEvidence 'type-stage-composition' "$pair`nWARNING: 3 ObjectDB instances were leaked at exit (run with ``--verbose`` for details).")) {
        throw 'Type production runtime diagnostics contract failed.'
    }

    $warningOnly = Get-ContentProcessDiagnostics "RESULT passed=1 failed=0`nWARNING: 1 ObjectDB instance was leaked at exit (run with ``--verbose`` for details)."
    $errorWithMarker = Get-ContentProcessDiagnostics "RESULT passed=1 failed=0`nERROR: Tween invalid."
    if (@($warningOnly.UnexpectedDiagnostics).Count -ne 1 -or @($warningOnly.UnexpectedShutdownWarnings).Count -ne 1 -or
        @($errorWithMarker.UnexpectedDiagnostics).Count -ne 1 -or @($errorWithMarker.UnexpectedErrors).Count -ne 1) {
        throw 'Shared runtime diagnostics did not reject warning-only and success-marker-plus-error transcripts.'
    }
    $shutdownPair = "RESULT passed=1 failed=0`n$pair"
    if ((Test-TypeProductionRuntimeEvidence 'frm-story-host' $shutdownPair) -or
        @((Get-ContentProcessDiagnostics $shutdownPair).UnexpectedShutdownResourceErrors).Count -ne 1 -or
        -not (Test-TypeProductionRuntimeEvidence 'frm-story-host' 'ERROR: expected invalid fixture result')) {
        throw 'Legacy runtime diagnostics must reject exit leaks while retaining case-specific expected-error handling.'
    }
}
