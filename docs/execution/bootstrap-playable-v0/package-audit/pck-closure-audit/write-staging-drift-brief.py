from pathlib import Path
import hashlib, subprocess
root=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026')
closure=root/'pck-closure-audit'
stage=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\work\project')
repo=r'C:\Users\LOCAL_USER\.codex\worktrees\bootstrap-playable-v0\ai-adult-game'
commit='26136d2ef8d48dd336904d3771620c29c8c7806c'
sha=lambda b:hashlib.sha256(b).hexdigest()
source_project=(closure/'source-project.godot').read_bytes(); stage_project=(stage/'project.godot').read_bytes()
source_csv=subprocess.check_output(['git','-C',repo,'show',f'{commit}:apps/rpg-godot/local/translations.csv'])
stage_csv=(stage/'local/translations.csv').read_bytes()
project_text=(source_project+bytes([10])+stage_project).decode('utf-8',errors='replace').lower()
# Count only high-confidence markers in these two project files; do not output matched values.
drive_hits=sum(project_text.count(chr(65+i)+':'+chr(92)) for i in range(26))
path_hits=sum(project_text.count(s) for s in ('/users/','/home/','/mnt/','/workspace/'))
credential_hits=sum(project_text.count(s) for s in ('api_key','api-key','secret=','secret:', 'password=','password:', 'authorization=','authorization:', 'private_key=','private_key:'))
source_norm=source_csv.replace(bytes([13,10]),bytes([10]))
stage_norm=stage_csv.replace(bytes([13,10]),bytes([10]))
import_text=(stage/'local/translations.csv.import').read_text(encoding='utf-8')
tracked_pot=subprocess.run(['git','-C',repo,'cat-file','-e',f'{commit}:apps/rpg-godot/dialogues/frm_jin_dongbao.dialogue'],capture_output=True).returncode==0
lines=[
'Staging-vs-Git project/translation drift (sanitized evidence)',
f'source_commit={commit}',
f'project.godot source bytes={len(source_project)} sha256={sha(source_project)}; Git blob SHA-1=97fb7e987a65d5d4867ee6f3af372793b89cb918',
f'project.godot stage bytes={len(stage_project)} sha256={sha(stage_project)}; net_bytes={len(stage_project)-len(source_project):+d}',
'Redacted project.godot diff facts: stage omits the default window/stretch/scale_mode="fractional". ui_accept/ui_cancel already exist in Git at later positions (around lines 115/123) and are relocated earlier by stage serialization (around lines 83/91); extracted action sections are byte-identical, so no binding was added and no input behavior changed. The only added POT source is the already tracked res://dialogues/frm_jin_dongbao.dialogue; Dialogue Manager plugin.gd lines 387-404 appends cached dialogue files missing from the configured POT list, then saves ProjectSettings.',
'Sanitized diff excerpt: source has window/stretch/scale_mode="fractional"; stage omits it as the default. Source ui_accept/ui_cancel sections at about 115/123 move to stage about 83/91 with identical section bytes. Source POT suffix is frm_ch0001_family_meeting.dialogue; stage suffix adds frm_jin_dongbao.dialogue.',
'No input binding values or dialogue contents are duplicated in this brief.',
f'project.godot-only scan counts: drive-root markers={drive_hits}; workstation/POSIX-root markers={path_hits}; high-confidence credential assignment markers={credential_hits}. Scope is source/stage project.godot only, not the entire PCK.',
f'translations.csv source bytes={len(source_csv)} sha256={sha(source_csv)}; stage bytes={len(stage_csv)} sha256={sha(stage_csv)}; LF-normalized_equal={source_norm==stage_norm}; source LF count={source_csv.count(bytes([10]))}, stage LF count={stage_csv.count(bytes([10]))}.',
'Actual stage importer recipe in local/translations.csv.import: importer=csv_translation; source_file=res://local/translations.csv; outputs=res://local/translations.it.translation, res://local/translations.en.translation, res://local/translations.zh_CN.translation; compress=1; delimiter=0; unescape_keys=false; unescape_translations=true.',
'Each PCK language .translation output resolves through that tracked CSV and generated .import recipe; the Git-committed .translation blobs are not byte-identical to the staged/imported outputs. The current PCK output hashes/sizes are in pck-resource-listing.tsv. Translation row text is omitted.',
'PCK project.binary is export-generated from the staged project settings. Neither project.godot nor language outputs are claimed byte-identical to their original Git blobs.',
f'new_dialogue_source_tracked_at_source_commit={tracked_pot}',
]
out=closure/'staging-drift-brief.txt'
out.write_text(chr(10).join(lines)+chr(10),encoding='utf-8')
print(out)
print(out.read_text(encoding='utf-8'))
print('SHA256='+sha(out.read_bytes()))
