[CmdletBinding(DefaultParameterSetName='Operation')]
param(
    [Parameter(Mandatory,ParameterSetName='Operation')][ValidateSet('Baseline','Pool','Lfs','Worktrees','Recovery','All')][string]$Phase,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$RepositoryRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$AssetRoot,
    [Parameter(Mandatory,ParameterSetName='Operation')][string]$EvidenceRoot,
    [Parameter(ParameterSetName='Operation')][string]$GodotExe,
    [Parameter(ParameterSetName='Operation')][string]$BackupTestRoot,
    [Parameter(ParameterSetName='Operation')][string]$RecoveryInputsRoot,
    [Parameter(Mandatory,ParameterSetName='SelfTest')][switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'LocalAssets.Common.psm1') -Force
if ($SelfTest) {
    foreach ($tool in 'Invoke-AssetPool.ps1','Invoke-LocalLfs.ps1','Invoke-AssetBackup.ps1') {
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot $tool) -SelfTest
        if ($LASTEXITCODE -ne 0) { throw "$tool SelfTest failed" }
    }
    return
}

$repo = Get-SafeAssetPath $RepositoryRoot
$approvedRoot = Get-SafeAssetPath $AssetRoot
$evidence = New-AssetEvidence $EvidenceRoot
if ($evidence.StartsWith("$approvedRoot\",[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Keep destructive test fixtures outside the shared asset root'
}
$sandbox = Join-Path $evidence 'sandbox'
New-Item -ItemType Directory -Path $sandbox | Out-Null
$cases = [Collections.Generic.List[object]]::new()
$summary = [ordered]@{phase=$Phase;source=[string](Invoke-AssetGit $repo @('rev-parse','HEAD'));status='FAILED';cases=$cases}

function Invoke-AssetCase([string]$Name, [string]$Tool, [string[]]$Arguments, [string]$ExpectedStatus, [string]$ExpectedError) {
    $caseRoot = Join-Path $evidence $Name
    $log = "$caseRoot.log"
    & pwsh -NoProfile -File (Join-Path $PSScriptRoot $Tool) @Arguments -EvidenceRoot $caseRoot *> $log
    $actual = $LASTEXITCODE
    $receipt = Get-Content -LiteralPath (Join-Path $caseRoot 'result.json') -Raw | ConvertFrom-Json
    $passed = if ($ExpectedError) {
        $actual -ne 0 -and $receipt.status -eq 'FAILED' -and $receipt.error -match $ExpectedError
    } else { $actual -eq 0 -and $receipt.status -eq $ExpectedStatus }
    $cases.Add([ordered]@{name=$Name;exit=$actual;status=$receipt.status;expected_error=$ExpectedError;pass=$passed;log=$log})
    if (!$passed) { throw "Unexpected case result: $Name (exit $actual), see $log" }
    return $receipt
}

function New-FixtureDelivery([string]$Lane, [string]$Kind, [string]$RelativePath) {
    $source = Get-SafeAssetPath (Join-Path $repo $RelativePath) $repo
    $header = [Convert]::ToHexString([IO.File]::ReadAllBytes($source)[0..23])
    return [ordered]@{
        asset_id="fixture-$Lane";version='v1';batch='technical-fixtures';source=$Lane;source_id="git:$RelativePath";kind=$Kind
        task='local asset sharing verification';handoff='https://github.com/kingwangking/ai-adult-game/pull/173'
        owner_scope='existing runtime assets for technical rehearsal';license='existing repository asset, technical scope'
        age_use='non-narrative runtime asset';approval='technical';derived_from=@("$($summary.source):$RelativePath")
        files=@([ordered]@{
            filename=[IO.Path]::GetFileName($source);local_path=$source;bytes=(Get-Item -LiteralPath $source).Length
            sha256=Get-AssetHash $source
            spec=[ordered]@{format='png';width=[Convert]::ToUInt32($header.Substring(32,8),16);height=[Convert]::ToUInt32($header.Substring(40,8),16)}
        })
    }
}

try {
    $fixtures = @(
        (New-FixtureDelivery 'web-art' 'original' 'apps/rpg-godot/entities/player/chara-hero.png'),
        (New-FixtureDelivery 'dot' 'processed' 'apps/rpg-godot/scenes/hud/heart.png')
    )
    if ($Phase -in 'Baseline','Pool','All') {
        $baseArguments = @('-RepositoryRoot',$repo,'-AssetRoot',$sandbox)
        $null = Invoke-AssetCase 'inspect' 'Invoke-AssetPool.ps1' ($baseArguments + @('-Action','Inspect')) 'INSPECTED'
        if ($Phase -ne 'Baseline') {
            foreach ($delivery in $fixtures) {
                $lane = $delivery.source
                $contract = Join-Path $evidence "$lane.json"
                Write-AssetJson $contract $delivery
                $arguments = $baseArguments + @('-DeliveryFile',$contract)
                $null = Invoke-AssetCase "$lane-receive" 'Invoke-AssetPool.ps1' ($arguments + @('-Action','Receive')) 'BYTES_VERIFIED'
                $first = Invoke-AssetCase "$lane-share" 'Invoke-AssetPool.ps1' ($arguments + @('-Action','Share')) 'SHARED'
                $retry = Invoke-AssetCase "$lane-repeat" 'Invoke-AssetPool.ps1' ($arguments + @('-Action','Share')) 'SHARED'
                if (!$retry.reused -or $retry.path -cne $first.path) { throw 'Immutable retry did not reuse the original version' }
            }
            $invalidPath = Join-Path $evidence 'invalid.json'
            $invalid = Get-Content -LiteralPath (Join-Path $evidence 'web-art.json') -Raw | ConvertFrom-Json -AsHashtable
            $invalid.files[0].sha256 = '0' * 64
            Write-AssetJson $invalidPath $invalid
            $invalidArgs = $baseArguments + @('-Action','Receive','-DeliveryFile',$invalidPath)
            $null = Invoke-AssetCase 'conflicting-version' 'Invoke-AssetPool.ps1' $invalidArgs '' 'different file identity'
            $invalid.version = 'broken'
            Write-AssetJson $invalidPath $invalid
            $null = Invoke-AssetCase 'bad-hash' 'Invoke-AssetPool.ps1' $invalidArgs '' 'mismatch'
            if (Test-Path -LiteralPath (Join-Path $sandbox 'incoming/web-art/technical-fixtures/fixture-web-art/broken')) {
                throw 'Failed verification published a completed version'
            }
            $invalid.files[0].sha256 = $fixtures[0].files[0].sha256
            Write-AssetJson $invalidPath $invalid
            $null = Invoke-AssetCase 'retry-after-partial' 'Invoke-AssetPool.ps1' $invalidArgs 'BYTES_VERIFIED'
            $invalid.version = '..'
            Write-AssetJson $invalidPath $invalid
            $null = Invoke-AssetCase 'traversal' 'Invoke-AssetPool.ps1' $invalidArgs '' 'Unsafe asset name'

            foreach ($field in 'asset_id','version','batch') {
                $nameIndex = 0
                foreach ($prefix in '.partial-release','.PARTIAL-release') {
                    $nameIndex++
                    $reserved = Get-Content -LiteralPath (Join-Path $evidence 'web-art.json') -Raw | ConvertFrom-Json -AsHashtable
                    $reserved[$field] = $prefix
                    Write-AssetJson $invalidPath $reserved
                    foreach ($action in 'Receive','Share') {
                        $null = Invoke-AssetCase "reserved-$field-$nameIndex-$action" 'Invoke-AssetPool.ps1' (
                            $baseArguments + @('-Action',$action,'-DeliveryFile',$invalidPath)) '' 'Reserved delivery name'
                    }
                }
            }

            $prefixFile = Get-Content -LiteralPath (Join-Path $evidence 'dot.json') -Raw | ConvertFrom-Json -AsHashtable
            $prefixFile.version = 'prefix-file'
            $prefixFile.files[0].filename = '.partial-heart.png'
            $prefixFilePath = Join-Path $evidence 'prefix-file.json'
            Write-AssetJson $prefixFilePath $prefixFile
            foreach ($action in 'Receive','Share') {
                $status = if ($action -eq 'Receive') { 'BYTES_VERIFIED' } else { 'SHARED' }
                $null = Invoke-AssetCase "prefix-filename-$action" 'Invoke-AssetPool.ps1' (
                    $baseArguments + @('-Action',$action,'-DeliveryFile',$prefixFilePath)) $status
            }

            # Exercise the actual backup copy/receipt code on D-only fixtures without
            # weakening Create's independent-physical-disk requirement.
            $backupAst = [Management.Automation.Language.Parser]::ParseFile(
                (Join-Path $PSScriptRoot 'Invoke-AssetBackup.ps1'), [ref]$null, [ref]$null)
            foreach ($name in 'Get-SnapshotFiles','Copy-SnapshotMember','Copy-SnapshotTree','Assert-SnapshotDeliveries') {
                $definition = $backupAst.Find({
                    param($node)
                    $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq $name
                }, $false)
                if (!$definition) { throw "Missing backup function: $name" }
                . ([scriptblock]::Create($definition.Extent.Text))
            }
            $sharedRoot = Join-Path $sandbox 'shared'
            $unfinished = Join-Path $sharedRoot 'original/fixture-web-art/.partial-0123456789abcdef0123456789abcdef'
            New-Item -ItemType Directory -Path $unfinished | Out-Null
            [IO.File]::WriteAllText((Join-Path $unfinished 'unfinished.png'),'incomplete bytes')
            $uppercaseStaging = Join-Path $sharedRoot 'processed/fixture-dot/.PARTIAL-ABCDEF0123456789ABCDEF0123456789'
            New-Item -ItemType Directory -Path $uppercaseStaging | Out-Null
            [IO.File]::WriteAllText((Join-Path $uppercaseStaging 'unfinished.png'),'incomplete bytes')
            $copyRoot = Join-Path $evidence 'snapshot-copy'
            Copy-SnapshotTree $sharedRoot $copyRoot $evidence -SkipPartial
            Assert-SnapshotDeliveries $copyRoot
            $members = @(Get-SnapshotFiles $copyRoot)
            if ($members.Count -ne 6 -or @($members | Where-Object Name -eq 'unfinished.png').Count -or
                @($members | Where-Object Name -eq '.partial-heart.png').Count -ne 1) {
                throw 'Shared snapshot copy omitted a complete version or included incomplete staging'
            }
            $cases.Add([ordered]@{name='snapshot-complete-and-unfinished';pass=$true;files=$members.Count})
            foreach ($field in 'asset_id','version') {
                $nameIndex = 0
                foreach ($prefix in '.partial-release','.PARTIAL-release','.partial-0123456789abcdef0123456789abcdef') {
                    $nameIndex++
                    $legacy = Get-Content -LiteralPath (Join-Path $evidence 'web-art.json') -Raw | ConvertFrom-Json -AsHashtable
                    $legacy[$field] = $prefix
                    $caseName = "snapshot-legacy-$field-$nameIndex"
                    $legacyRoot = Join-Path $evidence $caseName
                    $versionRoot = Join-Path $legacyRoot "original/$($legacy.asset_id)/$($legacy.version)"
                    New-Item -ItemType Directory -Path $versionRoot -Force | Out-Null
                    $entry = $legacy.files[0]
                    Copy-VerifiedAsset $entry.local_path (Join-Path $versionRoot $entry.filename) $entry.sha256 $entry.bytes
                    Write-AssetJson (Join-Path $versionRoot 'delivery.json') $legacy
                    Assert-SnapshotDeliveries $legacyRoot
                    $rejected = $false
                    try { Copy-SnapshotTree $legacyRoot (Join-Path $evidence "$caseName-copy") $evidence -SkipPartial }
                    catch {
                        if ($_.Exception.Message -notmatch 'Reserved partial directory') { throw }
                        $rejected = $true
                    }
                    $cases.Add([ordered]@{name=$caseName;pass=$rejected;files=@(Get-SnapshotFiles $legacyRoot).Count})
                    if (!$rejected) { throw 'Completed legacy shared version was silently omitted' }
                }
            }

            # Rehearse quarantine using only the fixture tree, keeping the old
            # completed bytes and receipt outside the scanned shared root.
            $legacyRoot = Join-Path $evidence 'snapshot-legacy-version-1'
            $legacyVersion = Join-Path $legacyRoot 'original/fixture-web-art/.partial-release'
            $quarantine = Join-Path $evidence 'quarantine-original-version'
            $before = @(Get-SnapshotFiles $legacyVersion | Sort-Object FullName | ForEach-Object {
                [ordered]@{path=[IO.Path]::GetRelativePath($legacyVersion,$_.FullName);bytes=$_.Length;sha256=Get-AssetHash $_.FullName}
            })
            $blocked = $false
            try { Copy-SnapshotTree $legacyRoot (Join-Path $evidence 'quarantine-blocked-copy') $evidence -SkipPartial }
            catch { if ($_.Exception.Message -notmatch 'Reserved partial directory') { throw }; $blocked = $true }
            if (!$blocked -or (Test-Path -LiteralPath $quarantine)) { throw 'Quarantine preconditions failed' }
            [IO.Directory]::Move($legacyVersion,$quarantine)
            foreach ($member in $before) {
                Assert-AssetBytes (Get-SafeAssetPath (Join-Path $quarantine $member.path) $quarantine) $member.sha256 $member.bytes
            }
            Write-AssetJson (Join-Path $evidence 'quarantine-receipt.json') @{
                source=$legacyVersion;quarantine=$quarantine;members=$before
            }
            $recovered = Get-Content -LiteralPath (Join-Path $quarantine 'delivery.json') -Raw | ConvertFrom-Json -AsHashtable
            $recovered.version = 'recovered-v1'
            $recovered.files[0].local_path = Join-Path $quarantine $recovered.files[0].filename
            $recoveryFile = Join-Path $evidence 'quarantine-redelivery.json'
            Write-AssetJson $recoveryFile $recovered
            foreach ($action in 'Receive','Share') {
                $status = if ($action -eq 'Receive') { 'BYTES_VERIFIED' } else { 'SHARED' }
                $null = Invoke-AssetCase "quarantine-redelivery-$action" 'Invoke-AssetPool.ps1' (
                    $baseArguments + @('-Action',$action,'-DeliveryFile',$recoveryFile)) $status
            }
            $quarantineCopy = Join-Path $evidence 'quarantine-snapshot-copy'
            Copy-SnapshotTree $sharedRoot $quarantineCopy $evidence -SkipPartial
            Assert-SnapshotDeliveries $quarantineCopy
            $recoveredReceipt = Join-Path $quarantineCopy 'original/fixture-web-art/recovered-v1/delivery.json'
            if (!(Test-Path -LiteralPath $recoveredReceipt -PathType Leaf)) { throw 'Redelivered version missing from snapshot copy' }
            $fixtureFile = Join-Path $quarantineCopy 'original/fixture-web-art/recovered-v1/chara-hero.png'
            $bytes = [IO.File]::ReadAllBytes($fixtureFile)
            $bytes[-1] = $bytes[-1] -bxor 1
            [IO.File]::WriteAllBytes($fixtureFile,$bytes)
            $damageRejected = $false
            try { Assert-SnapshotDeliveries $quarantineCopy }
            catch { if ($_.Exception.Message -notmatch 'mismatch') { throw }; $damageRejected = $true }
            if (!$damageRejected) { throw 'Damaged recovered member was accepted' }
            [IO.Directory]::Move($quarantine,$legacyVersion)
            foreach ($member in $before) {
                Assert-AssetBytes (Get-SafeAssetPath (Join-Path $legacyVersion $member.path) $legacyVersion) $member.sha256 $member.bytes
            }
            $rollbackBlocked = $false
            try { $null = @(Get-SnapshotFiles $legacyRoot -SkipPartial) }
            catch { if ($_.Exception.Message -notmatch 'Reserved partial directory') { throw }; $rollbackBlocked = $true }
            if (!$rollbackBlocked) { throw 'Rollback did not restore conflict detection' }
            $cases.Add([ordered]@{name='quarantine-recovery-and-damage';pass=$true;receipt=(Join-Path $evidence 'quarantine-receipt.json')})

            $lockName = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData(
                [Text.Encoding]::UTF8.GetBytes('original/fixture-web-art/v1')))
            $lock = [IO.File]::Open((Join-Path $sandbox ".locks/$lockName.lock"),'Open','ReadWrite','None')
            try {
                $null = Invoke-AssetCase 'active-writer' 'Invoke-AssetPool.ps1' ($baseArguments + @('-Action','Share','-DeliveryFile',(Join-Path $evidence 'web-art.json'))) '' 'access|process|进程|访问'
            } finally { $lock.Dispose() }

            $outside = Join-Path $evidence 'outside'
            New-Item -ItemType Directory -Path $outside | Out-Null
            New-Item -ItemType Junction -Path (Join-Path $sandbox 'incoming/web-art/escape') -Target $outside | Out-Null
            $invalid.batch = 'escape'
            $invalid.version = 'v2'
            Write-AssetJson $invalidPath $invalid
            $null = Invoke-AssetCase 'reparse' 'Invoke-AssetPool.ps1' $invalidArgs '' 'Reparse'
            if (@(Get-ChildItem -LiteralPath $outside -Force).Count) { throw 'Path escape wrote outside the sandbox' }
        }
    }

    if ($Phase -in 'Lfs','Worktrees','Recovery','All') {
        $producer = Join-Path $sandbox 'producer'
        $null = Invoke-AssetGit $sandbox @('init','-q',$producer)
        $null = Invoke-AssetGit $producer @('lfs','install','--local','--skip-smudge')
        $null = Invoke-AssetGit $producer @('lfs','track','*.png')
        foreach ($fixture in $fixtures) {
            $entry = $fixture.files[0]
            Copy-VerifiedAsset $entry.local_path (Join-Path $producer $entry.filename) $entry.sha256 $entry.bytes
        }
        $null = Invoke-AssetGit $producer @('add','--','.gitattributes','chara-hero.png','heart.png')
        $null = Invoke-AssetGit $producer @('-c','user.name=Asset fixture','-c','user.email=local-assets@example.invalid','commit','-qm','Asset fixture A')
        $lfsArgs = @('-RepositoryRoot',$producer,'-AssetRoot',$sandbox,'-Ref','HEAD')
        $null = Invoke-AssetCase 'store' 'Invoke-LocalLfs.ps1' ($lfsArgs + @('-Action','InitStore')) 'STORE_READY'
        $null = Invoke-AssetCase 'verify' 'Invoke-LocalLfs.ps1' ($lfsArgs + @('-Action','Verify')) 'CACHE_AND_WORKTREE_VERIFIED'
        $null = Invoke-AssetCase 'publish' 'Invoke-LocalLfs.ps1' ($lfsArgs + @('-Action','Publish')) 'PUBLISHED_AND_READ_BACK'
        $null = Invoke-AssetGit $producer @('config','remote.origin.lfspushurl','https://127.0.0.1:9/prohibited-lfs')
        $null = Invoke-AssetCase 'wrong-endpoint' 'Invoke-LocalLfs.ps1' ($lfsArgs + @('-Action','Publish')) '' 'Unexpected LFS endpoint'
        $null = Invoke-AssetGit $producer @('config','--unset','remote.origin.lfspushurl')
        $first = @(Get-AssetLfsPointers $producer HEAD)[0]
        $sourceObject = Get-AssetLfsObjectPath (Join-Path $producer '.git/lfs/objects') $first.oid
        [IO.File]::Move($sourceObject,"$sourceObject.test-preserved")
        try {
            $null = Invoke-AssetCase 'publish-missing-cache' 'Invoke-LocalLfs.ps1' ($lfsArgs + @('-Action','Publish')) '' 'cannot find|does not exist|找不到|不存在'
        } finally { [IO.File]::Move("$sourceObject.test-preserved",$sourceObject) }

        $consumer = Join-Path $sandbox 'consumer'
        $null = Invoke-AssetGit $sandbox @('clone','--no-local','--no-checkout','--',$producer,$consumer)
        $null = Invoke-AssetGit $consumer @('lfs','install','--local','--skip-smudge')
        $null = Invoke-AssetGit $consumer @('checkout','-q')
        $consumeArgs = @('-RepositoryRoot',$consumer,'-AssetRoot',$sandbox,'-Ref','HEAD','-Action','Hydrate')
        $null = Invoke-AssetCase 'independent-hydrate' 'Invoke-LocalLfs.ps1' $consumeArgs 'HYDRATED'
        $objectPath = Get-AssetLfsObjectPath (Join-Path $sandbox 'lfs-store.git/lfs/objects') $first.oid
        [IO.File]::Move($objectPath,"$objectPath.test-preserved")
        $null = Invoke-AssetCase 'missing-object' 'Invoke-LocalLfs.ps1' $consumeArgs '' 'cannot find|does not exist|找不到|不存在'
        $changed = [IO.File]::ReadAllBytes("$objectPath.test-preserved")
        $changed[-1] = $changed[-1] -bxor 1
        [IO.File]::WriteAllBytes($objectPath,$changed)
        $null = Invoke-AssetCase 'damaged-object' 'Invoke-LocalLfs.ps1' $consumeArgs '' 'mismatch'
        [IO.File]::Move($objectPath,"$objectPath.test-damaged")
        [IO.File]::Move("$objectPath.test-preserved",$objectPath)
        $null = Invoke-AssetCase 'restored-object' 'Invoke-LocalLfs.ps1' $consumeArgs 'HYDRATED'
    }
    if ($Phase -in 'Worktrees','All') {
        $original = [string](Invoke-AssetGit $repo @('rev-parse','HEAD'))
        if (@(Get-AssetLfsPointers $repo $original).Count -lt 2) { throw 'Worktree matrix requires committed runtime pointers' }
        $null = Invoke-AssetCase 'runtime-publish' 'Invoke-LocalLfs.ps1' @(
            '-RepositoryRoot',$repo,'-AssetRoot',$sandbox,'-Ref',$original,'-Action','Publish') 'PUBLISHED_AND_READ_BACK'
        $treeA = Join-Path $sandbox 'runtime-a'
        $treeB = Join-Path $sandbox 'runtime-b'
        $null = Invoke-AssetGit $sandbox @('clone','--no-local','--no-checkout','--',$repo,$treeA)
        $null = Invoke-AssetGit $treeA @('lfs','install','--local','--skip-smudge')
        $null = Invoke-AssetGit $treeA @('checkout','--detach',$original)
        $null = Invoke-AssetGit $treeA @('worktree','add','--detach',$treeB,$original)
        $commonA = [string](Invoke-AssetGit $treeA @('rev-parse','--path-format=absolute','--git-common-dir'))
        $commonB = [string](Invoke-AssetGit $treeB @('rev-parse','--path-format=absolute','--git-common-dir'))
        if ($commonA -cne $commonB) { throw 'Expected one Git common directory' }
        foreach ($tree in @(@($treeA,'a'),@($treeB,'b'))) {
            $null = Invoke-AssetCase "hydrate-$($tree[1])" 'Invoke-LocalLfs.ps1' @(
                '-RepositoryRoot',$tree[0],'-AssetRoot',$sandbox,'-Ref',$original,'-Action','Hydrate') 'HYDRATED'
        }
        $texture = 'apps/rpg-godot/scenes/hud/heart.png'
        $import = "$texture.import"
        $consumerScene = 'apps/rpg-godot/scenes/hud/player_hud.tscn'
        $fileA = Get-SafeAssetPath (Join-Path $treeA $texture) $treeA
        $fileB = Get-SafeAssetPath (Join-Path $treeB $texture) $treeB
        $importA = Get-SafeAssetPath (Join-Path $treeA $import) $treeA
        $importB = Get-SafeAssetPath (Join-Path $treeB $import) $treeB
        $hashA = Get-AssetHash $fileA
        $importHashA = Get-AssetHash $importA
        $variant = Get-SafeAssetPath (Join-Path $treeB 'apps/rpg-godot/scenes/hud/heart-empty.png') $treeB
        [IO.File]::WriteAllBytes($fileB,[IO.File]::ReadAllBytes($variant))
        $bImportText = [IO.File]::ReadAllText($importB)
        if (!$bImportText.Contains('mipmaps/generate=false')) { throw 'Expected initial import settings' }
        [IO.File]::WriteAllText($importB,$bImportText.Replace('mipmaps/generate=false','mipmaps/generate=true'))
        $null = Invoke-AssetGit $treeB @('add','--',$texture,$import)
        $null = Invoke-AssetGit $treeB @('-c','user.name=Asset fixture','-c','user.email=local-assets@example.invalid','commit','-qm','Isolated HUD texture version B')
        $revisionB = [string](Invoke-AssetGit $treeB @('rev-parse','HEAD'))
        $null = Invoke-AssetCase 'publish-b' 'Invoke-LocalLfs.ps1' @(
            '-RepositoryRoot',$treeB,'-AssetRoot',$sandbox,'-Ref',$revisionB,'-Action','Publish') 'PUBLISHED_AND_READ_BACK'
        $hashB = Get-AssetHash $fileB
        $importHashB = Get-AssetHash $importB
        if ($hashA -eq $hashB -or $importHashA -eq $importHashB -or
            (Get-AssetHash $fileA) -ne $hashA -or (Get-AssetHash $importA) -ne $importHashA) {
            throw 'Worktree B did not preserve independent bytes and settings'
        }
        foreach ($tree in $treeA,$treeB) {
            if (!(Select-String -LiteralPath (Join-Path $tree $consumerScene) -SimpleMatch 'res://scenes/hud/heart.png')) {
                throw 'Expected the real HUD consumer'
            }
        }
        $null = Invoke-AssetGit $treeB @('checkout','--detach',$original)
        $null = Invoke-AssetCase 'hydrate-b-back-to-a' 'Invoke-LocalLfs.ps1' @(
            '-RepositoryRoot',$treeB,'-AssetRoot',$sandbox,'-Ref',$original,'-Action','Hydrate') 'HYDRATED'
        if ((Get-AssetHash $fileB) -ne $hashA -or (Get-AssetHash $importB) -ne $importHashA) {
            throw 'Worktree B could not restore version A'
        }
        Write-AssetJson (Join-Path $evidence 'worktree-matrix.json') @{
            a=$original;b=$revisionB;common_dir=$commonA;texture_a=$hashA;texture_b=$hashB
            import_a=$importHashA;import_b=$importHashB;consumer=$consumerScene;restored_to=$original
        }
    }
    if ($Phase -in 'Recovery','All') {
        if (!$BackupTestRoot) { throw 'Recovery verification requires a new BackupTestRoot on the healthy disk' }
        $recoveryRun = New-AssetEvidence $BackupTestRoot
        $backups = Join-Path $recoveryRun 'snapshots'
        $createArgs = @('-Action','Create','-RepositoryRoot',$producer,'-AssetRoot',$sandbox,'-Ref','HEAD',
            '-BackupRoot',$backups,'-SnapshotId','fixture')
        if ($RecoveryInputsRoot) { $createArgs += @('-RecoveryInputsRoot',$RecoveryInputsRoot) }
        $fixtureConfig = Join-Path $producer '.lfsconfig'
        Invoke-AssetGit $producer @('config','--file',$fixtureConfig,'lfs.url','https://127.0.0.1:9/prohibited-lfs') | Out-Null
        Invoke-AssetGit $producer @('add','--','.lfsconfig') | Out-Null
        Invoke-AssetGit $producer @('-c','user.name=Asset fixture','-c','user.email=local-assets@example.invalid','commit','-qm','Rejected fixture endpoint') | Out-Null
        $null = Invoke-AssetCase 'snapshot-wrong-tracked-endpoint' 'Invoke-AssetBackup.ps1' $createArgs '' 'Unapproved tracked LFS endpoint'
        $sourceEndpoint = [Uri]::new((Join-Path $sandbox 'lfs-store.git')).AbsoluteUri
        Invoke-AssetGit $producer @('config','--file',$fixtureConfig,'lfs.url',$sourceEndpoint) | Out-Null
        Invoke-AssetGit $producer @('add','--','.lfsconfig') | Out-Null
        Invoke-AssetGit $producer @('-c','user.name=Asset fixture','-c','user.email=local-assets@example.invalid','commit','-qm','Fixture with isolated tracked endpoint') | Out-Null
        $commit = [string](Invoke-AssetGit $producer @('rev-parse','HEAD'))
        $null = Invoke-AssetCase 'create-snapshot' 'Invoke-AssetBackup.ps1' $createArgs 'SNAPSHOT_CREATED'
        $verifyArgs = @('-Action','Verify','-BackupRoot',$backups,'-SnapshotId','fixture')
        $null = Invoke-AssetCase 'verify-snapshot' 'Invoke-AssetBackup.ps1' $verifyArgs 'SNAPSHOT_VERIFIED'
        $fixtureSnapshot = Join-Path $backups 'fixture'
        $restoreEvidence = Join-Path $recoveryRun 'restore-log'
        $restoreArgs = @('-Action','Restore','-BackupRoot',$backups,'-SnapshotId','fixture','-RestoreRoot',
            (Join-Path $recoveryRun 'restored'),'-EvidenceRoot',$restoreEvidence)
        Push-Location -LiteralPath $fixtureSnapshot
        try {
            & pwsh -NoProfile -File 'restore-tools/Invoke-AssetBackup.ps1' @restoreArgs *> (Join-Path $recoveryRun 'restore.log')
            $restoreExit = $LASTEXITCODE
        } finally { Pop-Location }
        $restored = Get-Content -LiteralPath (Join-Path $restoreEvidence 'result.json') -Raw | ConvertFrom-Json
        $restoredOk = $restoreExit -eq 0 -and $restored.status -eq 'RESTORED'
        $cases.Add([ordered]@{name='healthy-disk-restore';exit=$restoreExit;status=$restored.status;pass=$restoredOk;evidence=$restoreEvidence})
        if (!$restoredOk) { throw 'Independent healthy-disk restore failed' }
        $restoredStoreEndpoint = [Uri]::new((Join-Path $restored.pool 'lfs-store.git')).AbsoluteUri
        $restoredConfigHash = Get-AssetHash (Join-Path $restored.repository '.lfsconfig')
        if ($restored.commit -cne $commit -or $restoredConfigHash -cne (Get-AssetHash $fixtureConfig) -or
            (Invoke-AssetGit $restored.repository @('config','--local','--get','lfs.url')) -cne $restoredStoreEndpoint) {
            throw 'Restored commit, original endpoint identity or local store override differs'
        }
        $null = Invoke-AssetCase 'verify-restored-fixture' 'Invoke-LocalLfs.ps1' @(
            '-Action','Verify','-RepositoryRoot',$restored.repository,'-AssetRoot',$restored.pool,'-Ref',$commit
        ) 'CACHE_AND_WORKTREE_VERIFIED'
        New-Item -ItemType Directory -Path (Join-Path $backups 'unfinished') | Out-Null
        $null = Invoke-AssetCase 'unfinished-snapshot' 'Invoke-AssetBackup.ps1' @(
            '-Action','Verify','-BackupRoot',$backups,'-SnapshotId','unfinished') '' 'Incomplete snapshot'
        $small = Join-Path $fixtureSnapshot 'restore-tools/LocalAssets.Common.psm1'
        [IO.File]::Move($small,"$small.saved")
        $modified = [IO.File]::ReadAllBytes("$small.saved")
        $modified[-1] = $modified[-1] -bxor 1
        [IO.File]::WriteAllBytes($small,$modified)
        $null = Invoke-AssetCase 'tampered-snapshot' 'Invoke-AssetBackup.ps1' $verifyArgs '' 'mismatch'
        [IO.File]::Move($small,(Join-Path $recoveryRun 'tampered-module.bin'))
        [IO.File]::Move("$small.saved",$small)
        $null = Invoke-AssetCase 'verify-repaired-fixture' 'Invoke-AssetBackup.ps1' $verifyArgs 'SNAPSHOT_VERIFIED'
    }
    $summary.status = 'PASS'
} finally {
    Write-AssetJson (Join-Path $evidence 'summary.json') $summary
}
