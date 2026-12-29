import csv, os, sys
from collections import Counter
src_path, pck_path, out_tsv, summary_path = sys.argv[1:5]
with open(src_path, newline='', encoding='utf-8-sig') as f: source = list(csv.DictReader(f, delimiter='\t'))
with open(pck_path, newline='', encoding='utf-8-sig') as f: pck_rows = list(csv.DictReader(f, delimiter='\t'))
pck={r['path'][6:]:r for r in pck_rows}
pck_names=set(pck)
def mapped(path):
    options=[('exact',path),('remap',path+'.remap'),('sidecar_uid',path+'.uid'),('import_metadata',path+'.import')]
    stem,ext=os.path.splitext(path); e=ext.lower()
    if e=='.gd': options += [('compiled_gdscript',stem+'.gdc')]
    if e=='.tscn': options += [('compiled_scene',stem+'.scn')]
    if e=='.tres': options += [('compiled_resource',stem+'.res')]
    for kind,candidate in options:
        if candidate in pck_names:return kind,candidate
    basename=os.path.basename(path); prefix='.godot/imported/'+basename+'-'
    found=sorted(n for n in pck_names if n.startswith(prefix))
    if found:return 'imported_generated',found[0]
    basename_stem=os.path.splitext(basename)[0]
    found=sorted(n for n in pck_names if n.startswith('.godot/exported/') and n.endswith('-'+basename_stem+'.scn'))
    if not found and e=='.tres': found=sorted(n for n in pck_names if n.startswith('.godot/exported/') and n.endswith('-'+basename_stem+'.res'))
    if found:return 'exported_generated',found[0]
    return 'not_path_mapped',''
rows=[]; kinds=Counter()
for r in source:
    kind,mp=mapped(r['path']); kinds[kind]+=1
    rows.append({'source_path':r['path'],'source_blob_sha':r['blob_sha'],'source_bytes':r['bytes'],'mapping_status':kind,'pck_path':mp,'pck_bytes':pck.get(mp,{}).get('bytes',''),'pck_sha256':pck.get(mp,{}).get('sha256','')})
with open(out_tsv,'w',newline='',encoding='utf-8') as f:
    w=csv.DictWriter(f,fieldnames=list(rows[0]),delimiter='\t',lineterminator='\n');w.writeheader();w.writerows(rows)
summary=[f'source_commit_file_count={len(source)}',f'source_commit_total_bytes={sum(int(r["bytes"]) for r in source)}',f'pck_resource_count={len(pck_rows)}',f'pck_resource_total_bytes={sum(int(r["bytes"]) for r in pck_rows)}']
for k,v in sorted(kinds.items()):summary.append(f'source_mapping_{k}={v}')
summary.append('source_unmapped_counts_by_extension:')
summary.extend(f'  {k or "[none]"}={v}' for k,v in sorted(Counter(os.path.splitext(r['source_path'])[1].lower() for r in rows if r['mapping_status']=='not_path_mapped').items()))
summary.append('source_unmapped_license_notice_files:')
summary.extend(f'  {r["source_path"]}\t{r["source_blob_sha"]}\t{r["source_bytes"]}' for r in rows if r['mapping_status']=='not_path_mapped' and os.path.basename(r['source_path']).lower() in {'license','notice','copying','patents'})
summary.append('pck_sensitive_path_name_hits:')
hits=[r['path'] for r in pck_rows if any(t in r['path'].lower() for t in ('internal_art','book-frm','.epub','.docx','.pdf','.sav','/save/','/saves/','/profile/'))]
summary.extend('  '+x for x in hits)
summary.append('pck_license_notice_path_hits:')
summary.extend('  '+r['path'] for r in pck_rows if any(t in r['path'].lower() for t in ('license','notice','copying','patent','third-party','third_party')))
summary.append('pck_file_counts_by_top_level:')
summary.extend(f'  {k}={v}' for k,v in sorted(Counter(r['path'][6:].split('/')[0] for r in pck_rows).items()))
summary.append('pck_extension_counts:')
summary.extend(f'  {k or "[none]"}={v}' for k,v in Counter(os.path.splitext(r['path'])[1].lower() for r in pck_rows).most_common())
with open(summary_path,'w',encoding='utf-8') as f:f.write('\n'.join(summary)+'\n')
print('\n'.join(summary[:50]));print('mapping_tsv='+out_tsv);print('summary='+summary_path)
