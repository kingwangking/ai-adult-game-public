[CmdletBinding(DefaultParameterSetName='Operation')]
param(
    [Parameter(Mandatory,ParameterSetName='Operation')][ValidateSet('Inspect','Receive','Share')][string]$Action,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$RepositoryRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$AssetRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$EvidenceRoot,
    [Parameter(ParameterSetName='Operation')][string]$DeliveryFile,
    [Parameter(Mandatory,ParameterSetName='SelfTest')][switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'LocalAssets.Common.psm1') -Force

function Assert-AssetFormat([string]$Path, $Entry) {
    $extension = [IO.Path]::GetExtension($Entry.filename).ToLowerInvariant()
    $stream = [IO.File]::OpenRead($Path)
    try {
        $header = [byte[]]::new(24)
        $count = $stream.Read($header, 0, $header.Length)
    } finally { $stream.Dispose() }
    $hex = [Convert]::ToHexString($header)
    $valid = switch ($extension) {
        '.png'  { $count -eq 24 -and $hex.StartsWith('89504E470D0A1A0A0000000D49484452') }
        { $_ -in '.jpg','.jpeg' } { $count -ge 3 -and $hex.StartsWith('FFD8FF') }
        '.webp' { $count -ge 12 -and $hex.StartsWith('52494646') -and $hex.Substring(16,8) -eq '57454250' }
        '.wav'  { $count -ge 12 -and $hex.StartsWith('52494646') -and $hex.Substring(16,8) -eq '57415645' }
        '.ogg'  { $count -ge 4 -and $hex.StartsWith('4F676753') }
        '.mp4'  { $count -ge 12 -and $hex.Substring(8,8) -eq '66747970' }
        '.psd'  { $count -ge 6 -and $hex.StartsWith('384250530001') }
        '.ttf'  { $count -ge 4 -and $hex.StartsWith('00010000') }
        '.otf'  { $count -ge 4 -and $hex.StartsWith('4F54544F') }
        default { throw "Unsupported asset format requires explicit inspection: $extension" }
    }
    if (!$valid -or ".$($Entry.spec.format)" -ne $extension) { throw "File format differs from delivery: $($Entry.filename)" }
    if ($extension -eq '.png') {
        $width = [Convert]::ToUInt32($hex.Substring(32,8),16)
        $height = [Convert]::ToUInt32($hex.Substring(40,8),16)
        if ($width -eq 0 -or $height -eq 0 -or $width -ne $Entry.spec.width -or $height -ne $Entry.spec.height) {
            throw "PNG dimensions differ from delivery: $($Entry.filename)"
        }
    }
}

function Assert-Delivery($Delivery) {
    foreach ($key in 'asset_id','version','batch','source','source_id','task','handoff','owner_scope','license','age_use','approval','kind') {
        if ($Delivery[$key] -isnot [string] -or [string]::IsNullOrWhiteSpace($Delivery[$key])) {
            throw "Delivery requires $key"
        }
    }
    foreach ($name in $Delivery.asset_id,$Delivery.version,$Delivery.batch) {
        Assert-AssetName $name
        if ($name.StartsWith('.partial-', [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Reserved delivery name: .partial- is reserved for unfinished staging'
        }
    }
    if ($Delivery.source -cnotin 'web-art','dot' -or $Delivery.kind -cnotin 'original','processed') {
        throw 'Unknown delivery lane or kind'
    }
    if ($Delivery.approval -cnotin 'technical','research','approved') { throw 'HOLD: delivery lacks a recognized approval scope' }
    if (!$Delivery.Contains('derived_from') -or !$Delivery.files -or $Delivery.files -isnot [array]) {
        throw 'Delivery requires derived_from and a nonempty file array'
    }
    $names = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($entry in $Delivery.files) {
        Assert-AssetName $entry.filename
        if (!$names.Add($entry.filename) -or $entry.filename -ieq 'delivery.json') { throw 'Duplicate or reserved filename' }
        if ($entry.sha256 -notmatch '^[0-9a-fA-F]{64}$' -or $entry.bytes -isnot [ValueType] -or
            $entry.bytes -le 0 -or $entry.bytes -ne [long]$entry.bytes -or !$entry.spec.format) {
            throw "Incomplete byte or format contract for $($entry.filename)"
        }
    }
}

function Assert-CompleteVersion([string]$Path, $Delivery) {
    $receipt = Get-Content -LiteralPath (Get-SafeAssetPath (Join-Path $Path 'delivery.json') $Path) -Raw | ConvertFrom-Json -AsHashtable
    Assert-Delivery $receipt
    foreach ($key in 'asset_id','version','source','source_id','task','handoff','owner_scope','license','age_use','approval','kind','derived_from') {
        if ((ConvertTo-Json -InputObject $receipt[$key] -Depth 10 -Compress) -cne (ConvertTo-Json -InputObject $Delivery[$key] -Depth 10 -Compress)) {
            throw "Existing immutable version has a different $key"
        }
    }
    $members = @(Get-ChildItem -LiteralPath $Path -Force)
    if ($members.Count -ne ($Delivery.files.Count + 1)) { throw 'Existing immutable version has a different file set' }
    foreach ($entry in $Delivery.files) {
        $oldEntry = @($receipt.files | Where-Object { $_.filename -ceq $entry.filename })
        if ($oldEntry.Count -ne 1 -or $oldEntry[0].sha256 -ne $entry.sha256 -or $oldEntry[0].bytes -ne $entry.bytes) {
            throw 'Existing immutable version has different file identity'
        }
        $file = Get-SafeAssetPath (Join-Path $Path $entry.filename) $Path
        Assert-AssetBytes $file $entry.sha256 $entry.bytes
        Assert-AssetFormat $file $entry
    }
}

if ($SelfTest) {
    Assert-AssetName '汉字-asset-v1.png'
    foreach ($bad in '..','NUL.txt','A.','dir/file','a:stream','X ') {
        $rejected = $false
        try { Assert-AssetName $bad } catch { $rejected = $true }
        if (!$rejected) { throw "Unsafe name was accepted: $bad" }
    }
    Write-Output 'AssetPool SelfTest PASS'
    return
}

$repo = Get-SafeAssetPath $RepositoryRoot
$root = Get-SafeAssetPath $AssetRoot
if (!(Test-Path -LiteralPath $repo -PathType Container)) { throw 'Repository root is missing' }
if (!(Test-Path -LiteralPath $root -PathType Container)) { throw 'Asset root must exist' }
$evidence = New-AssetEvidence $EvidenceRoot
$result = [ordered]@{action=$Action; asset_root=$root; status='FAILED'}
$lock = $null
try {
    if ($Action -eq 'Inspect') {
        $result.lanes = @('incoming/web-art','incoming/dot','shared/original','shared/processed') | ForEach-Object {
            $path = Get-SafeAssetPath (Join-Path $root $_) $root
            [ordered]@{lane=$_; exists=(Test-Path -LiteralPath $path -PathType Container)}
        }
        $result.status = 'INSPECTED'
        return
    }
    $delivery = Get-Content -LiteralPath (Get-SafeAssetPath $DeliveryFile) -Raw | ConvertFrom-Json -AsHashtable
    Assert-Delivery $delivery
    $incoming = Get-SafeAssetPath (Join-Path $root "incoming/$($delivery.source)/$($delivery.batch)/$($delivery.asset_id)/$($delivery.version)") $root
    $shared = Get-SafeAssetPath (Join-Path $root "shared/$($delivery.kind)/$($delivery.asset_id)/$($delivery.version)") $root
    $target = if ($Action -eq 'Receive') { $incoming } else { $shared }
    $result.path = $target
    $lockDir = Get-SafeAssetPath (Join-Path $root '.locks') $root
    New-Item -ItemType Directory -Path $lockDir -Force | Out-Null
    $lockName = "$($delivery.kind)/$($delivery.asset_id)/$($delivery.version)".ToLowerInvariant()
    $lockHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($lockName)))
    $lockPath = Get-SafeAssetPath (Join-Path $lockDir "$lockHash.lock") $root
    $lock = [IO.File]::Open($lockPath, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
    if ($Action -eq 'Share') { Assert-CompleteVersion $incoming $delivery }
    if (Test-Path -LiteralPath $target) {
        Assert-CompleteVersion $target $delivery
        $result.reused = $true
    } else {
        $parent = [IO.Path]::GetDirectoryName($target)
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        $staging = Get-SafeAssetPath (Join-Path $parent ('.partial-' + [guid]::NewGuid().ToString('N'))) $root
        New-Item -ItemType Directory -Path $staging | Out-Null
        $result.staging = $staging
        foreach ($entry in $delivery.files) {
            $source = if ($Action -eq 'Receive') { Get-SafeAssetPath $entry.local_path } else {
                Get-SafeAssetPath (Join-Path $incoming $entry.filename) $incoming
            }
            $destination = Get-SafeAssetPath (Join-Path $staging $entry.filename) $staging
            Copy-VerifiedAsset $source $destination $entry.sha256 $entry.bytes
            Assert-AssetFormat $destination $entry
        }
        Write-AssetJson (Join-Path $staging 'delivery.json') $delivery
        [IO.Directory]::Move($staging, $target)
        $result.reused = $false
    }
    $result.files = @($delivery.files | ForEach-Object { [ordered]@{filename=$_.filename; bytes=$_.bytes; sha256=$_.sha256} })
    $result.status = if ($Action -eq 'Receive') { 'BYTES_VERIFIED' } else { 'SHARED' }
} catch {
    $result.error = $_.Exception.Message
    throw
} finally {
    if ($lock) { $lock.Dispose() }
    Write-AssetJson (Join-Path $evidence 'result.json') $result
}
