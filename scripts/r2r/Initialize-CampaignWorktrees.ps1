#requires -Version 5.1
<#
.SYNOPSIS
  Non-destructive bootstrap of five independent R2R Campaign Git worktrees.
.DESCRIPTION
  Fetch existing Campaign branches, verify the accepted ancestor and exact
  fetched remote tip, and create/check each separate working tree. Does NOT
  create Codex chats,
  spawn agents, modify the current main checkout, delete work, merge PRs,
  download models, run Godot, grant permissions, or publish content.
  On an existing destination, refuses to overwrite unexpected files.
  Actual execution on the user's Windows machine is required.
.EXAMPLE
  pwsh -NoProfile -File .\scripts\r2r\Initialize-CampaignWorktrees.ps1
.EXAMPLE
  pwsh -NoProfile -File .\scripts\r2r\Initialize-CampaignWorktrees.ps1 -Campaigns GAME-I,GAME-P -PlanOnly
#>
[CmdletBinding()]
param(
  [string]$ReposRoot = 'D:\Dev\Repos',
  [string]$WorktreesRoot = '',
  [ValidateSet('GAME-I','GAME-P','GAME-C','GAME-V','BOOK-D')]
  [string[]]$Campaigns = @('GAME-I','GAME-P','GAME-C','GAME-V','BOOK-D'),
  [switch]$PlanOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw 'Git is not available in this shell. No worktree was created.'
}
if ([string]::IsNullOrWhiteSpace($WorktreesRoot)) {
  $WorktreesRoot = Join-Path $ReposRoot '_campaign-worktrees'
}
$ReposRoot = [System.IO.Path]::GetFullPath($ReposRoot)
$WorktreesRoot = [System.IO.Path]::GetFullPath($WorktreesRoot)

# A branch belongs to ONE stable repo/worktree. No branch may appear twice.
# Game base is the actual W5 Draft PR #54 functional HEAD, not old main.
# Book base is the S0/S1/S2/S3 R2R planning PR #39, not old main.
$specs = @(
  @{
    Id='GAME-I'; Repo='ai-adult-game'; Branch='campaign/r2r-game-integration-20261022';
    Relative='ai-game/integration'; Base='daf33e220e4762b8dfefdc3dbc2065ca70743019'
  },
  @{
    Id='GAME-P'; Repo='ai-adult-game'; Branch='campaign/r2r-game-playable-20261022';
    Relative='ai-game/playable'; Base='daf33e220e4762b8dfefdc3dbc2065ca70743019'
  },
  @{
    Id='GAME-C'; Repo='ai-adult-game'; Branch='campaign/r2r-game-character-20261022';
    Relative='ai-game/character'; Base='daf33e220e4762b8dfefdc3dbc2065ca70743019'
  },
  @{
    Id='GAME-V'; Repo='ai-adult-game'; Branch='campaign/r2r-game-presentation-20261022';
    Relative='ai-game/presentation'; Base='daf33e220e4762b8dfefdc3dbc2065ca70743019'
  },
  @{
    Id='BOOK-D'; Repo='book-dissect'; Branch='campaign/r2r-book-export-20261022';
    Relative='book/source-export'; Base='8d235a91891222902a67f84fe565564b385f36c5'
  }
)

function Invoke-GitChecked {
  param([string]$Repo, [string[]]$GitArguments)
  $output = & git -C $Repo @GitArguments 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw ("git -C '{0}' {1} failed (exit {2}): {3}" -f
      $Repo, ($GitArguments -join ' '), $LASTEXITCODE, ($output -join '; '))
  }
  return ($output -join "`n").Trim()
}
function Test-GitSuccess {
  param([string]$Repo, [string[]]$GitArguments)
  & git -C $Repo @GitArguments 1>$null 2>$null
  return ($LASTEXITCODE -eq 0)
}
function Get-GitTipRelation {
  param([string]$Repo, [string]$RemoteTip, [string]$LocalRef)
  # rev-list reports commits unique to the left (remote/behind) and right (local/ahead).
  $counts = Invoke-GitChecked -Repo $Repo -GitArguments @(
    'rev-list','--left-right','--count',("{0}...{1}" -f $RemoteTip,$LocalRef))
  $parts = $counts -split '\s+'
  if ($parts.Count -ne 2) {
    throw "Could not parse Git tip comparison for $LocalRef against $RemoteTip in $Repo."
  }
  return [pscustomobject]@{
    Behind = [int]$parts[0]
    Ahead = [int]$parts[1]
  }
}
function Assert-ExactFetchedTip {
  param(
    [string]$Repo,
    [string]$LocalRef,
    [string]$RemoteTip,
    [string]$Campaign,
    [string]$Description,
    [switch]$RequireClean
  )
  if ($RequireClean) {
    $worktreeState = Invoke-GitChecked -Repo $Repo -GitArguments @(
      'status','--porcelain','--untracked-files=all')
    if (-not [string]::IsNullOrWhiteSpace($worktreeState)) {
      throw "Campaign $Campaign $Description has uncommitted or untracked changes; preserving them and refusing verification."
    }
  }
  $localHead = Invoke-GitChecked -Repo $Repo -GitArguments @('rev-parse',($LocalRef + '^{commit}'))
  $relation = Get-GitTipRelation -Repo $Repo -RemoteTip $RemoteTip -LocalRef $LocalRef
  if ($localHead -ne $RemoteTip) {
    throw ("Campaign {0} {1} does not match fetched origin tip {2} (behind={3}, ahead={4}); no reset, checkout, or merge was attempted." -f
      $Campaign, $Description, $RemoteTip, $relation.Behind, $relation.Ahead)
  }
  return $localHead
}

