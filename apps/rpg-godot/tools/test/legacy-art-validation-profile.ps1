function Read-LegacyArtValidationProfile {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)][string]$LegacyArtRoot,
		[Parameter(Mandatory=$true)][string]$LegacyArtManifest
	)

	if (-not (Test-Path -LiteralPath $LegacyArtRoot -PathType Container)) {
		throw "Legacy validation art source root is missing: $LegacyArtRoot"
	}
	$LegacyArtRoot = (Resolve-Path -LiteralPath $LegacyArtRoot).Path
	if (-not (Test-Path -LiteralPath $LegacyArtManifest -PathType Leaf)) {
		throw "Legacy validation art whitelist manifest is missing: $LegacyArtManifest"
	}
	$LegacyArtManifest = (Resolve-Path -LiteralPath $LegacyArtManifest).Path
	try {
		$profile = Get-Content -Raw -LiteralPath $LegacyArtManifest | ConvertFrom-Json -ErrorAction Stop
	} catch {
		throw "Legacy validation art whitelist manifest is invalid JSON: $LegacyArtManifest ($($_.Exception.Message))"
	}
	if ([int]$profile.schema_version -ne 1 -or $profile.profile_id -ne "legacy-private-stage-validation-v1" `
		-or $profile.profile_class -ne "validation-only" -or @($profile.files).Count -ne 8) {
		throw "Legacy validation art whitelist must declare schema 1, the pinned validation-only profile, and exactly eight files: $LegacyArtManifest"
	}
	if ([string]$profile.source_archive.sha256 -notmatch '^[a-fA-F0-9]{64}$' `
		-or [string]$profile.source_commit -notmatch '^[a-fA-F0-9]{40}$') {
		throw "Legacy validation art provenance is incomplete: $LegacyArtManifest"
	}

	$seenProjectPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
	$files = @()
	foreach ($entry in @($profile.files)) {
		$projectRelativePath = ([string]$entry.project_relative_path).Replace('\', '/')
		$archiveRelativePath = ([string]$entry.archive_relative_path).Replace('\', '/')
		if (-not $projectRelativePath.StartsWith("internal_art/", [StringComparison]::Ordinal) `
			-or -not $archiveRelativePath.StartsWith("internal_art/", [StringComparison]::Ordinal) `
			-or $projectRelativePath -ne $archiveRelativePath `
			-or $projectRelativePath -match '(^/|(^|/)\.\.?(/|$)|:)' `
			-or $archiveRelativePath -match '(^/|(^|/)\.\.?(/|$)|:)' `
			-or -not $seenProjectPaths.Add($projectRelativePath) `
			-or [string]$entry.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$entry.bytes -le 0) {
			throw "Legacy validation art whitelist contains an unsafe, duplicate, or incomplete entry: $projectRelativePath"
		}
		$sourceRelativePath = $archiveRelativePath.Substring("internal_art/".Length).Replace('/', '\')
		$sourcePath = Join-Path $LegacyArtRoot $sourceRelativePath
		if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
			throw "Legacy validation art whitelist input is missing: $sourcePath"
		}
		$sourceFile = Get-Item -LiteralPath $sourcePath
		$sourceSha = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
		if ($sourceFile.Length -ne [long]$entry.bytes -or $sourceSha -ne ([string]$entry.sha256).ToLowerInvariant()) {
			throw "Legacy validation art input hash/size mismatch: $sourcePath expected=$($entry.sha256)/$($entry.bytes) actual=$sourceSha/$($sourceFile.Length)"
		}
		$files += [pscustomobject]@{
			ProjectRelativePath=$projectRelativePath
			ArchiveRelativePath=$archiveRelativePath
			Bytes=[long]$entry.bytes
			Sha256=$sourceSha
			SourcePath=$sourcePath
		}
	}

	$archivePath = [string]$profile.source_archive.path
	$archiveExists = -not [string]::IsNullOrWhiteSpace($archivePath) -and (Test-Path -LiteralPath $archivePath -PathType Leaf)
	$archiveVerified = $false
	if ($archiveExists) {
		$actualArchiveSha = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
		$expectedArchiveSha = ([string]$profile.source_archive.sha256).ToLowerInvariant()
		if ($actualArchiveSha -ne $expectedArchiveSha) {
			throw "Legacy validation art source archive hash mismatch: $archivePath expected=$expectedArchiveSha actual=$actualArchiveSha"
		}
		$archiveVerified = $true
	}

	return [pscustomobject]@{
		Profile=$profile
		ManifestPath=$LegacyArtManifest
		ManifestSha256=(Get-FileHash -LiteralPath $LegacyArtManifest -Algorithm SHA256).Hash.ToLowerInvariant()
		SourceRoot=$LegacyArtRoot
		SourceCommit=([string]$profile.source_commit).ToLowerInvariant()
		SourceArchivePath=$archivePath
		SourceArchiveSha256=([string]$profile.source_archive.sha256).ToLowerInvariant()
		SourceArchiveExists=[bool]$archiveExists
		SourceArchiveVerified=[bool]$archiveVerified
		Files=@($files)
	}
}

function Install-LegacyArtValidationProfile {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)]$ValidationProfile,
		[Parameter(Mandatory=$true)][string]$ProjectPath
	)

	$projectRoot = (Resolve-Path -LiteralPath $ProjectPath).Path
	$receipts = @()
	foreach ($entry in @($ValidationProfile.Files)) {
		$destination = Join-Path $projectRoot $entry.ProjectRelativePath.Replace('/', '\')
		$destinationParent = Split-Path -Parent $destination
		New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
		if (Test-Path -LiteralPath $destination -PathType Leaf) {
			$existingSha = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
			if ($existingSha -ne $entry.Sha256 -or (Get-Item -LiteralPath $destination).Length -ne $entry.Bytes) {
				throw "Legacy validation art destination already contains different bytes: $destination"
			}
		} else {
			Copy-Item -LiteralPath $entry.SourcePath -Destination $destination
		}
		$installedSha = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
		$installedBytes = (Get-Item -LiteralPath $destination).Length
		if ($installedSha -ne $entry.Sha256 -or $installedBytes -ne $entry.Bytes) {
			throw "Legacy validation art installation hash/size mismatch: $destination expected=$($entry.Sha256)/$($entry.Bytes) actual=$installedSha/$installedBytes"
		}
		$receipts += [ordered]@{
			project_relative_path=$entry.ProjectRelativePath
			archive_relative_path=$entry.ArchiveRelativePath
			source_path=$entry.SourcePath
			destination_path=$destination
			bytes=$installedBytes
			sha256=$installedSha
			copied_to_frozen_project=$true
			profile_class="validation-only"
		}
	}
	return @($receipts)
}

