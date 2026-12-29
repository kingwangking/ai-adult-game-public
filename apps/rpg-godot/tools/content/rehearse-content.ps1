<#
.SYNOPSIS
Rehearses a new technical event, map layout, and score using old assets in a fresh isolated copy.
.DESCRIPTION
Reuses run-regressions for snapshot/import and a baseline binding check. Only the
isolated snapshot registers the synthetic event; no new story is added to source.
Outputs generation receipts, elapsed times, core hashes, and a runtime journey.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path,
    [string]$GodotExe = $env:GODOT_EXE,
    [string]$SourceCommit,
    [string]$OpeningArtRoot = $env:GV001_OPENING_ART_ROOT,
    [ValidateRange(0,3)][int]$Variant = 0
)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $EvidenceRoot) { throw 'EvidenceRoot must be new.' }
$source = (Resolve-Path -LiteralPath $ProjectPath).Path
$evidence = [IO.Path]::GetFullPath($EvidenceRoot)
if ($evidence.StartsWith($source.TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { throw 'Evidence must be outside the source project.' }
New-Item -ItemType Directory -Path $evidence | Out-Null
$sourceArguments = @{}
if ($SourceCommit) {
    if ($SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'SourceCommit must be the full frozen source revision.' }
    $sourceArguments.SourceCommit = $SourceCommit
}
& (Join-Path $PSScriptRoot '../test/run-regressions.ps1') @sourceArguments -ProjectPath $source -GodotExe $GodotExe -OpeningArtRoot $OpeningArtRoot -Suite Opening -Case performance-binding -EvidenceRoot (Join-Path $evidence 'baseline')
if ($LASTEXITCODE -ne 0) { throw 'Baseline binding regression failed.' }
$sandbox = Join-Path $evidence 'baseline/first-import-project'
if (!(Test-Path (Join-Path $sandbox 'project.godot'))) { throw 'Baseline did not create the expected isolated snapshot.' }
function Get-CoreHashes {
    $hashes = [ordered]@{}
    Get-ChildItem -LiteralPath @((Join-Path $sandbox 'scripts'),(Join-Path $sandbox 'scenes')) -Filter '*.gd' -Recurse | Sort-Object FullName | ForEach-Object {
        $hashes[$_.FullName.Substring($sandbox.Length)] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
    return $hashes
}
$before = Get-CoreHashes
$contentBefore = @{}
Get-ChildItem -LiteralPath $sandbox -Recurse -File | Where-Object { $_.Extension -in @('.tres','.tscn','.json') -and $_.FullName -notmatch '[\\/]\.godot[\\/]' } | ForEach-Object {
    $contentBefore[$_.FullName.Substring($sandbox.Length)] = (Get-FileHash -LiteralPath $_.FullName).Hash
}
$steps = [Collections.Generic.List[object]]::new()
function Invoke-ConfigurationStep([string]$Name, [scriptblock]$Operation) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    & $Operation
    $timer.Stop()
    $steps.Add([ordered]@{step=$Name; elapsed_seconds=$timer.Elapsed.TotalSeconds; mode='SCRIPTED_CONFIGURATION'})
}
function Invoke-AuthorStep([string]$Name, [string[]]$ContentArguments) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $priorArtRoot = $env:OPENING_ART_ROOT
    $priorWalkRoot = $env:OPENING_WALK_ART_ROOT
    try {
        $env:OPENING_ART_ROOT = $OpeningArtRoot
        $env:OPENING_WALK_ART_ROOT = $OpeningArtRoot
        & (Join-Path $PSScriptRoot 'Invoke-ContentAuthor.ps1') -ProjectPath $sandbox -GodotExe $GodotExe -EvidenceRoot (Join-Path $evidence $Name) -Arguments $ContentArguments
        if ($LASTEXITCODE -ne 0) { throw "Author step failed: $Name" }
    } finally { $env:OPENING_ART_ROOT = $priorArtRoot; $env:OPENING_WALK_ART_ROOT = $priorWalkRoot }
    $timer.Stop()
    $steps.Add([ordered]@{ step=$Name; elapsed_seconds=$timer.Elapsed.TotalSeconds })
}
$root = 'res://content/production/rehearsal/'
$suffix = if ($Variant -eq 0) { '' } else { "_u$Variant" }
$eventId = "frm_event_production_rehearsal$suffix"
$storyFlag = "frm.story.production_rehearsal.observed$suffix"
$mapId = "frm_map_content_production_rehearsal$suffix"
Invoke-AuthorStep '01-event' @('action=event-add','source=res://resources/story/approved_story_events.tres',"output=${root}host-events.tres","event=$eventId","flag=$storyFlag")
# This explicit install occurs ONLY in the freshly created evidence snapshot.
Invoke-ConfigurationStep '01-install-isolated-event' { Copy-Item -LiteralPath (Join-Path $sandbox 'content/production/rehearsal/host-events.tres') -Destination (Join-Path $sandbox 'resources/story/approved_story_events.tres') }
$patch = Join-Path $sandbox 'content/production/rehearsal/anchors.json'
$dx = $Variant * 12
Invoke-ConfigurationStep '01-write-anchor-patch' { @{player_entry=@((124+$dx),448);arrival=@((112+$dx),442);event=@((180+$dx),448);message=@((220+$dx),420);return=@(872,448)} | ConvertTo-Json -Compress | Set-Content -LiteralPath $patch -Encoding utf8 }
$mapArguments = @('action=clone','source=res://resources/maps/production/frm/content_map_a.tres',"output=${root}map-profile.tres","patch=${root}anchors.json","event=$eventId","map=$mapId","title=新地图接入技术演练$suffix",'route_marker=ContentMapArrivalB')
if ($Variant -gt 0) {
    $oldFiles = @('GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png','GCH-OPEN-01-B1-01-HANLI-AGE10-rear-idle-candidate-a-ART-PROVISIONAL.png','20261029-hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.png')
    Invoke-AuthorStep '01a-source' @('action=clone','source=res://resources/art_bindings/home-yard-source.tres',"output=${root}surface-source.tres","identity=rehearsal_surface$suffix",("file_name="+$oldFiles[$Variant-1]),'refresh_source=true')
    $actorText = if ($Variant -ge 2) { @'
[node name="ConfiguredActor" type="AnimatedSprite2D" parent="."]
position = Vector2(480, 330)
script = ExtResource("3_actor")
binding = ExtResource("4_frames")
foot_pivot = Vector2(159, 699)
display_height = 48.0
'@ } else { '' }
    $framesName = if ($Variant -eq 2) { 'town-idle' } else { 'home-walk' }
    if ($Variant -eq 2) { $actorText = $actorText.Replace('Vector2(159, 699)', 'Vector2(160, 950)') }
    $presentation = @'
[gd_scene load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/frm/reuse/frm_art_surface.gd" id="1_surface"]
[ext_resource type="Resource" path="res://content/production/rehearsal/surface-source.tres" id="2_source"]
[ext_resource type="Script" path="res://scripts/frm/reuse/frm_art_actor.gd" id="3_actor"]
[ext_resource type="Resource" path="res://resources/art_bindings/home-walk-frames.tres" id="4_frames"]
[node name="ConfiguredMap" type="Node2D"]
[node name="SourceSurface" type="Node2D" parent="."]
script = ExtResource("1_surface")
source = ExtResource("2_source")
'@
    $presentation = $presentation.Replace('home-walk-frames.tres', "$framesName-frames.tres")
    Invoke-ConfigurationStep '01-create-native-presentation' { [IO.File]::WriteAllText((Join-Path $sandbox 'content/production/rehearsal/presentation.tscn'), $presentation + "`n" + $actorText) }
    $mapArguments += @("scene=${root}presentation.tscn","route_scene=${root}map-peer.tscn")
    Invoke-AuthorStep '02a-peer-profile' @('action=clone','source=res://content/production/type-engine/map-b.tres',"output=${root}peer-profile.tres","map=frm_map_content_production_peer$suffix","title=同批第二地图$suffix","scene=${root}presentation.tscn","route_scene=${root}map.tscn",'route_marker=ContentMapArrivalA')
    Invoke-AuthorStep '02b-peer-map' @('action=map-variant','source=res://scenes/levels/frm_content_map.tscn',"profile=${root}peer-profile.tres","output=${root}map-peer.tscn")
} else { $mapArguments += 'route_scene=res://content/production/type-engine/map-b.tscn' }
Invoke-AuthorStep '02-map-profile' $mapArguments
Invoke-AuthorStep '03-map' @('action=map-variant','source=res://scenes/levels/frm_content_map.tscn',"profile=${root}map-profile.tres","output=${root}map.tscn")
$scoreTemplate = if ($Variant -eq 2) { 'formula-assessment' } else { 'first-layer-recovery' }
$stageTemplate = if ($Variant -eq 2) { 'frm_formula_assessment' } else { 'frm_first_layer_recovery' }
Invoke-AuthorStep '04-score' @('action=clone',"source=res://resources/performances/scores/$scoreTemplate.tres","output=${root}score.tres","event=$eventId","map=$mapId","return_label=返回技术预览地图$suffix")
Invoke-AuthorStep '05-stage' @('action=stage-variant',"source=res://scenes/nps/$stageTemplate.tscn","score=${root}score.tres","output=${root}stage.tscn")
if ($Variant -eq 3) {
    Invoke-AuthorStep '05a-second-score' @('action=clone',"source=${root}score.tres","output=${root}score-second.tres",'return_label=第二段技术表现结束')
    Invoke-AuthorStep '05b-second-stage' @('action=stage-variant',"source=res://scenes/nps/$stageTemplate.tscn","score=${root}score-second.tres","output=${root}stage-second.tscn")
}
foreach ($edition in @('technical','replacement')) {
    $editionOutput = if ($Variant -eq 3) { "${root}$edition-first.tres" } else { "${root}$edition.tres" }
    Invoke-AuthorStep "06-$edition" @('action=clone',"source=res://resources/performances/first-layer-recovery-$edition.tres","output=$editionOutput","event=$eventId","identity=rehearsal-$edition$suffix-v1","scene=${root}stage.tscn")
    if ($Variant -eq 3) {
        $media = if ($edition -eq 'technical') { 'paper' } else { 'paper-alternative' }
        Invoke-AuthorStep "06a-$edition-sequence" @('action=clone',"source=$editionOutput","output=${root}$edition.tres","append_stage=${root}stage-second.tscn",'append_stage_id=technical_second',"append_media=res://resources/performances/$media.tres")
    }
}
Invoke-AuthorStep '07-route' @('action=route-add','source=res://resources/performances/presentation-routes.tres',"output=${root}routes.tres","event=$eventId","map=$mapId","scene=${root}stage.tscn","technical=${root}technical.tres","replacement=${root}replacement.tres",'title=内容生产技术演练','source_label=旧资产技术实例 · 非正式剧情','button_name=ReplayProductionRehearsal')
Invoke-ConfigurationStep '07-install-isolated-route' { Copy-Item -LiteralPath (Join-Path $sandbox 'content/production/rehearsal/routes.tres') -Destination (Join-Path $sandbox 'resources/performances/presentation-routes.tres') }
Invoke-AuthorStep '08-preflight' @('action=validate',"source=${root}routes.tres")
$batchText = @'
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/content/production_batch.gd" id="1"]
[resource]
script = ExtResource("1")
batch_id = "production_rehearsal"
roots = Array[String](["res://content/production/rehearsal/technical.tres", "res://content/production/rehearsal/replacement.tres"])
entry_scenes = Array[String](["res://content/production/rehearsal/map.tscn"])
'@
Invoke-ConfigurationStep '08-create-native-batch' { [IO.File]::WriteAllText((Join-Path $sandbox 'content/production/rehearsal/batch.tres'), $batchText) }
Invoke-AuthorStep '09-batch-preflight' @('action=validate-batch',"source=${root}batch.tres")
. (Join-Path $PSScriptRoot '../r2r/process-capture.ps1')
. (Join-Path $PSScriptRoot 'content-process-evidence.ps1')
$envBefore = @{}
try {
    foreach ($entry in @{ APPDATA='appdata'; LOCALAPPDATA='localappdata'; TEMP='temp'; TMP='temp' }.GetEnumerator()) {
        $envBefore[$entry.Key] = [Environment]::GetEnvironmentVariable($entry.Key, 'Process')
        $directory = Join-Path $evidence ('journey/' + $entry.Value)
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
        [Environment]::SetEnvironmentVariable($entry.Key, $directory, 'Process')
    }
    foreach ($name in @('OPENING_ART_ROOT','OPENING_WALK_ART_ROOT','OPENING_ART_TRIAL')) { $envBefore[$name]=[Environment]::GetEnvironmentVariable($name,'Process') }
    $env:OPENING_ART_ROOT=$OpeningArtRoot
    $env:OPENING_WALK_ART_ROOT=$OpeningArtRoot
    $env:OPENING_ART_TRIAL='1'
    $journey = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--headless','--path',$sandbox,'--scene','res://tests/nps/content_journey_runner.tscn','--',"variant=$Variant") -StdoutPath (Join-Path $evidence 'journey/stdout.log') -StderrPath (Join-Path $evidence 'journey/stderr.log') -TimeoutSeconds 90
    $reader = Invoke-R2RLoggedProcess -FilePath $GodotExe -Arguments @('--headless','--path',$sandbox,'--scene','res://tests/nps/content_journey_runner.tscn','--','phase=read',"variant=$Variant") -StdoutPath (Join-Path $evidence 'journey/reader.stdout.log') -StderrPath (Join-Path $evidence 'journey/reader.stderr.log') -TimeoutSeconds 30
} finally {
    foreach ($key in $envBefore.Keys) { [Environment]::SetEnvironmentVariable($key, $envBefore[$key], 'Process') }
}
$text = $journey.Stdout + "`n" + $journey.Stderr
$readerText = $reader.Stdout + "`n" + $reader.Stderr
$journeyDiagnostics = Get-ContentProcessDiagnostics $text
$readerDiagnostics = Get-ContentProcessDiagnostics $readerText
$after = Get-CoreHashes
$changed = @(@($before.Keys) + @($after.Keys) | Sort-Object -Unique | Where-Object { $before[$_] -ne $after[$_] })
$contentEdits = @(Get-ChildItem -LiteralPath $sandbox -Recurse -File | Where-Object { $_.Extension -in @('.tres','.tscn','.json') -and $_.FullName -notmatch '[\\/]\.godot[\\/]' } | ForEach-Object {
    $relative = $_.FullName.Substring($sandbox.Length)
    $digest = (Get-FileHash -LiteralPath $_.FullName).Hash
    if ($contentBefore[$relative] -ne $digest) {
        [ordered]@{path=$relative; classification=$(if($_.Extension -eq '.tscn'){'C1'}elseif($relative -in @('\resources\story\approved_story_events.tres','\resources\performances\presentation-routes.tres')){'C2'}else{'C0'}); before_sha256=$contentBefore[$relative]; after_sha256=$digest}
    }
})
$ok = $journey.Finished -and $journey.ExitCodeCaptured -and $journey.ExitCode -eq 0 -and !$journey.TimedOut -and $text -notmatch 'SCRIPT ERROR:|Parse Error:|Compile Error:|CONTENT_JOURNEY_FAIL' -and $text -match 'CONTENT_JOURNEY_RESULT checks=\d+ failures=0' -and $changed.Count -eq 0
$ok = $ok -and $reader.Finished -and $reader.ExitCodeCaptured -and $reader.ExitCode -eq 0 -and !$reader.TimedOut -and $readerText -notmatch 'SCRIPT ERROR:|Parse Error:|Compile Error:|CONTENT_JOURNEY_FAIL' -and $readerText -match 'CONTENT_JOURNEY_READ_RESULT checks=\d+ failures=0'
$ok = $ok -and $journeyDiagnostics.UnexpectedDiagnostics.Count -eq 0 -and $readerDiagnostics.UnexpectedDiagnostics.Count -eq 0
[ordered]@{ ok=$ok; fixture_only=$true; variant=$Variant; event_id=$eventId; map_id=$mapId; source_commit=$SourceCommit; active_operator_minutes=$null; operator='SCRIPTED_AUTHOR_REHEARSAL_NOT_INDEPENDENT_OPERATOR'; project=$sandbox; core_files_modified=$changed; content_edits=$contentEdits; cost=[ordered]@{K=@($changed | Where-Object { $_ -match '^[\\/]scripts[\\/]' }).Count; L=@($changed | Where-Object { $_ -match '^[\\/]scenes[\\/]' }).Count; scripted_steps=$steps.Count; tool_elapsed_seconds=($steps.elapsed_seconds | Measure-Object -Sum).Sum; active_operator_minutes=$null}; generation_steps=$steps; core_hashes=$after; journey_exit=$journey.ExitCode; fresh_process_exit=$reader.ExitCode; journey_diagnostics=$journeyDiagnostics; reader_diagnostics=$readerDiagnostics; source_project=$source } | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $evidence 'rehearsal.json') -Encoding utf8
if (!$ok) { throw "Rehearsal failed: $evidence/rehearsal.json" }
Write-Output "CONTENT_REHEARSAL_RESULT status=PASS core_files_modified=0 fixture_only=true evidence=$evidence"
