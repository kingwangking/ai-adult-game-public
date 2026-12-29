[CmdletBinding(DefaultParameterSetName='Operation')]
param(
    [Parameter(Mandatory,ParameterSetName='Operation')][ValidateSet('Inspect','InitStore','Verify','Publish','Hydrate')][string]$Action,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$RepositoryRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$AssetRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$EvidenceRoot,
    [Parameter(ParameterSetName='Operation')][string]$Ref,
    [Parameter(Mandatory,ParameterSetName='SelfTest')][switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'LocalAssets.Common.psm1') -Force

function Assert-LocalLfsConfig([string]$Repo, [string]$Endpoint, [string]$Commit) {
    # Reject ambient endpoint and transfer overrides before opening an LFS connection.
    $configPattern = '^(lfs\.(url|pushurl|storage|standalonetransferagent|customtransfer\..*|remote\.autodetect|remote\.searchall|allowincompletepush)|remote\..*\.(lfsurl|lfspushurl))$'
    $records = @(& git -C $Repo config --get-regexp $configPattern)
    if ($LASTEXITCODE -notin 0,1) { throw 'Could not inspect effective Git LFS configuration' }
    foreach ($record in $records) {
        $key,$value = $record -split ' ',2
        if ($key -match '\.(autodetect|searchall|allowincompletepush)$' -and $value -match '^(false|no|off|0)$') { continue }
        if ($key -match '(\.url|\.pushurl|\.lfsurl|\.lfspushurl)$' -and $value -ceq $Endpoint) { continue }
        throw "Unexpected LFS endpoint or transfer override: $key"
    }
    $tracked = Get-SafeAssetPath (Join-Path $Repo '.lfsconfig') $Repo
    if (Test-Path -LiteralPath $tracked) {
        $trackedEndpoints = @($Endpoint)
        if ($Action -in 'Hydrate','Verify') {
            $snapshotCommits = @(& git -C $Repo config --local --get-all local-assets.snapshot-commit)
            if ($LASTEXITCODE -notin 0,1) { throw 'Could not inspect local snapshot identity' }
            if ($snapshotCommits.Count -eq 1 -and $snapshotCommits[0] -ceq $Commit) {
                $snapshotEndpoints = @(Invoke-AssetGit $Repo @('config','--local','--get-all','local-assets.snapshot-source-endpoint'))
                if ($snapshotEndpoints.Count -ne 1 -or
                    $snapshotEndpoints[0] -cnotmatch '^file:///PRIVATE_LOCAL_PATH]:/(?:[^?#\\]+/)?lfs-store\.git$') {
                    throw 'Invalid local snapshot source endpoint identity'
                }
                $trackedEndpoints += $snapshotEndpoints[0]
            }
        }
        Assert-AssetLfsTrackedConfig $Repo @('--file',$tracked) $trackedEndpoints
    }
}

if ($SelfTest) {
    $name = Get-AssetLfsObjectPath 'C:/local-assets/selftest/objects' ('a' * 64)
    if ($name -notlike '*\aa\aa\*') { throw 'Invalid LFS object fanout' }
    Write-Output 'LocalLfs SelfTest PASS'
    return
}

$repo = Get-SafeAssetPath $RepositoryRoot
$root = Get-SafeAssetPath $AssetRoot
if (!(Test-Path -LiteralPath $root -PathType Container)) { throw 'Asset root must exist' }
$store = Get-SafeAssetPath (Join-Path $root 'lfs-store.git') $root
$endpoint = [Uri]::new($store).AbsoluteUri
$evidence = New-AssetEvidence $EvidenceRoot
$result = [ordered]@{action=$Action;status='FAILED';store=$store;endpoint=$endpoint}
try {
    if ($Action -eq 'Inspect') {
        $result.store_exists = Test-Path -LiteralPath $store
        $result.git_lfs_version = [string](Invoke-AssetGit $repo @('lfs','version'))
        $result.status = 'INSPECTED'
        return
    }
    if ($Action -eq 'InitStore') {
        if (Test-Path -LiteralPath $store) {
            Assert-AssetLfsStore $store
            $result.reused = $true
        } else {
            $staging = Get-SafeAssetPath (Join-Path $root ('.lfs-store-' + [guid]::NewGuid().ToString('N'))) $root
            $result.init_log = @(Invoke-AssetGit $repo @('init','--bare',$staging) | ForEach-Object { [string]$_ })
            Write-AssetJson (Join-Path $staging 'local-assets-store.json') @{schema=1;kind='local-asset-lfs-store'}
            [IO.Directory]::Move($staging,$store)
            $result.reused = $false
        }
        $result.status = 'STORE_READY'
        return
    }

    Assert-AssetLfsStore $store
    if (!$Ref) { throw 'Ref is required' }
    $commit = [string](Invoke-AssetGit $repo @('rev-parse','--verify','--end-of-options',"$Ref^{commit}"))
    Assert-LocalLfsConfig $repo $endpoint $commit
    $result.commit = $commit
    $pointers = @(Get-AssetLfsPointers $repo $commit)
    if (!$pointers.Count) { throw 'No LFS pointers found at the specified ref' }
    $result.objects = $pointers

    # The explicit file transport and local alias remove the original Git remote from object transfers.
    $pinned = @('-c',"lfs.url=$endpoint",'-c',"lfs.pushurl=$endpoint",'-c',"remote.local-asset-store.url=$endpoint",
        '-c',"remote.local-asset-store.lfsurl=$endpoint",'-c',"remote.local-asset-store.lfspushurl=$endpoint",
        '-c','lfs.standalonetransferagent=lfs-standalone-file','-c','lfs.remote.autodetect=false','-c','lfs.remote.searchall=false')
    $environment = @(Invoke-AssetGit $repo ($pinned + @('lfs','env')))
    $endpoints = @($environment | Where-Object { $_ -match '^Endpoint(?: \(local-asset-store\))?=' })
    if (!$endpoints.Count -or @($endpoints | Where-Object { ($_ -split '=',2)[1] -notlike "$endpoint (auth=*)" }).Count) {
        throw 'Effective LFS endpoint differs from the approved file store'
    }
    $mediaLine = @($environment | Where-Object { $_ -like 'LocalMediaDir=*' })
    if ($mediaLine.Count -ne 1) { throw 'Could not resolve the active LFS object cache' }
    $cache = Get-SafeAssetPath (($mediaLine[0] -split '=',2)[1])
    if ($cache.StartsWith("$store\",[StringComparison]::OrdinalIgnoreCase)) { throw 'LFS store cannot also be the client cache' }
    $result.cache = $cache

    if ($Action -in 'Verify','Publish') {
        foreach ($pointer in $pointers) {
            Assert-AssetBytes (Get-AssetLfsObjectPath $cache $pointer.oid) $pointer.oid $pointer.bytes
        }
        if ($Action -eq 'Verify') {
            if ((Invoke-AssetGit $repo @('rev-parse','HEAD')) -ne $commit) { throw 'Verify requires the exact checked-out commit' }
            foreach ($pointer in $pointers) {
                Assert-AssetBytes (Get-SafeAssetPath (Join-Path $repo $pointer.path) $repo) $pointer.oid $pointer.bytes
            }
            $result.status = 'CACHE_AND_WORKTREE_VERIFIED'
            return
        }
        $unique = @($pointers.oid | Sort-Object -Unique)
        for ($start = 0; $start -lt $unique.Count; $start += 64) {
            $end = [Math]::Min($start + 63, $unique.Count - 1)
            Invoke-AssetGit $repo ($pinned + @('lfs','push','--object-id','local-asset-store') + @($unique[$start..$end])) |
                Add-Content -LiteralPath (Join-Path $evidence 'transfer.log')
        }
    }
    if ($Action -eq 'Hydrate') {
        $head = [string](Invoke-AssetGit $repo @('rev-parse','HEAD'))
        if ($head -ne $commit) { throw 'Hydrate requires the exact checked-out commit' }
    }

    $published = Get-SafeAssetPath (Join-Path $store 'lfs/objects') $store
    foreach ($pointer in $pointers) {
        Assert-AssetBytes (Get-AssetLfsObjectPath $published $pointer.oid) $pointer.oid $pointer.bytes
    }
    # A fresh Git directory prevents LFS from discovering the source cache
    # through Git object alternates. Fetch only the commit needed for the scan.
    $readback = Join-Path $evidence 'readback'
    $null = Invoke-AssetGit $evidence @('init','-q',$readback)
    Invoke-AssetGit $readback @('-c','protocol.allow=never','-c','protocol.file.allow=always',
        'fetch','--no-tags','--depth=1','--',$repo,$commit) |
        Add-Content -LiteralPath (Join-Path $evidence 'transfer.log')
    $readbackEnvironment = @(Invoke-AssetGit $readback ($pinned + @('lfs','env')))
    $readbackMedia = @($readbackEnvironment | Where-Object { $_ -like 'LocalMediaDir=*' })
    $referenceDirs = @($readbackEnvironment | Where-Object { $_ -like 'LocalReferenceDirs=*' })
    if ($referenceDirs.Count -ne 1 -or $referenceDirs[0] -cne 'LocalReferenceDirs=') {
        throw 'Readback can access an external LFS cache'
    }
    if ($readbackMedia.Count -ne 1) { throw 'Could not resolve readback cache' }
    $readbackCache = Get-SafeAssetPath (($readbackMedia[0] -split '=',2)[1]) $readback
    if (@(Get-ChildItem -LiteralPath $readbackCache -Recurse -File -ErrorAction SilentlyContinue).Count) {
        throw 'Readback cache was not empty before transfer'
    }
    $result.readback_cache = $readbackCache
    $result.readback_reference_dirs = @()
    $fetch = $pinned + @('lfs','fetch','--include=','--exclude=','local-asset-store',$commit)
    Invoke-AssetGit $readback $fetch | Add-Content -LiteralPath (Join-Path $evidence 'transfer.log')
    foreach ($pointer in $pointers) {
        $verified = Get-AssetLfsObjectPath $readbackCache $pointer.oid
        Assert-AssetBytes $verified $pointer.oid $pointer.bytes
        if ($Action -eq 'Hydrate') {
            $cached = Get-AssetLfsObjectPath $cache $pointer.oid
            if (!(Test-Path -LiteralPath $cached)) {
                New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($cached)) -Force | Out-Null
                $temporary = "$cached.partial-$([guid]::NewGuid().ToString('N'))"
                Copy-VerifiedAsset $verified $temporary $pointer.oid $pointer.bytes
                try { [IO.File]::Move($temporary,$cached) } catch [IO.IOException] {
                    # Another worktree may have installed the same verified object in the common cache.
                    Assert-AssetBytes $cached $pointer.oid $pointer.bytes
                    [IO.File]::Delete($temporary)
                }
            }
            Assert-AssetBytes $cached $pointer.oid $pointer.bytes
        }
    }
    if ($Action -eq 'Hydrate') {
        Invoke-AssetGit $repo ($pinned + @('lfs','checkout')) | Add-Content -LiteralPath (Join-Path $evidence 'transfer.log')
        foreach ($pointer in $pointers) {
            Assert-AssetBytes (Get-SafeAssetPath (Join-Path $repo $pointer.path) $repo) $pointer.oid $pointer.bytes
        }
    }
    $result.status = if ($Action -eq 'Publish') { 'PUBLISHED_AND_READ_BACK' } else { 'HYDRATED' }
} catch {
    $result.error = $_.Exception.Message
    throw
} finally {
    Write-AssetJson (Join-Path $evidence 'result.json') $result
}
