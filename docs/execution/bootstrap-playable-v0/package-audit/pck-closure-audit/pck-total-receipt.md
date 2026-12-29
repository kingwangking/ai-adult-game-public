# Bootstrap candidate PCK and package-scope audit

## Scope and result

This receipt covers the existing Windows candidate PCK; it does not re-export the game or change either candidate ZIP. The PCK was read through Godot 4.7.2's native attached-pack support, using an empty audit project with no game autoloads. The final path inventory is 939 resources / 11,700,252 bytes with 0 open failures. Reverse closure accounts for all 939 PCK members; there are **0 unexplained PCK paths or resource types**.

The audited executable was `D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\package\Bootstrap-Playable-v0.exe`, SHA-256 `c6f2f283f9256735240c6dd82a30e21df3e348cdd8e346e93f24d2561aa5cf6f`. The later notice ZIP's GUI and console EXEs were independently checked against the earlier ZIP and are byte-identical, so the embedded PCK result applies to the notice repack; this pass did not rescan that same PCK.

## Reverse PCK closure

Source inventory is commit `26136d2ef8d48dd336904d3771620c29c8c7806c`, 790 tracked files / 8,868,248 bytes. `source-allowed-paths.tsv` is the source-blob inventory (SHA-256 `135d16373dd64eafb647a3c3270e9e00b379279d27ae92302b9c87579ce3d359`). The previous source-to-pack report counted 310 source files with no direct path mapping; these are source-only/unexported files (mostly 249 `.uid`, 13 `.gd`, 11 `.tscn`, docs and tooling). That source-side count is not a count of unknown PCK members. The reverse PCK inventory is in `pck-closure.tsv`.

| PCK member class | Count | Evidence |
| --- | ---: | --- |
| `.godot` generated import/export artifacts and metadata | 214 | 212 match the clean stage file byte-for-byte by SHA-256 and size. The other two are generated `global_script_class_cache.cfg` and `uid_cache.bin` at the same PCK/stage paths; those PCK metadata bytes differ from the current staging cache and are listed explicitly in `pck-closure.tsv`. |
| Generated Godot `.remap` metadata | 400 | Native `ConfigFile` parsing found each source resource path and a target that exists in this PCK; all 400 source paths are in the 790-file source inventory. |
| Compiled GDScript `.gdc` | 243 | Each relative path maps to a tracked `.gd` source path. The compiled bytecode is not decompiled in this audit. |
| Direct source resources | 24 | Exact SHA-256 and size match to the clean staged source file. |
| Generated `.import` metadata | 56 | Each PCK path strips to a tracked source asset; native `ConfigFile` parsing found an importer and resolves the sidecar's PCK target for 55. The `csv_translation` sidecar has no explicit remap target; its three language outputs are matched by importer/source stem to the three present `.translation` PCK resources. No source or target path is missing. |
| Godot `project.binary` | 1 | 19,511 bytes, SHA-256 `dec9bc2b0da22c96fef2935b7f1a662799c12969d4c6269f7cb1b917b52e0f5b`; export-generated project settings metadata. |
| Godot ICU data resource `icudt_godot.dat` | 1 | 4,797,472 bytes, SHA-256 `64e407b570a21a4b740531a14cd95f0cefc46cef3d8224fd09a0dd386fb7016a`; Godot 4.7.2 engine-provided ICU data. |
| **Total** | **939** | **No unmatched PCK path or type.** |

The PCK's 127 `.scn`, 38 `.res`, 39 `.ctex`, one `.sample`, one `.bin` and the other `.godot` import/export entries are in the generated `.godot` group above; the 212 exact stage matches include those files. All 400 remap and 56 import references resolve to PCK resources. `pck-relations.tsv` records the parsed source and destination paths without copying their payloads.

The two generated-cache mismatches are not secrecy evidence; they are exporter/editor-generated caches rather than source content. Their exact values are: `res://.godot/global_script_class_cache.cfg`, PCK 26,287 bytes / SHA-256 `c16e6c610570417f777ad0281180849bd8f78a2160b84f403edf52d1830b7b73`, stage same size / SHA-256 `735c5cb7af1b2b1ff9ceebe11df01759e069a7a0e53f3e1c751d384441891052`; and `res://.godot/uid_cache.bin`, PCK 21,357 bytes / SHA-256 `f6b47d81d996ba354fa44e38d3eb99600bb175a9921aa091ee621a3cd4f8a85e`, stage 21,409 bytes / SHA-256 `2ce0e47ed0ce04cd6de8ae8c6a9e8e06872ee4ca0fa00f3ff4c101aace473365`.