function Copy-LegacyArtValidationManifest {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)]$ValidationProfile,
		[Parameter(Mandatory=$true)][string]$DestinationPath
	)

	$sourcePath = (Resolve-Path -LiteralPath $ValidationProfile.ManifestPath).Path
	$expectedSha = ([string]$ValidationProfile.ManifestSha256).ToLowerInvariant()
	$sourceSha = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($sourceSha -ne $expectedSha) {
		throw "Selected legacy validation profile changed after preflight: $sourcePath expected=$expectedSha actual=$sourceSha"
	}
	$DestinationPath = [IO.Path]::GetFullPath($DestinationPath)
	if (Test-Path -LiteralPath $DestinationPath) {
		throw "Frozen legacy validation manifest destination already exists: $DestinationPath"
	}
	New-Item -ItemType Directory -Path (Split-Path -Parent $DestinationPath) -Force | Out-Null
	Copy-Item -LiteralPath $sourcePath -Destination $DestinationPath
	$destinationSha = (Get-FileHash -LiteralPath $DestinationPath -Algorithm SHA256).Hash.ToLowerInvariant()
	if ($destinationSha -ne $expectedSha) {
		throw "Frozen legacy validation profile hash mismatch: $DestinationPath expected=$expectedSha actual=$destinationSha"
	}
	return [pscustomobject]@{
		Path=$DestinationPath
		Sha256=$destinationSha
		ProfileId=$ValidationProfile.Profile.profile_id
		SourceCommit=$ValidationProfile.SourceCommit
		SourcePath=$sourcePath
	}
}

