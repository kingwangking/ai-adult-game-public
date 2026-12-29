function Read-OpeningArtRuntimeProfile {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)][string]$OpeningArtRoot,
		[Parameter(Mandatory=$true)][string]$OpeningArtManifest
	)

	if (-not (Test-Path -LiteralPath $OpeningArtRoot -PathType Container)) {
		throw "Opening art runtime input root is missing: $OpeningArtRoot"
	}
	$OpeningArtRoot = (Resolve-Path -LiteralPath $OpeningArtRoot).Path
	if (-not (Test-Path -LiteralPath $OpeningArtManifest -PathType Leaf)) {
		throw "Opening art runtime whitelist manifest is missing: $OpeningArtManifest"
	}
	$OpeningArtManifest = (Resolve-Path -LiteralPath $OpeningArtManifest).Path
	try {
		$profile = Get-Content -Raw -LiteralPath $OpeningArtManifest | ConvertFrom-Json -ErrorAction Stop
	} catch {
		throw "Opening art runtime whitelist manifest is invalid JSON: $OpeningArtManifest ($($_.Exception.Message))"
	}
	if ([int]$profile.schema_version -ne 1 -or $profile.profile_id -ne "gv001-opening-art-technical-runtime-v1" `
		-or $profile.profile_class -ne "technical-placeholder-runtime" -or @($profile.files).Count -ne 3) {
		throw "Opening art runtime whitelist must declare schema 1, the pinned technical runtime profile, and exactly three files: $OpeningArtManifest"
	}

	$entries = @($profile.files)
	$seenFileNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
	$files = @()
	foreach ($entry in $entries) {
		$fileName = [string]$entry.file_name
		$packageRelativePath = ([string]$entry.package_relative_path).Replace('\', '/')
		if ([string]::IsNullOrWhiteSpace($fileName) -or [IO.Path]::GetFileName($fileName) -ne $fileName `
			-or -not $seenFileNames.Add($fileName) -or -not $packageRelativePath.StartsWith("technical-assets/opening/", [StringComparison]::Ordinal) `
			-or $packageRelativePath -match '(^/|(^|/)\.\.?(/|$)|:)' `
			-or $packageRelativePath.Substring("technical-assets/opening/".Length) -ne $fileName `
			-or [string]$entry.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$entry.bytes -le 0 `
			-or [int]$entry.width -le 0 -or [int]$entry.height -le 0) {
			throw "Opening art runtime whitelist contains an unsafe, duplicate, or incomplete entry: $fileName"
		}
		$sourcePath = Join-Path $OpeningArtRoot $fileName
		if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
			throw "Opening art runtime whitelist input is missing: $sourcePath"
		}
		$sourceFile = Get-Item -LiteralPath $sourcePath
		$sourceSha = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
		if ($sourceFile.Length -ne [long]$entry.bytes -or $sourceSha -ne ([string]$entry.sha256).ToLowerInvariant()) {
			throw "Opening art runtime input hash/size mismatch: $sourcePath expected=$($entry.sha256)/$($entry.bytes) actual=$sourceSha/$($sourceFile.Length)"
		}
		$files += [pscustomobject]@{
			FileName=$fileName
			Role=[string]$entry.role
			PackageRelativePath=$packageRelativePath
			Bytes=[long]$entry.bytes
			Sha256=$sourceSha
			Width=[int]$entry.width
			Height=[int]$entry.height
			SourcePath=$sourcePath
		}
	}
	$actualPngNames = @(Get-ChildItem -LiteralPath $OpeningArtRoot -File -Filter "*.png" | ForEach-Object Name | Sort-Object)
	$expectedPngNames = @($files | ForEach-Object FileName | Sort-Object)
	if (($actualPngNames -join "`n") -cne ($expectedPngNames -join "`n")) {
		throw "Opening art runtime root must contain exactly the three whitelist PNGs. Expected=[$($expectedPngNames -join ', ')] actual=[$($actualPngNames -join ', ')]"
	}

	return [pscustomobject]@{
		Profile=$profile
		ManifestPath=$OpeningArtManifest
		ManifestSha256=(Get-FileHash -LiteralPath $OpeningArtManifest -Algorithm SHA256).Hash.ToLowerInvariant()
		SourceRoot=$OpeningArtRoot
		Files=@($files)
	}
}