### Source-to-stage drift observed

The source staging directory has 790 files corresponding to source-commit paths: 46 raw-blob identical, 740 equal after newline normalization, and 4 differ beyond newline conversion. The four differences have concrete import/serialization paths:

- local/translations.en.translation: Git source blob 28d3ac6b788e5a452e294e326682595bb4de4426, 5,792 bytes; staged/PCK output 5,788 bytes, SHA-256 9ef9e73e172c118df3ec0de2761ae10f0d59cda3c4db9135ad34f5c18c7a17a6.
- local/translations.it.translation: Git source blob 7e07a31318ed7a863fa03a5291618c6a12d9ea97, 6,215 bytes; staged/PCK output 6,203 bytes, SHA-256 488fb5a61b79265b17ca407617f411fb39cabc657eb7af1f7c001f29e804b55b.
- local/translations.zh_CN.translation: Git source blob 462c7575473e760986c763444c12664214a2a260, 1,926 bytes; staged/PCK output 1,918 bytes, SHA-256 ea20c099b60b1099848d247e6cb9508aec467d31a59bb2e3ee58a0bd6b9ad68a.

  These three generated binary translation resources resolve to the tracked local/translations.csv through the stage local/translations.csv.import recipe (importer=csv_translation, source res://local/translations.csv, outputs the three language files, compress=1, delimiter=0, unescape_keys=false, unescape_translations=true). The source CSV is 11,567 bytes / SHA-256 c78a7113b5433be032c5421d9bf6edaed19defa9def8e1a66fa762eb4fe20eb4; stage CSV is 11,677 bytes / SHA-256 33417ea73c90bbfe7139a623fa914ae5fdaab51717735b057994ecfbf2205cb4. They compare equal after CRLF-to-LF normalization, establishing the same source rows; Godot 4.7.2 regenerated the binary outputs through the recorded importer.

- project.godot: source is 14,936 bytes / Git blob 97fb7e987a65d5d4867ee6f3af372793b89cb918; stage is 14,941 bytes / SHA-256 75d137b9704844cdc873e00e03f2b6e550226c3c719064a82622639e83b18821, net +5 bytes. Stage serialization omits the default window/stretch/scale_mode="fractional" line. The ui_accept and ui_cancel actions were already present at their source positions (around lines 115 and 123); staging relocates/reorders those serialized sections earlier (around lines 83 and 91), while extracted section content remains byte-identical. No input binding was added and input behavior did not change. The sole added POT source is the already source-tracked res://dialogues/frm_jin_dongbao.dialogue. Dialogue Manager addons/dialogue_manager/plugin.gd lines 387–404 reads the configured POT list, appends cached dialogue files that are missing, and saves ProjectSettings; this is the observed cause of the new entry.

A scoped scan of source and staged project.godot found zero workstation/POSIX-root markers and zero high-confidence credential-assignment markers. This finding applies only to those two project settings files, not the whole PCK. The PCK project.binary is export-generated from staged settings. Neither staged project settings nor the generated language outputs are claimed byte-identical to their original Git blobs. The concise redacted diff/provenance evidence is in staging-drift-brief.txt (SHA-256 de0726178b7dd9938835ebe9bc290bc796ae4cd5d24a7575f4b8eb80aa24038d); its writer script and captured stdout/stderr/exit-code files are alongside it; the writer completed with exit 0.

## Private-content and signature scan

- The PCK path inventory has no `internal_art`, `BOOK-FRM`, save/profile, `.epub`, `.docx`, or `.pdf` payload paths. Four cue/provenance JSON resources contain 14 `BOOK-FRM` source-reference/provenance marker matches; the focused JSON check found no absolute-path syntax. These are marker/reference fields, not evidence that the full source book is absent from all possible encodings.
- The 2 `CC0` scan hits are ID substrings with alphanumeric/ID characters on both sides, not standalone license notices.
- The existing private-art hash comparison covers 188 candidate-local private files / 37,861,051 bytes and found 0 exact PCK-byte matches. Fourteen PCK path names contain `private_art`; all are loader, test-runner, or their generated scene/code paths, not private image/audio payload paths. The clean staging project has no `internal_art` directory. Hash mismatch and path scans cannot rule out a transformed derivative.
- No high-confidence credential, PEM private-key, workstation-root path, runtime `user://` save reference, or scanned license/copyright pattern was reported. This is a bounded signature check, not a proof that all secrets or restricted prose are absent.

The scan opens resources through Godot `FileAccess`, then applies ASCII byte-to-string matching; non-ASCII bytes are replaced. It does not decrypt resources, decompile `.gdc`, fully parse serialized `.scn`/`.res`, or inspect semantic content for paraphrased/encoded secrets or text. Do not report “no secrets ever” or “no copyrighted text” from this scan.

## Notices and package status

The old five-member ZIP `FB81BE595388D86C9FB50E0A71FB5F2BE92C982AC86700ECF119BACAA40A761F` remains **FAIL** because it has no bundled license/notice files. The new notice repack ZIP `44485a07ac7a1799ba68d4e7d03dcbb78bae54c099c7b17a0dfe14a5e226730a` (42,158,684 bytes) has eight expected members, passes CRC, and includes the application MIT, Dialogue Manager MIT, and Godot 4.7.2 engine/third-party notice files. Details and exact member hashes are in [the notice ZIP audit receipt](../notice-zip-audit/notice-zip-audit-receipt.md). Notices are at the ZIP layer; the PCK itself still has no license-path entries. This addresses software notice packaging only; inherited art/story redistribution remains uncleared and the candidate remains private.

## Commands, scripts and raw outputs

Engine: `D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2-stable official`, commit `ed1daf0bf001b61586d9930840f2f1394092c079`). Empty project: `D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\godot-empty-project`.

