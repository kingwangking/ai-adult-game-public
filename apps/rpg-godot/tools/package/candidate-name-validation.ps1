function Get-ValidatedCandidateName {
	[CmdletBinding()]
	param(
		[AllowNull()]
		[string]$Name
	)

	$candidate = if ($null -eq $Name) { "" } else { $Name.Trim() }
	if ($candidate -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$') {
		throw "CandidateName must be a 1–80 character safe file stem: $candidate"
	}
	if ($candidate -match '(?i)^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)') {
		throw "CandidateName cannot use a Windows reserved device stem: $candidate"
	}
	return $candidate
}
