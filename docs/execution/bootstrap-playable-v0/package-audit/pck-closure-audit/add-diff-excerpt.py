from pathlib import Path
p=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-closure-audit\staging-drift-brief.txt')
s=p.read_text(encoding='utf-8')
needle='No input binding values or dialogue contents are duplicated in this brief.'
excerpt='''Sanitized source/stage diff excerpt (values that are unchanged are omitted):
source: window/stretch/scale_mode="fractional" (default setting)
stage:  [line omitted; engine default remains in effect]
source: ui_accept/ui_cancel sections around lines 115/123
stage:  same ui_accept/ui_cancel sections around lines 83/91; section bytes identical
source POT suffix: ... frm_ch0001_family_meeting.dialogue
stage POT suffix:  ... frm_ch0001_family_meeting.dialogue, frm_jin_dongbao.dialogue

'''
s=s.replace(needle,excerpt+needle)
p.write_text(s,encoding='utf-8')
print('SHA256='+__import__('hashlib').sha256(p.read_bytes()).hexdigest())