function Test-LegacyArtValidationProfileContract {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)][string]$LegacyArtManifest,
		[Parameter(Mandatory=$true)][string]$TemporaryRoot
	)

	$temporaryRootFull = (Resolve-Path -LiteralPath $TemporaryRoot).Path.TrimEnd('\', '/')
	$testRoot = [IO.Path]::GetFullPath((Join-Path $temporaryRootFull "legacy-art-profile-contract")).TrimEnd('\', '/')
	if ($testRoot -eq $temporaryRootFull -or -not $testRoot.StartsWith($temporaryRootFull + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
		throw "Legacy art contract test path escaped its temporary root: $testRoot"
	}
	if (Test-Path -LiteralPath $testRoot) { throw "Legacy art contract test path already exists: $testRoot" }
	$sourceRoot = Join-Path $testRoot "source/internal_art"
	$destinationProject = Join-Path $testRoot "destination/apps/rpg-godot"
	$testManifest = Join-Path $testRoot "legacy-art-validation-profile.json"
	New-Item -ItemType Directory -Path $sourceRoot -Force | Out-Null
	New-Item -ItemType Directory -Path $destinationProject -Force | Out-Null
	try {
		$testProfile = Get-Content -Raw -LiteralPath $LegacyArtManifest | ConvertFrom-Json -ErrorAction Stop
		for ($index = 0; $index -lt @($testProfile.files).Count; $index++) {
			$entry = $testProfile.files[$index]
			$relative = ([string]$entry.archive_relative_path).Substring("internal_art/".Length).Replace('/', '\')
			$sourcePath = Join-Path $sourceRoot $relative
			New-Item -ItemType Directory -Path (Split-Path -Parent $sourcePath) -Force | Out-Null
			$bytes = [byte[]]::new(4)
			$bytes[0] = [byte]($index + 1)
			$bytes[1] = [byte]10
			$bytes[2] = [byte]20
			$bytes[3] = [byte]255
			[IO.File]::WriteAllBytes($sourcePath, $bytes)
			$entry.bytes = $bytes.Length
			$entry.sha256 = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
		}
		$testProfile.source_archive.path = Join-Path $testRoot "archive-not-present.zip"
		$testProfile.source_commit = "a" * 40
		$testProfile | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $testManifest -Encoding UTF8

		$validation = Read-LegacyArtValidationProfile -LegacyArtRoot $sourceRoot -LegacyArtManifest $testManifest
		if ($validation.Files.Count -ne 8 -or $validation.SourceArchiveExists -or $validation.SourceArchiveVerified) {
			throw "Legacy art contract positive check did not preserve eight inputs and optional archive provenance."
		}
		$receipts = @(Install-LegacyArtValidationProfile -ValidationProfile $validation -ProjectPath $destinationProject)
		if ($receipts.Count -ne 8 -or @($receipts | Where-Object { -not $_.copied_to_frozen_project }).Count -ne 0) {
			throw "Legacy art contract positive check did not install exactly eight validation-only files."
		}
		$frozenManifestPath = Join-Path $testRoot "validation-inputs/legacy-art-validation-profile.json"
		$frozenManifestReceipt = Copy-LegacyArtValidationManifest -ValidationProfile $validation -DestinationPath $frozenManifestPath
		$consumedOverride = Read-LegacyArtValidationProfile -LegacyArtRoot $sourceRoot -LegacyArtManifest $frozenManifestReceipt.Path
		if ($frozenManifestReceipt.Sha256 -ne $validation.ManifestSha256 -or $consumedOverride.ManifestSha256 -ne $validation.ManifestSha256 `
			-or $consumedOverride.SourceCommit -ne ("a" * 40) -or $consumedOverride.Files.Count -ne 8) {
			throw "Legacy art manifest freeze/consumer contract did not preserve the selected eight-file override profile."
		}

		$corruptEntry = $testProfile.files[0]
		$corruptRelative = ([string]$corruptEntry.archive_relative_path).Substring("internal_art/".Length).Replace('/', '\')
		$corruptSource = Join-Path $sourceRoot $corruptRelative
		[IO.File]::WriteAllBytes($corruptSource, [byte[]](99, 100, 101))
		$hashMismatchRejected = $false
		try {
			Read-LegacyArtValidationProfile -LegacyArtRoot $sourceRoot -LegacyArtManifest $testManifest | Out-Null
		} catch {
			$hashMismatchRejected = $_.Exception.Message.Contains("hash/size mismatch")
		}
		if (-not $hashMismatchRejected) { throw "Legacy art contract negative check accepted a byte-mismatched whitelist input." }
		return [pscustomobject]@{ Passed=$true; FilesInstalled=$receipts.Count; HashMismatchRejected=$hashMismatchRejected; MissingArchiveAllowed=$true; OverrideManifestFrozenAndConsumed=$true }
	} finally {
		if (Test-Path -LiteralPath $testRoot -PathType Container) {
			$temporaryRootCheck = (Resolve-Path -LiteralPath $TemporaryRoot).Path.TrimEnd('\', '/')
			$testRootCheck = (Resolve-Path -LiteralPath $testRoot).Path.TrimEnd('\', '/')
			if ($testRootCheck -eq $temporaryRootCheck -or -not $testRootCheck.StartsWith($temporaryRootCheck + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
				throw "Refusing to remove legacy art contract directory outside its temporary root: $testRootCheck"
			}
			Remove-Item -LiteralPath $testRootCheck -Recurse -Force
		}
	}
}