Write-Host ('R2R Campaign bootstrap mode: {0}' -f $(if ($PlanOnly) {'PLAN ONLY'} else {'CREATE / VERIFY'}))
Write-Host ('Repo root: {0}' -f $ReposRoot)
Write-Host ('Worktree root: {0}' -f $WorktreesRoot)

foreach ($id in $Campaigns) {
  $c = $specs | Where-Object { $_.Id -eq $id } | Select-Object -First 1
  if ($null -eq $c) { throw "Unknown Campaign: $id" }
  $repo = Join-Path $ReposRoot $c.Repo
  $destination = Join-Path $WorktreesRoot $c.Relative
  $ref = "refs/remotes/origin/$($c.Branch)"
  if (-not (Test-Path -LiteralPath $repo -PathType Container)) {
    throw "Local repository is missing: $repo. No clone/download is performed."
  }
  [void](Invoke-GitChecked -Repo $repo -GitArguments @('rev-parse','--show-toplevel'))
  if ($PlanOnly) {
    Write-Host ("PLAN {0}: {1} -> {2}, requires ancestor {3}" -f
      $id, $c.Branch, $destination, $c.Base)
    continue
  }

  # Git fetch does not reset the checked-out source branch or touch its working files.
  [void](Invoke-GitChecked -Repo $repo -GitArguments @(
    'fetch','--no-tags','origin',("+refs/heads/{0}:refs/remotes/origin/{0}" -f $c.Branch)))
  if (-not (Test-GitSuccess -Repo $repo -GitArguments @('cat-file','-e',($c.Base + '^{commit}')))) {
    throw "Expected ancestor commit unavailable for $id ($($c.Base)); verify the correct repository."
  }
  if (-not (Test-GitSuccess -Repo $repo -GitArguments @('merge-base','--is-ancestor',$c.Base,$ref))) {
    throw "Campaign $id remote branch does not include its approved baseline. Refuse to create worktree."
  }
  $remoteHead = Invoke-GitChecked -Repo $repo -GitArguments @('rev-parse',($ref + '^{commit}'))

  if (Test-Path -LiteralPath $destination) {
    # Never overwrite a folder just because its name looks like a worktree.
    if (-not (Test-Path -LiteralPath (Join-Path $destination '.git'))) {
      throw "Destination exists but is not a Git worktree; refusing overwrite: $destination"
    }
    $already = Invoke-GitChecked -Repo $destination -GitArguments @('branch','--show-current')
    if ($already -ne $c.Branch) {
      throw "Worktree at $destination is on '$already', expected '$($c.Branch)'. Refusing change."
    }
    [void](Assert-ExactFetchedTip -Repo $destination -LocalRef 'HEAD' -RemoteTip $remoteHead `
      -Campaign $id -Description 'existing worktree' -RequireClean)
    Write-Host ("PRESENT {0}: {1}" -f $id, $destination)
  } else {
    $localBranchRef = "refs/heads/$($c.Branch)"
    $hasLocalBranch = Test-GitSuccess -Repo $repo -GitArguments @(
      'show-ref','--verify','--quiet',$localBranchRef)
    if ($hasLocalBranch) {
      # Never attach a stale local branch and then report success just because its old base is present.
      [void](Assert-ExactFetchedTip -Repo $repo -LocalRef $localBranchRef -RemoteTip $remoteHead `
        -Campaign $id -Description 'local branch')
    }
    $parent = Split-Path -Parent $destination
    if (-not (Test-Path -LiteralPath $parent)) {
      New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    if ($hasLocalBranch) {
      [void](Invoke-GitChecked -Repo $repo -GitArguments @('worktree','add',$destination,$c.Branch))
    } else {
      [void](Invoke-GitChecked -Repo $repo -GitArguments @(
        'worktree','add','--track','-b',$c.Branch,$destination,("origin/{0}" -f $c.Branch)))
    }
    Write-Host ("CREATED {0}: {1}" -f $id, $destination)
  }

  $head = Invoke-GitChecked -Repo $destination -GitArguments @('rev-parse','HEAD')
  $current = Invoke-GitChecked -Repo $destination -GitArguments @('branch','--show-current')
  if ($current -ne $c.Branch) { throw "Campaign $id wrong local branch after worktree creation" }
  [void](Assert-ExactFetchedTip -Repo $destination -LocalRef 'HEAD' -RemoteTip $remoteHead `
    -Campaign $id -Description 'worktree' -RequireClean)
  if (-not (Test-GitSuccess -Repo $destination -GitArguments @('merge-base','--is-ancestor',$c.Base,'HEAD'))) {
    throw "Campaign $id current HEAD does not contain required approved baseline."
  }
  Write-Host ("VERIFIED {0}: branch={1} head={2} remote={3} relation=up-to-date clean=true" -f
    $id, $current, $head, $remoteHead)
  if ($id -eq 'BOOK-D') {
    Write-Host '  BOOK-D tasks will be dispatched directly by the ONE Codex orchestrator.'
  } else {
    Write-Host '  The ONE Codex orchestrator will spawn/launch the Campaign executor automatically.'
  }
}
Write-Host 'This script prepares isolated worktrees ONLY. The calling ONE Codex orchestrator is responsible for spawning child sessions.'
