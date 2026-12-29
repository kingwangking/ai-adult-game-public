from pathlib import Path
import difflib, re, hashlib, subprocess
root=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026')
cl=root/'pck-closure-audit'; stage=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\work\project')
src=(cl/'source-project.godot').read_bytes(); st=(stage/'project.godot').read_bytes()
a=src.decode('utf-8'); b=st.decode('utf-8')
for label,x in [('project_source',src),('project_stage',st),('csv_source',subprocess.check_output(['git','-C',r'C:\Users\LOCAL_USER\.codex\worktrees\bootstrap-playable-v0\ai-adult-game','show','26136d2ef8d48dd336904d3771620c29c8c7806c:apps/rpg-godot/local/translations.csv'])),('csv_stage',(stage/'local/translations.csv').read_bytes())]:
 print(label,'bytes',len(x),'LF',x.count(b'\\n'),'CRLF',x.count(b'\\r\\n'))
print('CSV_LF_NORMALIZED_EQUAL=',subprocess.check_output(['git','-C',r'C:\Users\LOCAL_USER\.codex\worktrees\bootstrap-playable-v0\ai-adult-game','show','26136d2ef8d48dd336904d3771620c29c8c7806c:apps/rpg-godot/local/translations.csv'])== (stage/'local/translations.csv').read_bytes().replace(b'\\r\\n',b'\\n'))
# project byte-size mismatch opcodes only
sm=difflib.SequenceMatcher(None,src,st,autojunk=False)
print('PROJECT_BYTE_OPCODES',[(tag,i2-i1,j2-j1) for tag,i1,i2,j1,j2 in sm.get_opcodes() if tag!='equal'])
