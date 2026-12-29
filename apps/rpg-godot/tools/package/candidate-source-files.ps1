function Test-CandidateRuntimeTexture([string]$RelativePath) {
	return $RelativePath.Replace('\', '/') -match '^(entities/player/chara-hero\.png|scenes/hud/heart\.png|assets/runtime/.+\.png)$'
}

function Get-CandidateSourceFiles {
	[CmdletBinding()]
	param(
		[Parameter(Mandatory = $true)]
		[string]$ProjectPath
	)

	$projectRoot = (Resolve-Path -LiteralPath $ProjectPath).Path.TrimEnd('\')
	return @(Get-ChildItem -LiteralPath $projectRoot -File -Recurse -Force | Where-Object {
		$relativePath = $_.FullName.Substring($projectRoot.Length + 1)
		$generatedDirectory = $relativePath -match '(^|[\\/])(\.godot|\.git|\.import)([\\/]|$)'
		$privateCandidateDirectory = $relativePath -match '(^|[\\/])internal_art([\\/]|$)'
		$generatedImport = $relativePath.EndsWith('.import', [StringComparison]::OrdinalIgnoreCase) -and
			-not (Test-CandidateRuntimeTexture $relativePath.Substring(0, $relativePath.Length - '.import'.Length))
		-not $generatedDirectory -and -not $privateCandidateDirectory -and -not $generatedImport
	})
}

function Copy-CandidateRuntimeImportSettings([string]$ProjectPath, [string]$Destination) {
	$source = (Resolve-Path -LiteralPath $ProjectPath).Path.TrimEnd('\')
	foreach ($file in (Get-CandidateSourceFiles -ProjectPath $source)) {
		$relative = $file.FullName.Substring($source.Length + 1)
		if (-not (Test-CandidateRuntimeTexture $relative)) { continue }
		$stream = [IO.File]::OpenRead($file.FullName)
		try {
			$signature = [byte[]]::new(8)
			if ($stream.Read($signature, 0, $signature.Length) -ne $signature.Length -or
				[Convert]::ToHexString($signature) -cne '89504E470D0A1A0A') {
				throw "Runtime texture must be hydrated before Godot import: $relative"
			}
		} finally { $stream.Dispose() }
		$settings = "$($file.FullName).import"
		if (-not (Test-Path -LiteralPath $settings -PathType Leaf)) { throw "Missing runtime import settings: $relative.import" }
		Copy-Item -LiteralPath $settings -Destination (Join-Path $Destination "$relative.import")
	}
}
