import json, os, re, sys
root=sys.argv[1]
files=[
 'content/narrative/frm_caixia_raid_cues.json',
 'content/narrative/frm_mo_transfer_aftermath_cues.json',
 'content/narrative/frm_mysterious_bottle_cues.json',
 'content/narrative/frm_return_home_cues.json',
]
for rel in files:
    p=os.path.join(root,rel)
    with open(p,encoding='utf-8') as f: data=json.load(f)
    hits=[]
    def walk(v,path):
        if isinstance(v,dict):
            for k,x in v.items(): walk(x, path+'.'+str(k) if path else str(k))
        elif isinstance(v,list):
            for i,x in enumerate(v): walk(x, f'{path}[{i}]')
        elif isinstance(v,str) and re.search('BOOK-FRM',v,re.I):
            hits.append((path,len(v),bool(re.search(r'(?i)(?:[A-Z]:\\|/Users/|/home/|\\\\)',v)),len(re.findall('BOOK-FRM',v,re.I))))
    walk(data,'')
    print(f'{rel}\tjson_valid=true\tbook_root_string_values={len(hits)}')
    for path,n,absolute,count in hits:
        print(f'  key_path={path}\tvalue_chars={n}\tabsolute_path_syntax={absolute}\tmarker_count={count}')