function Copy-OpeningArtRuntimeProfile {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)]$RuntimeProfile,
		[Parameter(Mandatory=$true)][string]$DestinationRoot,
		[switch]$PackageLayout
	)

	$DestinationRoot = [IO.Path]::GetFullPath($DestinationRoot)
	New-Item -ItemType Directory -Path $DestinationRoot -Force | Out-Null
	$receipts = @()
	foreach ($entry in @($RuntimeProfile.Files)) {
		$relativePath = if ($PackageLayout) { $entry.PackageRelativePath.Replace('/', '\') } else { $entry.FileName }
		$destination = Join-Path $DestinationRoot $relativePath
		New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
		if (Test-Path -LiteralPath $destination -PathType Leaf) {
			$existingSha = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
			if ($existingSha -ne $entry.Sha256 -or (Get-Item -LiteralPath $destination).Length -ne $entry.Bytes) {
				throw "Opening art runtime destination already contains different bytes: $destination"
			}
		} else {
			Copy-Item -LiteralPath $entry.SourcePath -Destination $destination
		}
		$installedSha = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
		$installedBytes = (Get-Item -LiteralPath $destination).Length
		if ($installedSha -ne $entry.Sha256 -or $installedBytes -ne $entry.Bytes) {
			throw "Opening art runtime copy hash/size mismatch: $destination expected=$($entry.Sha256)/$($entry.Bytes) actual=$installedSha/$installedBytes"
		}
		$receipts += [ordered]@{
			file_name=$entry.FileName
			role=$entry.Role
			destination_relative_path=$relativePath.Replace('\', '/')
			destination_path=$destination
			bytes=$installedBytes
			sha256=$installedSha
			width=$entry.Width
			height=$entry.Height
			profile_class="technical-placeholder-runtime"
		}
	}
	return @($receipts)
}

function Test-OpeningArtRuntimeProfileContract {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory=$true)][string]$OpeningArtManifest,
		[Parameter(Mandatory=$true)][string]$TemporaryRoot
	)

	$temporaryRootFull = (Resolve-Path -LiteralPath $TemporaryRoot).Path.TrimEnd('\', '/')
	$testRoot = [IO.Path]::GetFullPath((Join-Path $temporaryRootFull "opening-art-profile-contract")).TrimEnd('\', '/')
	if ($testRoot -eq $temporaryRootFull -or -not $testRoot.StartsWith($temporaryRootFull + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
		throw "Opening art contract test path escaped its temporary root: $testRoot"
	}
	if (Test-Path -LiteralPath $testRoot) { throw "Opening art contract test path already exists: $testRoot" }
	$sourceRoot = Join-Path $testRoot "source"
	$destinationRoot = Join-Path $testRoot "flat-copy"
	$packageRoot = Join-Path $testRoot "package-copy"
	$testManifest = Join-Path $testRoot "opening-art-runtime-profile.json"
	New-Item -ItemType Directory -Path $sourceRoot, $destinationRoot, $packageRoot -Force | Out-Null
	try {
		$testProfile = Get-Content -Raw -LiteralPath $OpeningArtManifest | ConvertFrom-Json -ErrorAction Stop
		$index = 0
		foreach ($entry in @($testProfile.files)) {
			$bytes = [byte[]]::new(4)
			$bytes[0] = [byte]($index + 1)
			$bytes[1] = [byte]10
			$bytes[2] = [byte]20
			$bytes[3] = [byte]255
			$sourcePath = Join-Path $sourceRoot ([string]$entry.file_name)
			[IO.File]::WriteAllBytes($sourcePath, $bytes)
			$entry.bytes = $bytes.Length
			$entry.sha256 = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
			$index++
		}
		$testProfile | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $testManifest -Encoding UTF8
		$validation = Read-OpeningArtRuntimeProfile -OpeningArtRoot $sourceRoot -OpeningArtManifest $testManifest
		$flatReceipts = @(Copy-OpeningArtRuntimeProfile -RuntimeProfile $validation -DestinationRoot $destinationRoot)
		$packageReceipts = @(Copy-OpeningArtRuntimeProfile -RuntimeProfile $validation -DestinationRoot $packageRoot -PackageLayout)
		if ($flatReceipts.Count -ne 3 -or $packageReceipts.Count -ne 3) {
			throw "Opening art profile positive check did not copy exactly three files to both layouts."
		}
		$corruptPath = Join-Path $sourceRoot ([string]$testProfile.files[0].file_name)
		[IO.File]::WriteAllBytes($corruptPath, [byte[]](90, 91, 92))
		$hashMismatchRejected = $false
		try { Read-OpeningArtRuntimeProfile -OpeningArtRoot $sourceRoot -OpeningArtManifest $testManifest | Out-Null }
		catch { $hashMismatchRejected = $_.Exception.Message.Contains("hash/size mismatch") }
		if (-not $hashMismatchRejected) { throw "Opening art profile negative check accepted a byte-mismatched source input." }
		return [pscustomobject]@{ Passed=$true; FilesCopied=$flatReceipts.Count; PackageFilesCopied=$packageReceipts.Count; HashMismatchRejected=$hashMismatchRejected }
	} finally {
		if (Test-Path -LiteralPath $testRoot -PathType Container) {
			$temporaryRootCheck = (Resolve-Path -LiteralPath $TemporaryRoot).Path.TrimEnd('\', '/')
			$testRootCheck = (Resolve-Path -LiteralPath $testRoot).Path.TrimEnd('\', '/')
			if ($testRootCheck -eq $temporaryRootCheck -or -not $testRootCheck.StartsWith($temporaryRootCheck + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
				throw "Refusing to remove opening art contract directory outside its temporary root: $testRootCheck"
			}
			Remove-Item -LiteralPath $testRootCheck -Recurse -Force
		}
	}
}
