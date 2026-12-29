# G08-W5 Implement Ledger

**EXECUTING — 2026-10-21.** This ledger records the local W5 run from the exact W4 reviewed source pin. A–F are feature/evidence lanes; I is the single-writer integration lane. All work is internal and stops before independent W5 review / Owner product gate.

## W5.0 intake and source gate

| Item | State / evidence |
| --- | --- |
| W4 #52 exact HEAD and source review | `82427a06bdd6d9766f1a6b51199f26df4f074687`; latest independent exact-head technical review closes P1 F-G08-52-01 / no blocking source findings. PR stays Draft/Open/Unmerged. |
| W5 execution branch | `codex/g08-w5-reviewed-base-20261021`, starting commit `a0557a9b4eecb9de5ec82275cd003f27e54dc548`; exact W4 HEAD is an ancestor, W5 plans layered on top. |
| W5 execution PR | [Draft PR #54](https://github.com/kingwangking/ai-adult-game/pull/54), based on W4 #52's branch; Open/Unmerged, independent exact-W5-HEAD Review not started. |
| W3/W4 player evidence | Opening CH0001–CH0002 Save→process exit→Continue→readonly replay was physically demonstrated on W3; W3 late-state and W4 exported GUI/Owner acceptance are still OPEN / NOT VERIFIED. |
| Legitimate mature save | None identified in the checked-in evidence examined at intake. Later-route Owner walk must be NOT RUN unless an eligible player save is supplied/found. |
| Rights | No new external media; novel adaptation and inherited art/audio/font distribution rights remain unresolved. Private Debug only. |

Details and route procedures: [Source Pins](W5-Source-Pins.md), [Intake and Routes](W5-Intake-and-Routes.md), [Media/Rights](W5-Media-Rights.md), [Owner Playtest Cards](W5-Owner-Playtest-Cards.md), [Performance Method](W5-Perf-Baseline.md).

## Work lanes

| Lane | Deliverable | Current state |
| --- | --- | --- |
| W5-A | Route/spawn/camera/exploration usability | Integrated lane commit `421152bf7f6aca95295dc25547727ccbc97d5839`; focused exploration runner 135/135 (baseline 132/132). Evidence: `evidence/w5-a-world-navigation.md`. |
| W5-B | Combat telegraphs and fair practice feedback | Local commit `0825c348f5c03079e03abedb7c8837a627f69ef0`; pattern runner 41/41 and cultivation runner 61/61. |
| W5-C | NPC response visibility and local feedback | Local commit `e7ded1920b4b62ef478e28c6b30ccf740243e272`; presence runner 58/58. |
| W5-D | Existing CH≤99 NPS choreography/accessibility | Integrated as `3c5eb69` (lane source `2b0fd4b`). Final integration-source focused runs: departure 51/51, Li Chang treatment 62/62, Caixia raid 152/152; all process exits 0. Existing ObjectDB/resource shutdown notices persist. |
| W5-E | Contextual controls and interaction UI | Integrated lane commit `d0c92a954fc735ea55df8ca2d6de088917f463ef`; accessibility 20/20, UI flow 57/57. Shared world HUD/InputMap integration is I-owned and passes in 110/110 FRM flow. |
| W5-F | Clean import, Windows package and authentic evidence | Integrated package built from clean source HEAD `2a017bfd9f89fa7469c2c55c8e41e8507577674b`; import/profile/export/ZIP/hash/headless-start all exit 0. Title and New Game/map screenshots are captured. Movement/combat/NPC/NPS/Save→Continue/replay remain `NOT VERIFIED` because Sky frame capture repeatedly timed out and post-input screenshots alternated to black. |
| W5-I | Shared Host/Save/FRMWorldLevel/NPS/input/master-test integration | Integrated on this branch. Runner `ComSpec` fallback and new package-profile case are validated; world HUD reads InputMap and refreshes remapped action labels. |

Lane commits are cherry-picked by Integrator only after focused tests and review of owned paths. Shared core is not edited by feature lanes.

## Test and evidence progress

- Godot 4.7.2 reviewed-W4 clean-import baseline was run on 2026-10-21 using `run-regressions.ps1`; profile `%TEMP%\g07-g08-ui-qa-ai-adult-game\20261021-143511`. Summary: **48 expected / 48 run / 48 passed / 0 failed; 48 exit codes captured / 0 missing; every row `exit=0`; cache absent before import; every case used the imported clean copy**. The real marker+exit-7 contract and missing-exit rejection both passed. This initial baseline had a valid `ComSpec` in the parent shell.
- Integrator improved the runner contract to select `$env:ComSpec` only when it names an existing executable, otherwise validate `$env:SystemRoot\System32\cmd.exe`, or fail with an explicit prerequisite diagnostic. The integrated 49-case run unset `ComSpec` and proved the fallback.
- Integrator expanded `frm_world_flow.gd` with a live rebind assertion. On this W5 source, the FRM world flow passed **110/110 assertions**, including T/Y remapping reflected consistently in both world and reusable UI prompts. Command: Godot 4.7.2 `--headless --path apps/rpg-godot --scene res://tests/frm/world/frm_world_flow_runner.tscn` (exit 0).
- Final integration cold-import matrix on runtime HEAD `8c4af38a4db5d75430e25154a4ce18bd86d355c2` passed **49/49** (the inherited W4 baseline remains **48**, plus W5 package-profile 2/2); all **49/49** OS exits were captured as `0`, with no missing codes, parser failures, marker failures, or timeouts. The run removed `ComSpec` and proved the `C:\WINDOWS\System32\cmd.exe` fallback. Clean import started with no `.godot` cache. Summary and per-case logs: [integrated regression evidence](evidence/20261021/integrated-regressions/README.md). The runner-only change was present in the working tree at test time (SHA is recorded in the evidence README); the runtime source was the named HEAD.
- Editor import and scene tests still print inherited invalid-UID path fallbacks; tested shutdown reports 2 ObjectDB instances and 1 resource in use. These notices are not being claimed fixed; re-check against the final candidate and retain the warning disposition.
- W5-A through W5-E focused results are all integrated above; W5-D’s three final-source runs were re-executed after integration. W5-A/B/C/E focused tests passed in their isolated lanes and are included in the integrated 49-case matrix.
- Clean-source Windows Debug package was rebuilt from HEAD `2a017bfd9f89fa7469c2c55c8e41e8507577674b`, tree SHA-256 `916224DE9CB5DF1FBFC5BE8472CFFEB68E24F51A9182CDD0DDF6AA72479C9C24`, with `source_tree_dirty=False`. Export, profile probe, ZIP extraction/hash verification and packaged headless startup all exited 0. ZIP SHA-256 `01E113193E60DD09452B641495A4135A16D4046C48BF10205BCD9D2363C2D0E3`; main EXE SHA-256 `9A98661529B7B617C3866830040D9B02FDAAF3E40A27614D09E61EA486C8A1BC`; console EXE SHA-256 `DC8BFC5F745CCAE66462E0E3109D91EA5A75409E37C7817CDC9B209C9E8910EB`. Full package record: [integrated package evidence](evidence/20261021/integrated-package/README.md).
- Windows GUI run launched the exact candidate and advanced from the title through New Game to the Han Village screen. OS screenshot evidence is in [integrated GUI evidence](evidence/20261021/integrated-gui/README.md). Sky reported `FrameArrived timed out: timed out waiting on channel` on repeated captures; after key input, OS captures intermittently showed a black viewport and then recovered. There is no verified movement or story interaction, so combat/NPC/NPS/Save→Continue/replay, actual FPS/working-set, and audiovisual quality are **NOT VERIFIED**.
- Candidate import/export logs retain inherited invalid-UID fallbacks, an empty-translation warning, two ObjectDB leak notices and one resource-in-use shutdown error. Process exit codes were still zero; the warnings are not marked fixed. Full raw logs are preserved with the package evidence.

## Gates still OPEN

| Gate | State |
| --- | --- |
| Integrated W5 native cases + W4 48-case matrix on exact candidate | PASS: 49/49, exit codes 49/49 captured |
| Internal Windows x64 Debug package and hashes | PASS from exact source HEAD `2a017bfd9f89fa7469c2c55c8e41e8507577674b`; private local candidate |
| Packaged GUI New Game / movement / battle / NPC / NPS / Save→Continue / replay | PARTIAL: title→New Game→Han Village screenshot; later player actions and full route NOT VERIFIED |
| Eligible later-route human play | NOT RUN unless a legitimate save is found |
| Owner UX/audio disposition | OPEN / NOT PROVIDED |
| Independent exact-W5-HEAD Review | NOT STARTED |
| Asset/adaptation release rights, merge or public release | NOT AUTHORIZED |

No W5 Owner GO or W6 game integration is claimed. CH0100+ remains out of runtime.
