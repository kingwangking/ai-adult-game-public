# Bootstrap candidate notice repack audit

## Result

Audited `D:\Dev\Repos\_verification\bootstrap-playable-v0-notices-20261026\Bootstrap-Playable-v0-Internal-Candidate.zip` without extracting or changing the candidate. The ZIP is 42,158,684 bytes, SHA-256 `44485a07ac7a1799ba68d4e7d03dcbb78bae54c099c7b17a0dfe14a5e226730a`; CRC validation passed. It contains the expected eight members. Full member paths, uncompressed/compressed byte counts and SHA-256 values are in `notice-zip-members.json` and the raw run output.

The manifest identifies source commit `26136d2ef8d48dd336904d3771620c29c8c7806c`, notice repackaging commit `cfcbc99768ddfa4adc05773b487847fb46880b0e`, and prior ZIP SHA `FB81BE595388D86C9FB50E0A71FB5F2BE92C982AC86700ECF119BACAA40A761F`. These values matched the archive manifest.

## Notices and executable identity

- `LICENSES/Application-and-template.txt` preserves the complete application MIT source text from the source commit after newline normalization: source 1,296 bytes / SHA-256 `6001a791fd25240f5b3a875926323a2f708e865c7b549bb6ae35c0390fdba216`; package member 1,319 bytes / SHA-256 `6529ca553a66f3d18a0945b00a6187104bc8af4e1639a3c69033835459533940`.
- `LICENSES/Dialogue-Manager.txt` preserves the complete Dialogue Manager MIT source text after newline normalization: source 1,111 bytes / SHA-256 `21c98fa971b5dd23754a5974901df83c83aaebc351c4f4db60e5615f0571ed8b`; package member 1,132 bytes / SHA-256 `273db057878fab205a1938f8a688fc2a89c87e7cc2b47e7cf897ec397d2a5bde`.
- `LICENSES/Godot-4.7.2.txt` preserves the full notice source after newline normalization: source 97,230 bytes / SHA-256 `b50f35a64425430d74c7cbf31c633478ec422c5d5b3da34abff3b6229c53a52e`; package member 97,884 bytes / SHA-256 `46910b6799d33e9835db3a1bbb044ecbfd5e1c7d93a1596207c741ba76210a2d`. Every nonempty scalar from the separately captured Godot 4.7.2 `Engine.get_license_text()`, `Engine.get_license_info()` and `Engine.get_copyright_info()` outputs appears in the notice (1, 38 and 1,050 scalar values respectively). The captured outputs are tied to engine version `4.7.2-stable official`, commit `ed1daf0bf001b61586d9930840f2f1394092c079`.

The packaged console executable is 50,176 bytes / SHA-256 `dc8bfc5f745ccae66462e0e3109d91ea5a75409e37c7817cdc9b209c9e8910eb`; the packaged GUI executable is 114,831,280 bytes / SHA-256 `c6f2f283f9256735240c6dd82a30e21df3e348cdd8e346e93f24d2561aa5cf6f`. Both exactly match the previously audited candidate, so its embedded-PCK inventory/content audit can be reused for these executable bytes; the PCK was not rescanned in this notice-only pass.

The prior `FB81BE595388D86C9FB50E0A71FB5F2BE92C982AC86700ECF119BACAA40A761F` ZIP remains recorded as **FAIL: no bundled license/notice files**. This new repack adds the three notice files and does not erase that earlier finding.

## Limits

This verifies archive integrity, included notice bytes, source-text preservation, captured engine API coverage and executable identity. It does not establish redistribution rights for story, art or other inherited assets, nor public release readiness. The manifest continues to mark the candidate private and not cleared for redistribution. The earlier PCK scan's documented pattern-scan and source-to-pack mapping limits still apply.

## Reproduction artifacts

- `audit-notices-zip.py` — Python standard-library audit (ZIP member hash/size, CRC, manifest fields, Git source-text comparison and API scalar coverage).
- `notice-zip-audit.stdout.txt`, `notice-zip-audit.stderr.txt`, `notice-zip-audit.exitcode.txt` — original run output and status; exit code 0.
- `notice-zip-members.json` — full member listing and hashes.
- `notice-api-coverage.json` — captured API-export hashes and string-coverage counts.