The native pack commands used the following environment variables, then invoked the listed script with `--headless --path <empty project>`; all scripts run in the empty project, with no application scene or game autoload:

```powershell
$env:AUDIT_PACK_PATH = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\package\Bootstrap-Playable-v0.exe'
$env:AUDIT_OUTPUT_TSV = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-resource-listing.tsv'
& 'D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe' --headless --path 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\godot-empty-project' --script 'res://audit-pack-list-9122bf67.gd'

$env:AUDIT_PACK_PATH = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\package\Bootstrap-Playable-v0.exe'
$env:AUDIT_FINDINGS_TSV = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-content-findings.tsv'
& 'D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe' --headless --path 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\godot-empty-project' --script 'res://audit-pack-content-9122bf67.gd'

$env:AUDIT_PACK_PATH = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\package\Bootstrap-Playable-v0.exe'
$env:AUDIT_RELATIONS_OUTPUT = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-closure-audit\pck-relations.tsv'
& 'D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe' --headless --path 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\godot-empty-project' --script 'res://audit-pack-relations.gd'

$env:AUDIT_OUTPUT_DIR = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026'
& 'D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe' --headless --path 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\godot-empty-project' --script 'res://audit-engine-licenses-4.7.2.gd'
```

The source tree inventory command, re-run and byte-compared to the saved raw output, was:

```powershell
git -C 'C:\Users\LOCAL_USER\.codex\worktrees\bootstrap-playable-v0\ai-adult-game' ls-tree -r -l --full-tree 26136d2ef8d48dd336904d3771620c29c8c7806c -- apps/rpg-godot
```

It returned exit 0 / 0 stderr; raw stdout (92,528 bytes) exactly matches `source-ls-tree.stdout.txt`, SHA-256 `564881dc579c007d8e069c0637062ae9f58a029abd1b62a26f7ce56c9262650a`.

The script sources and results are preserved under `_verification`:

