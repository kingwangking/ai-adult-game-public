import csv, hashlib, os, sys
pck_list, private_root, output = sys.argv[1:4]
with open(pck_list,newline='',encoding='utf-8-sig') as f:
    pck={r['sha256'].lower():r for r in csv.DictReader(f,delimiter='\t')}
rows=[]
if os.path.isdir(private_root):
    for base,dirs,files in os.walk(private_root):
        dirs.sort(); files.sort()
        for name in files:
            path=os.path.join(base,name); h=hashlib.sha256(); size=0
            with open(path,'rb') as f:
                while True:
                    b=f.read(1024*1024)
                    if not b:break
                    h.update(b); size+=len(b)
            digest=h.hexdigest(); match=pck.get(digest)
            rows.append((os.path.relpath(path,private_root).replace('\\','/'),size,digest,match['path'] if match else ''))
with open(output,'w',newline='',encoding='utf-8') as f:
    w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(['private_relative_path','bytes','sha256','exact_pck_byte_match']);w.writerows(rows)
matches=[r for r in rows if r[3]]
print(f'private_art_file_count={len(rows)}')
print(f'private_art_total_bytes={sum(r[1] for r in rows)}')
print(f'pck_exact_byte_matches={len(matches)}')
for r in matches: print(f'exact_match\t{r[0]}\t{r[3]}\t{r[1]}\t{r[2]}')
print(f'private_hash_manifest={output}')
