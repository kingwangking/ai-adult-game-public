from pathlib import Path
p=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-closure-audit\pck-total-receipt.md')
s=p.read_text(encoding='utf-8')
start=s.index('## Source-to-stage drift observed')
end=s.index('## Private-content and signature scan',start)
block='''## Source-to-stage drift observed

The source staging directory has 790 files corresponding to source-commit paths: 46 raw-blob identical, 740 equal after newline normalization, and 4 differ beyond newline conversion. The four differences have concrete import/serialization paths:

- local/translations.en.translation: Git source blob 28d3ac6b788e5a452e294e326682595bb4de4426, 5,792 bytes; staged/PCK output 5,788 bytes, SHA-256 9ef9e73e172c118df3ec0de2761ae10f0d59cda3c4db9135ad34f5c18c7a17a6.
- local/translations.it.translation: Git source blob 7e07a31318ed7a863fa03a5291618c6a12d9ea97, 6,215 bytes; staged/PCK output 6,203 bytes, SHA-256 488fb5a61b79265b17ca407617f411fb39cabc657eb7af1f7c001f29e804b55b.
- local/translations.zh_CN.translation: Git source blob 462c7575473e760986c763444c12664214a2a260, 1,926 bytes; staged/PCK output 1,918 bytes, SHA-256 ea20c099b60b1099848d247e6cb9508aec467d31a59bb2e3ee58a0bd6b9ad68a.

  These three generated binary translation resources resolve to the tracked local/translations.csv through the stage local/translations.csv.import recipe (importer=csv_translation, source res://local/translations.csv, outputs the three language files, compress=1, delimiter=0, unescape_keys=false, unescape_translations=true). The source CSV is 11,567 bytes / SHA-256 c78a7113b5433be032c5421d9bf6edaed19defa9def8e1a66fa762eb4fe20eb4; stage CSV is 11,677 bytes / SHA-256 33417ea73c90bbfe7139a623fa914ae5fdaab51717735b057994ecfbf2205cb4. They compare equal after CRLF-to-LF normalization, establishing the same source rows; Godot 4.7.2 regenerated the binary outputs through the recorded importer.

- project.godot: source is 14,936 bytes / Git blob 97fb7e987a65d5d4867ee6f3af372793b89cb918; stage is 14,941 bytes / SHA-256 75d137b9704844cdc873e00e03f2b6e550226c3c719064a82622639e83b18821, net +5 bytes. Stage serialization omits the default window/stretch/scale_mode="fractional" line. The ui_accept and ui_cancel actions were already present at their source positions (around lines 115 and 123); staging relocates/reorders those serialized sections earlier (around lines 83 and 91), while extracted section content remains byte-identical. No input binding was added and input behavior did not change. The sole added POT source is the already source-tracked res://dialogues/frm_jin_dongbao.dialogue. Dialogue Manager addons/dialogue_manager/plugin.gd lines 387–404 reads the configured POT list, appends cached dialogue files that are missing, and saves ProjectSettings; this is the observed cause of the new entry.

A scoped scan of source and staged project.godot found zero workstation/POSIX-root markers and zero high-confidence credential-assignment markers. This finding applies only to those two project settings files, not the whole PCK. The PCK project.binary is export-generated from staged settings. Neither staged project settings nor the generated language outputs are claimed byte-identical to their original Git blobs. The concise redacted diff/provenance evidence is in staging-drift-brief.txt (SHA-256 5994eb2f48b7fa4550d193fcc21b592a055f07519858297f002511710539b2a3); its producing scripts and process logs are alongside it.

'''
s=s[:start]+block+s[end:]
s=s.replace('The two cache mismatches are:', 'The two generated-cache mismatches are not secrecy evidence; they are exporter/editor-generated caches rather than source content. Their exact values are:')
marker='## Key evidence hashes\n'
art='''## Copyable audit artifacts

All listed files are under D:/Dev/Repos/_verification/bootstrap-playable-v0-audit-20261026 and contain metadata/hashes or scoped evidence, not extracted PCK payloads:

- pck-closure-audit/pck-total-receipt.md — complete scope, methods, limits and findings.
- pck-closure-audit/staging-drift-brief.txt — redacted source/stage explanations; SHA-256 5994eb2f48b7fa4550d193fcc21b592a055f07519858297f002511710539b2a3.
- pck-resource-listing.tsv, source-allowed-paths.tsv, source-pck-map.tsv, source-pck-summary.txt — complete PCK and tracked-source inventories/mapping.
- pck-closure-audit/pck-closure.tsv, pck-closure-summary.json, pck-relations.tsv, and pck-content-findings.tsv — reverse closure, remap/import targets, scoped signature scan.
- private-art-hash-manifest.tsv and notice-zip-audit/notice-zip-audit-receipt.md — byte-match scope and notice ZIP result.
- Referenced GDScript/Python audit sources and their .stdout.txt, .stderr.txt and .exitcode.txt files preserve commands and actual results; source-ls-tree.stdout.txt preserves the Git tree inventory output.

'''
s=s.replace(marker,art+marker)
p.write_text(s,encoding='utf-8')
print('updated',p,'bytes',p.stat().st_size)
