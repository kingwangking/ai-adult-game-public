$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "candidate-name-validation.ps1")

$cases = @(
	@{ Name = " G08-LR03-Demo-Candidate "; Expected = "G08-LR03-Demo-Candidate"; Valid = $true },
	@{ Name = "CON"; Expected = $null; Valid = $false },
	@{ Name = "nUl.zip"; Expected = $null; Valid = $false },
	@{ Name = "com1.profile"; Expected = $null; Valid = $false },
	@{ Name = "lPt9"; Expected = $null; Valid = $false },
	@{ Name = "CONSOLE"; Expected = "CONSOLE"; Valid = $true },
	@{ Name = "COM10"; Expected = "COM10"; Valid = $true },
	@{ Name = "bad/name"; Expected = $null; Valid = $false },
	@{ Name = ""; Expected = $null; Valid = $false }
)

$passed = 0
$failed = 0
foreach ($case in $cases) {
	$actual = $null
	$errorText = ""
	try {
		$actual = Get-ValidatedCandidateName -Name $case.Name
	} catch {
		$errorText = $_.Exception.Message
	}
	$casePassed = if ($case.Valid) {
		[string]::IsNullOrEmpty($errorText) -and $actual -ceq $case.Expected
	} else {
		-not [string]::IsNullOrEmpty($errorText)
	}
	if ($casePassed) {
		$passed++
	} else {
		$failed++
		Write-Output "CANDIDATE_NAME_CASE_FAILED name='$($case.Name)' valid=$($case.Valid) actual='$actual' error='$errorText'"
	}
}

Write-Output "CANDIDATE_NAME_RESULT passed=$passed failed=$failed"
if ($failed -gt 0) { exit 1 }
