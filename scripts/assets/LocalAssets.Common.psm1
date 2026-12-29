$ErrorActionPreference = 'Stop'

function Assert-AssetName([string]$Name) {
    if (!$Name -or $Name.Length -gt 150 -or $Name -match '[<>:"/\\|?*\x00-\x1f]' -or
        $Name -match '[. ]$|^\s' -or $Name -match '^(CON|PRN|AUX|NUL|COM[0-9¹²³]|LPT[0-9¹²³]|CONIN\$|CONOUT\$)(\.|$)') {
        throw "Unsafe asset name: $Name"
    }
}

function Get-SafeAssetPath([string]$Path, [string]$Within) {
    if ($Path -notmatch '^[A-Za-z]:[/\\]') { throw "Expected an absolute local-drive path: $Path" }
    foreach ($component in ($Path.Substring(3) -split '[/\\]')) {
        if ($component) { Assert-AssetName $component }
    }
    $full = [IO.Path]::GetFullPath($Path)
    if ($Within) {
        $root = [IO.Path]::GetFullPath($Within).TrimEnd('\','/')
        if (!$full.StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase)) { throw "Path outside approved root: $full" }
    }
    for ($ancestor = $full; $ancestor; $ancestor = [IO.Path]::GetDirectoryName($ancestor)) {
        try { $attributes = [IO.File]::GetAttributes($ancestor) }
        catch [IO.FileNotFoundException] { continue }
        catch [IO.DirectoryNotFoundException] { continue }
        if ($attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Reparse points are prohibited in asset paths: $ancestor"
        }
    }
    return $full
}

function New-AssetEvidence([string]$Path) {
    $full = Get-SafeAssetPath $Path
    New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($full)) -Force | Out-Null
    New-Item -ItemType Directory -Path $full -ErrorAction Stop | Out-Null
    return $full
}

function Write-AssetJson([string]$Path, $Data) {
    $json = $Data | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($Path, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
}

function Get-AssetHash([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try { return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream)).ToLowerInvariant() }
    finally { $stream.Dispose() }
}

function Assert-AssetBytes([string]$Path, [string]$Sha256, [long]$Bytes) {
    $file = [IO.FileInfo]::new($Path)
    if (!$file.Exists) { throw "Asset file does not exist: $Path" }
    if ($file.Length -ne $Bytes -or (Get-AssetHash $Path) -ne $Sha256) {
        throw "Byte length or SHA-256 mismatch: $Path"
    }
}

function Copy-VerifiedAsset([string]$Source, [string]$Destination, [string]$Sha256, [long]$Bytes) {
    [IO.File]::Copy($Source, $Destination, $false)
    Assert-AssetBytes $Destination $Sha256 $Bytes
}

function Invoke-AssetGit([string]$Repository, [string[]]$Arguments) {
    $output = & git -C $Repository -c core.longpaths=true @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Git operation failed ($LASTEXITCODE): $($Arguments -join ' ')$([Environment]::NewLine)$($output -join [Environment]::NewLine)"
    }
    return $output
}

function Get-AssetLfsPointers([string]$Repository, [string]$Ref) {
    $commit = [string](Invoke-AssetGit $Repository @('rev-parse','--verify','--end-of-options',"$Ref^{commit}"))
    foreach ($line in (Invoke-AssetGit $Repository @('-c','core.quotepath=false','lfs','ls-files','--long',$commit))) {
        if ($line -notmatch '^([a-f0-9]{64}) [*-] (.+)$') { throw "Unexpected LFS path record: $line" }
        $oid = $Matches[1]
        $path = $Matches[2]
        $null = Get-SafeAssetPath (Join-Path $Repository $path) $Repository
        $pointer = @(Invoke-AssetGit $Repository @('show',"${commit}:$path"))
        if ($pointer.Count -ne 3 -or $pointer[0] -cne 'version https://git-lfs.github.com/spec/v1' -or
            $pointer[1] -cne "oid sha256:$oid" -or $pointer[2] -notmatch '^size ([1-9][0-9]*)$') {
            throw "Unsupported or inconsistent LFS pointer: $path"
        }
        [pscustomobject]@{path=$path; oid=$oid; bytes=[long]$Matches[1]}
    }
}

function Get-AssetLfsObjectPath([string]$Objects, [string]$Oid) {
    if ($Oid -cnotmatch '^[a-f0-9]{64}$') { throw 'Invalid LFS object identity' }
    Get-SafeAssetPath (Join-Path $Objects "$($Oid.Substring(0,2))/$($Oid.Substring(2,2))/$Oid") $Objects
}

function Assert-AssetLfsStore([string]$Store) {
    $marker = Get-SafeAssetPath (Join-Path $Store 'local-assets-store.json') $Store
    $record = Get-Content -LiteralPath $marker -Raw | ConvertFrom-Json
    if ($record.schema -ne 1 -or $record.kind -cne 'local-asset-lfs-store' -or
        (Invoke-AssetGit $Store @('rev-parse','--is-bare-repository')) -cne 'true') {
        throw "Unrecognized local LFS store: $Store"
    }
}

function Assert-AssetLfsTrackedConfig([string]$Repository, [string[]]$ConfigSource, [string[]]$Endpoints) {
    $entries = @(Invoke-AssetGit $Repository (@('config','--no-includes') + $ConfigSource + @('--name-only','--list')))
    if (@($entries | Where-Object { $_ -cnotin 'lfs.url','lfs.pushurl' }).Count) {
        throw 'Unrecognized .lfsconfig key'
    }
    $allowed = $Endpoints + 'file:///PRIVATE_LOCAL_PATH
    foreach ($key in ($entries | Sort-Object -Unique)) {
        $values = @(Invoke-AssetGit $Repository (@('config','--no-includes') + $ConfigSource + @('--get-all',$key)))
        if ($values.Count -ne 1 -or $values[0] -cnotin $allowed) {
            throw "Unapproved tracked LFS endpoint: $key"
        }
    }
}

Export-ModuleMember -Function Assert-AssetName,Get-SafeAssetPath,New-AssetEvidence,Write-AssetJson,Get-AssetHash,Assert-AssetBytes,Copy-VerifiedAsset,Invoke-AssetGit,Get-AssetLfsPointers,Get-AssetLfsObjectPath,Assert-AssetLfsStore,Assert-AssetLfsTrackedConfig
