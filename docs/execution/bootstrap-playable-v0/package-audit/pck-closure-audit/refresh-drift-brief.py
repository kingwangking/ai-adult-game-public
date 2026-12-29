from pathlib import Path
import hashlib
root=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026')
cl=root/'pck-closure-audit'
p=cl/'staging-drift-brief.txt'
s=p.read_text(encoding='utf-8')
old='project.godot diff summary: stage serialization omits the default window/stretch/scale_mode="fractional" line; ui_accept/ui_cancel action sections are reordered in the file, with extracted section contents byte-identical; locale/translations_pot_files adds the in-project res://dialogues/frm_jin_dongbao.dialogue source (tracked at the source commit).'
new='''Redacted project.godot diff facts: stage omits default window/stretch/scale_mode="fractional". ui_accept/ui_cancel already exist in Git source at their later positions and are moved to earlier positions in the staged [input] serialization; both extracted action sections are byte-identical, so no binding was newly added and no input behavior changed. The only added POT path is the already tracked res://dialogues/frm_jin_dongbao.dialogue. Dialogue Manager plugin.gd lines 387-404 reads the configured POT list, appends cached dialogue files that are missing, and saves ProjectSettings; this is the observed cause of that entry.'''
s=s.replace(old,new)
p.write_text(s,encoding='utf-8')
print(p)
print(s)
print('SHA256='+hashlib.sha256(p.read_bytes()).hexdigest())
