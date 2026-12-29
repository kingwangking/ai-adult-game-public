[CmdletBinding(DefaultParameterSetName='Operation')]
param(
    [Parameter(Mandatory,ParameterSetName='Operation')][ValidateSet('Create','Verify','Restore')][string]$Action,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$BackupRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$SnapshotId,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$EvidenceRoot,
    [Parameter(ParameterSetName='Operation')][string]$RepositoryRoot,
    [Parameter(ParameterSetName='Operation')][string]$AssetRoot,
    [Parameter(ParameterSetName='Operation')][string]$Ref,
    [Parameter(ParameterSetName='Operation')][string]$RecoveryInputsRoot,
    [Parameter(ParameterSetName='Operation')][string]$RestoreRoot,
    [Parameter(Mandatory,ParameterSetName='SelfTest')][switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'LocalAssets.Common.psm1') -Force

function Get-SnapshotFiles([string]$Root, [switch]$SkipPartial, [int]$Depth = 0) {
    foreach ($item in (Get-ChildItem -LiteralPath $Root -Force)) {
        $path = Get-SafeAssetPath $item.FullName $Root
        if ($item.PSIsContainer) {
            if ($SkipPartial -and $item.Name.StartsWith('.partial-',[StringComparison]::OrdinalIgnoreCase)) {
                # Only the pool writer's uncommitted version staging may be omitted.
                # Legacy completed or ambiguous names must fail before a snapshot is sealed.
                if ($Depth -ne 2 -or $item.Name -notmatch '^\.partial-[0-9a-f]{32}$' -or
                    @(Get-SnapshotFiles $path | Where-Object Name -IEQ 'delivery.json').Count) {
                    throw "Reserved partial directory in shared assets requires recovery: $path"
                }
                continue
            }
            Get-SnapshotFiles $path -SkipPartial:$SkipPartial -Depth ($Depth + 1)
        } else { $item }
    }
}

function Copy-SnapshotMember([string]$Source, [string]$Destination, [string]$DestinationRoot) {
    $target = Get-SafeAssetPath $Destination $DestinationRoot
    $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    $sourceItem = [IO.FileInfo]::new($Source)
    Copy-VerifiedAsset $sourceItem.FullName $target (Get-AssetHash $sourceItem.FullName) $sourceItem.Length
}

function Copy-SnapshotTree([string]$Source, [string]$Destination, [string]$DestinationRoot, [switch]$SkipPartial) {
    if (!(Test-Path -LiteralPath $Source -PathType Container)) { return }
    foreach ($item in (Get-SnapshotFiles $Source -SkipPartial:$SkipPartial)) {
        $relative = [IO.Path]::GetRelativePath($Source,$item.FullName)
        Copy-SnapshotMember $item.FullName (Join-Path $Destination $relative) $DestinationRoot
    }
}

function Assert-SnapshotDeliveries([string]$Root) {
    if (!(Test-Path -LiteralPath $Root -PathType Container)) { return }
    $members = @(Get-SnapshotFiles $Root)
    $covered = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($receipt in ($members | Where-Object Name -CEQ 'delivery.json')) {
        $delivery = Get-Content -LiteralPath $receipt.FullName -Raw | ConvertFrom-Json
        $versionRoot = $receipt.DirectoryName
        foreach ($identifier in $delivery.kind,$delivery.asset_id,$delivery.version) { Assert-AssetName $identifier }
        $expected = Get-SafeAssetPath (Join-Path $Root "$($delivery.kind)/$($delivery.asset_id)/$($delivery.version)") $Root
        if ($expected -cne $versionRoot -or !$delivery.files.Count) { throw 'Invalid shared version receipt in snapshot' }
        $null = $covered.Add($receipt.FullName)
        foreach ($entry in $delivery.files) {
            Assert-AssetName $entry.filename
            $file = Get-SafeAssetPath (Join-Path $versionRoot $entry.filename) $versionRoot
            if (!$covered.Add($file)) { throw 'Duplicate file in shared version' }
            Assert-AssetBytes $file $entry.sha256 $entry.bytes
        }
    }
    if ($members.Count -ne $covered.Count) { throw 'Shared snapshot includes files without a complete version receipt' }
}

function Read-VerifiedSnapshot([string]$Path) {
    $markerPath = Get-SafeAssetPath (Join-Path $Path 'COMPLETE.json') $Path
    if (!(Test-Path -LiteralPath $markerPath -PathType Leaf)) { throw 'Incomplete snapshot: missing COMPLETE.json' }
    $marker = Get-Content -LiteralPath $markerPath -Raw | ConvertFrom-Json
    $manifestPath = Get-SafeAssetPath (Join-Path $Path 'snapshot.json') $Path
    if ($marker.manifest_sha256 -cne (Get-AssetHash $manifestPath)) { throw 'Snapshot manifest SHA-256 mismatch' }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    if ($manifest.schema -ne 1 -or $manifest.commit -cnotmatch '^[a-f0-9]{40}$' -or $manifest.commit -cne $marker.commit) {
        throw 'Invalid snapshot identity'
    }
    $paths = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($member in $manifest.files) {
        if (!$paths.Add($member.path) -or $member.path -in 'COMPLETE.json','snapshot.json') { throw 'Duplicate snapshot member' }
        $memberPath = Get-SafeAssetPath (Join-Path $Path $member.path) $Path
        Assert-AssetBytes $memberPath $member.sha256 $member.bytes
    }
    $actual = @(Get-SnapshotFiles $Path | Where-Object { $_.FullName -notin $markerPath,$manifestPath })
    if ($actual.Count -ne $paths.Count) { throw 'Snapshot has undeclared files' }
    Assert-SnapshotDeliveries (Join-Path $Path 'shared')
    return $manifest
}

if ($SelfTest) {
    Assert-AssetName 'snapshot-v1'
    $rejected = $false
    try { Get-SafeAssetPath 'C:/backup/snapshot/../outside' 'C:/backup/snapshot' | Out-Null } catch { $rejected = $true }
    if (!$rejected) { throw 'Backup path escape accepted' }
    Write-Output 'AssetBackup SelfTest PASS'
    return
}

Assert-AssetName $SnapshotId
$backup = Get-SafeAssetPath $BackupRoot
$snapshot = Get-SafeAssetPath (Join-Path $backup $SnapshotId) $backup
$evidence = New-AssetEvidence $EvidenceRoot
$result = [ordered]@{action=$Action;status='FAILED';snapshot=$snapshot}
$environmentBefore = @{}
try {
    if ($Action -eq 'Create') {
        if (!$RepositoryRoot -or !$AssetRoot -or !$Ref -or $RestoreRoot) { throw 'Create requires RepositoryRoot, AssetRoot and Ref' }
        if (Test-Path -LiteralPath $snapshot) { throw 'Snapshot already exists' }
        $repo = Get-SafeAssetPath $RepositoryRoot
        $pool = Get-SafeAssetPath $AssetRoot
        $sourceDrive = [IO.Path]::GetPathRoot($pool).Substring(0,1)
        $backupDrive = [IO.Path]::GetPathRoot($backup).Substring(0,1)
        if ((Get-Partition -DriveLetter $sourceDrive).DiskNumber -eq (Get-Partition -DriveLetter $backupDrive).DiskNumber) {
            throw 'Snapshot requires a different physical disk from the asset pool'
        }
        $commit = [string](Invoke-AssetGit $repo @('rev-parse','--verify','--end-of-options',"$Ref^{commit}"))
        $pointers = @(Get-AssetLfsPointers $repo $commit)
        if (!$pointers.Count) { throw 'Snapshot requires at least one committed LFS asset' }
        $store = Get-SafeAssetPath (Join-Path $pool 'lfs-store.git') $pool
        Assert-AssetLfsStore $store
        $sourceEndpoint = [Uri]::new($store).AbsoluteUri
        if (Invoke-AssetGit $repo @('ls-tree','--name-only',$commit,'--','.lfsconfig')) {
            Assert-AssetLfsTrackedConfig $repo @('--blob',"${commit}:.lfsconfig") @($sourceEndpoint)
        }
        $objects = Get-SafeAssetPath (Join-Path $store 'lfs/objects') $store
        New-Item -ItemType Directory -Path $backup -Force | Out-Null
        $staging = Get-SafeAssetPath (Join-Path $backup ".$SnapshotId.partial-$([guid]::NewGuid().ToString('N'))") $backup
        New-Item -ItemType Directory -Path $staging | Out-Null
        $result.staging = $staging
        $bundleSource = Join-Path $evidence 'bundle-source'
        $localOnly = @('-c','protocol.allow=never','-c','protocol.file.allow=always')
        $null = Invoke-AssetGit $repo ($localOnly + @('clone','--shared','--no-checkout','--',$repo,$bundleSource))
        $null = Invoke-AssetGit $bundleSource @('update-ref','refs/heads/recovery',$commit)
        $bundle = Join-Path $staging 'source.bundle'
        Invoke-AssetGit $bundleSource @('bundle','create',$bundle,'refs/heads/recovery') | Set-Content -LiteralPath (Join-Path $evidence 'bundle-create.log')
        $bundleCheck = Join-Path $evidence 'empty-git'
        $null = Invoke-AssetGit $evidence @('init','--bare','-q',$bundleCheck)
        Invoke-AssetGit $bundleCheck @('bundle','verify',$bundle) | Set-Content -LiteralPath (Join-Path $evidence 'bundle-verify.log')
        foreach ($pointer in ($pointers | Sort-Object oid -Unique)) {
            $source = Get-AssetLfsObjectPath $objects $pointer.oid
            Assert-AssetBytes $source $pointer.oid $pointer.bytes
            $relative = [IO.Path]::GetRelativePath($objects,$source)
            Copy-SnapshotMember $source (Join-Path $staging "objects/$relative") $staging
        }
        $shared = Get-SafeAssetPath (Join-Path $pool 'shared') $pool
        Copy-SnapshotTree $shared (Join-Path $staging 'shared') $staging -SkipPartial
        foreach ($tool in 'Invoke-AssetBackup.ps1','Invoke-LocalLfs.ps1','LocalAssets.Common.psm1') {
            Copy-SnapshotMember (Join-Path $PSScriptRoot $tool) (Join-Path $staging "restore-tools/$tool") $staging
        }
        if ($RecoveryInputsRoot) {
            $inputs = Get-SafeAssetPath $RecoveryInputsRoot
            if (!(Test-Path -LiteralPath $inputs -PathType Container)) { throw 'Recovery input directory is missing' }
            Copy-SnapshotTree $inputs (Join-Path $staging 'inputs') $staging
        }
        $manifest = [ordered]@{
            schema=1;commit=$commit;ref='refs/heads/recovery';source_ref=$Ref;source_endpoint=$sourceEndpoint;objects=$pointers
            files=@(Get-SnapshotFiles $staging | ForEach-Object {
                [ordered]@{path=[IO.Path]::GetRelativePath($staging,$_.FullName);bytes=$_.Length;sha256=Get-AssetHash $_.FullName}
            })
        }
        $manifestPath = Join-Path $staging 'snapshot.json'
        Write-AssetJson $manifestPath $manifest
        Write-AssetJson (Join-Path $staging 'COMPLETE.json') @{schema=1;commit=$commit;manifest_sha256=Get-AssetHash $manifestPath}
        $null = Read-VerifiedSnapshot $staging
        [IO.Directory]::Move($staging,$snapshot)
        $result.commit = $commit
        $result.source_endpoint = $sourceEndpoint
        $result.files = $manifest.files.Count
        $result.bytes = ($manifest.files.bytes | Measure-Object -Sum).Sum
        $result.manifest_sha256 = Get-AssetHash (Join-Path $snapshot 'snapshot.json')
        $result.status = 'SNAPSHOT_CREATED'
        return
    }

    if ($RepositoryRoot -or $AssetRoot -or $Ref -or $RecoveryInputsRoot) { throw 'Verify and Restore accept snapshot inputs only' }
    $manifest = Read-VerifiedSnapshot $snapshot
    $result.commit = $manifest.commit
    $result.files = $manifest.files.Count
    if ($Action -eq 'Verify') { $result.status = 'SNAPSHOT_VERIFIED'; return }
    if (!$RestoreRoot) { throw 'Restore requires a new RestoreRoot' }
    $destination = Get-SafeAssetPath $RestoreRoot
    $healthyDrive = [IO.Path]::GetPathRoot($backup)
    $portableGit = Join-Path $snapshot 'inputs/toolchain/git'
    $localPath = @($env:Path -split [IO.Path]::PathSeparator | Where-Object {
        $_ -match '^[A-Za-z]:[/\\]' -and [IO.Path]::GetPathRoot($_) -eq $healthyDrive
    })
    if (Test-Path -LiteralPath (Join-Path $portableGit 'cmd/git.exe') -PathType Leaf) {
        $localPath = @((Join-Path $portableGit 'cmd'),(Join-Path $portableGit 'mingw64/bin'),(Join-Path $portableGit 'usr/bin')) + $localPath
    }
    $environmentBefore['Path'] = $env:Path
    $env:Path = $localPath -join [IO.Path]::PathSeparator
    foreach ($path in $destination,$evidence,$PSScriptRoot,(Get-Command git).Source,(Get-Command git-lfs).Source,(Get-Command pwsh).Source) {
        if ([IO.Path]::GetPathRoot($path) -ne $healthyDrive) { throw "Restore requires the healthy disk for all executable inputs and outputs: $path" }
    }
    if ($destination.StartsWith("$backup\",[StringComparison]::OrdinalIgnoreCase) -or
        $backup.StartsWith("$destination\",[StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath $destination)) {
        throw 'Restore requires a new root outside the backup'
    }
    $null = New-AssetEvidence $destination
    $emptyConfig = Join-Path $evidence 'empty.gitconfig'
    [IO.File]::WriteAllText($emptyConfig,'')
    $temporaryRoot = Join-Path $evidence 'temp'
    $null = [IO.Directory]::CreateDirectory($temporaryRoot)
    $override = @{
        GIT_CONFIG_GLOBAL=$emptyConfig;GIT_CONFIG_SYSTEM=$emptyConfig;GIT_CONFIG_NOSYSTEM='1'
        GIT_LFS_SKIP_SMUDGE='1';GIT_ALLOW_PROTOCOL='file';TEMP=$temporaryRoot;TMP=$temporaryRoot
    }
    foreach ($variable in (Get-ChildItem Env: | Where-Object Name -Like 'GIT_*')) {
        if (!$override.ContainsKey($variable.Name)) { $override[$variable.Name] = $null }
    }
    foreach ($name in $override.Keys) {
        $environmentBefore[$name] = [Environment]::GetEnvironmentVariable($name,'Process')
        if ($null -eq $override[$name]) {
            Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
        } else {
            [Environment]::SetEnvironmentVariable($name,$override[$name],'Process')
        }
    }
    $gitExecPath = [string](Invoke-AssetGit $snapshot @('--exec-path'))
    if ([IO.Path]::GetPathRoot($gitExecPath) -ne $healthyDrive) { throw 'Git helpers must resolve to the recovery disk' }
    $result.git = (Get-Command git).Source
    $result.git_exec_path = $gitExecPath
    $result.git_lfs = (Get-Command git-lfs).Source
    $restoredRepo = Join-Path $destination 'repo'
    $restoredPool = Join-Path $destination 'pool'
    foreach ($lane in 'incoming/web-art','incoming/dot','shared/original','shared/processed') {
        $null = [IO.Directory]::CreateDirectory((Join-Path $restoredPool $lane))
    }
    $bundle = Get-SafeAssetPath (Join-Path $snapshot 'source.bundle') $snapshot
    $localOnly = @('-c','protocol.allow=never','-c','protocol.file.allow=always')
    $null = Invoke-AssetGit $destination ($localOnly + @('clone','--no-local','--no-checkout','--branch','recovery','--',$bundle,$restoredRepo))
    if ((Invoke-AssetGit $restoredRepo @('rev-parse','HEAD')) -cne $manifest.commit) { throw 'Bundle ref differs from the snapshot commit' }
    $null = Invoke-AssetGit $restoredRepo @('config','--local','core.longpaths','true')
    $null = Invoke-AssetGit $restoredRepo @('lfs','install','--local','--skip-smudge')
    $null = Invoke-AssetGit $restoredRepo @('checkout','--detach',$manifest.commit)
    $lfs = Join-Path $PSScriptRoot 'Invoke-LocalLfs.ps1'
    & pwsh -NoProfile -File $lfs -Action InitStore -RepositoryRoot $restoredRepo -AssetRoot $restoredPool -EvidenceRoot (Join-Path $evidence 'store')
    if ($LASTEXITCODE -ne 0) { throw 'Recovery LFS store creation failed' }
    $store = Join-Path $restoredPool 'lfs-store.git'
    Copy-SnapshotTree (Join-Path $snapshot 'objects') (Join-Path $store 'lfs/objects') $store
    Copy-SnapshotTree (Join-Path $snapshot 'shared') (Join-Path $restoredPool 'shared') $restoredPool
    Copy-SnapshotTree (Join-Path $snapshot 'inputs') (Join-Path $destination 'inputs') $destination
    $endpoint = [Uri]::new($store).AbsoluteUri
    $null = Invoke-AssetGit $restoredRepo @('config','--local','lfs.url',$endpoint)
    $null = Invoke-AssetGit $restoredRepo @('config','--local','lfs.pushurl',$endpoint)
    if ($manifest.source_endpoint) {
        $null = Invoke-AssetGit $restoredRepo @('config','--local','local-assets.snapshot-source-endpoint',$manifest.source_endpoint)
        $null = Invoke-AssetGit $restoredRepo @('config','--local','local-assets.snapshot-commit',$manifest.commit)
    }
    & pwsh -NoProfile -File $lfs -Action Hydrate -RepositoryRoot $restoredRepo -AssetRoot $restoredPool -Ref $manifest.commit -EvidenceRoot (Join-Path $evidence 'hydrate')
    if ($LASTEXITCODE -ne 0) { throw 'Recovery LFS hydration failed' }
    $result.repository = $restoredRepo
    $result.pool = $restoredPool
    $result.inputs = Join-Path $destination 'inputs'
    $result.status = 'RESTORED'
} catch {
    $result.error = $_.Exception.Message
    throw
} finally {
    foreach ($name in $environmentBefore.Keys) {
        if ($null -eq $environmentBefore[$name]) {
            Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
        } else {
            [Environment]::SetEnvironmentVariable($name,$environmentBefore[$name],'Process')
        }
    }
    Write-AssetJson (Join-Path $evidence 'result.json') $result
}