- `godot-empty-project/audit-pack-list-9122bf67.gd` → `godot-pack-audit.stdout.txt`, `.stderr.txt`, `.exitcode.txt`; final result: pack load true, 939 resources, 0 open failures, exit 0.
- `godot-empty-project/audit-pack-content-9122bf67.gd` → `godot-content-audit.stdout.txt`, `.stderr.txt`, `.exitcode.txt`; final result: 939 resources / 11,700,252 bytes scanned, 0 open errors, exit 0.
- `godot-empty-project/audit-pack-relations.gd` → `pck-closure-audit/godot-relations.stdout.txt`, `.stderr.txt`, `.exitcode.txt`; result: 400 remaps, 56 imports, 0 parser errors, 0 missing source paths, 0 missing targets, exit 0.
- `compare-source-pck.py` plus `source-allowed-paths.tsv`, `pck-resource-listing.tsv`, `source-pck-map.tsv`, `source-pck-summary.txt`; command from the audit directory: `python compare-source-pck.py source-allowed-paths.tsv pck-resource-listing.tsv source-pck-map.tsv source-pck-summary.txt`; exit 0.
- `audit-pck-closure.py` → `pck-closure-audit/pck-closure.tsv`, `pck-closure-summary.json`, stdout/stderr/exitcode; command: `python 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\audit-pck-closure.py'`; exit 0 and no unmatched PCK entries.
- `compare-private-art-shas.py` → `private-art-hash-manifest.tsv`, stdout/stderr/exitcode; exit 0, 0 exact asset-byte matches.
- `godot-empty-project/audit-engine-licenses-4.7.2.gd` produced the three engine API exports and version file used for notice-source validation; final exit 0.
- `notice-zip-audit/audit-notices-zip.py` streamed the new ZIP, checked CRC/member hashes/source notices and engine API scalar coverage; final exit 0. See its receipt for full member table.

Interim failed/superseded attempts remain preserved and are not counted as final passes:

- `godot-content-audit.attempt1.*`: GDScript parse failure because `int64` is not a type, exit 1.
- `godot-content-audit.utf8-attempt.*`: exit 0 but emitted an invalid-UTF-8 warning, and used an earlier scan procedure.
- `godot-content-audit.pre-project-exclusion.*` and `.coarse.*`: exit 0 but counted 940 resources / 11,700,372 bytes, including audit-project paths; superseded by the corrected final listing and scan, which exclude six exact audit paths and count 939.
- `godot-license-export.attempt1.*`: warning-as-error parse failure for an inferred Variant type, exit 1; the typed version completed with all three `Engine` methods supported, exit 0.

No PCK resource payload was extracted or written. Persisted PCK artifacts are path/size/hash inventory, parsed metadata relationships, and signature-match counts. Source/engine notice text artifacts are separate from candidate PCK payloads.

## Copyable audit artifacts

All listed files are under D:/Dev/Repos/_verification/bootstrap-playable-v0-audit-20261026 and contain metadata/hashes or scoped evidence, not extracted PCK payloads:

- pck-closure-audit/pck-total-receipt.md — complete scope, methods, limits and findings.
- pck-closure-audit/staging-drift-brief.txt — redacted source/stage explanations; SHA-256 de0726178b7dd9938835ebe9bc290bc796ae4cd5d24a7575f4b8eb80aa24038d. Its writer is pck-closure-audit/write-staging-drift-brief.py; captured process files are staging-drift-brief.stdout.txt, staging-drift-brief.stderr.txt and staging-drift-brief.exitcode.txt (0).
- pck-resource-listing.tsv, source-allowed-paths.tsv, source-pck-map.tsv, source-pck-summary.txt — complete PCK and tracked-source inventories/mapping.
- pck-closure-audit/pck-closure.tsv, pck-closure-summary.json, pck-relations.tsv, and pck-content-findings.tsv — reverse closure, remap/import targets, scoped signature scan.
- private-art-hash-manifest.tsv and notice-zip-audit/notice-zip-audit-receipt.md — byte-match scope and notice ZIP result.
- Referenced GDScript/Python audit sources and their .stdout.txt, .stderr.txt and .exitcode.txt files preserve commands and actual results; source-ls-tree.stdout.txt preserves the Git tree inventory output.

## Key evidence hashes

- PCK listing: `pck-resource-listing.tsv`, SHA-256 `744df33cf6c9ad819365598f71707745a34cc29be57ec0911f77083e3ce776ca`.
- Reverse closure table: `pck-closure.tsv`, SHA-256 `9ae56262c7b6e76bf5eff04ffddf2b6456e091fa09c5c3319c6ecfe4fbe0119d`.
- Remap/import relations: `pck-relations.tsv`, SHA-256 `3716fec9e75f6371698888cd049c84ff23f0753b10d65958e711679fdf7f3790`.
- Sensitive-pattern findings: `pck-content-findings.tsv`, SHA-256 `38ddfce247d9cbec83bf68387b77f5a28a348679caba87ebb6b4fd5bfc81c510`.
