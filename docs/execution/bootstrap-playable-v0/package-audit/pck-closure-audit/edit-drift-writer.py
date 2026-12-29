from pathlib import Path
p=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-closure-audit\write-staging-drift-brief.py')
s=p.read_text(encoding='utf-8')
old='project.godot diff summary: stage serialization omits the default window/stretch/scale_mode="fractional" line; ui_accept/ui_cancel action sections are reordered in the file, with extracted section contents byte-identical; locale/translations_pot_files adds the in-project res://dialogues/frm_jin_dongbao.dialogue source (tracked at the source commit).'
new='Redacted project.godot diff facts: stage omits the default window/stretch/scale_mode="fractional". ui_accept/ui_cancel already exist in Git at later positions (around lines 115/123) and are relocated earlier by stage serialization (around lines 83/91); extracted action sections are byte-identical, so no binding was added and no input behavior changed. The only added POT source is the already tracked res://dialogues/frm_jin_dongbao.dialogue; Dialogue Manager plugin.gd lines 387-404 appends cached dialogue files missing from the configured POT list, then saves ProjectSettings.'
assert old in s
s=s.replace(old,new)
old2="'No input binding values or dialogue contents are duplicated in this brief.',"
new2="'Sanitized diff excerpt: source has window/stretch/scale_mode=\"fractional\"; stage omits it as the default. Source ui_accept/ui_cancel sections at about 115/123 move to stage about 83/91 with identical section bytes. Source POT suffix is frm_ch0001_family_meeting.dialogue; stage suffix adds frm_jin_dongbao.dialogue.',\n'No input binding values or dialogue contents are duplicated in this brief.',"
assert old2 in s
s=s.replace(old2,new2)
p.write_text(s,encoding='utf-8')
