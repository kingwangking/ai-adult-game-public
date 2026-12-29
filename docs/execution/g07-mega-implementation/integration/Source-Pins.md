# G07–G08 Integration Source Pins

Status: **U3 continuation in progress (2026-10-20)**. The historical U0/U1/U2 entries below are retained as snapshots; the current U3 pins are recorded first here. This file does not claim a full-book audit, rights clearance, or a completed whole-game player gate.

## U3 current source and integration pin — 2026-10-20

| Item | Pin / observed state | Use |
| --- | --- | --- |
| Baseline | PR #44 exact reviewed HEAD `ba0a3bd4ce81c3da8675bb1ec8d1676cda88f173`, based on planning PR #38 HEAD `720e254a202c06cde0361e6c4ac39137b85005e6` | Existing reviewed Godot/Host/NPS/Save/Character/Agent/UI baseline. PR #44 remains Draft/Open/Unmerged. Its final independent comment reports no blocking source findings, while whole-game Windows GUI play and Owner product acceptance remain pending. |
| Current Draft PR | [#45](https://github.com/kingwangking/ai-adult-game/pull/45), Open/Draft/Unmerged; base `codex/g07-g08-fanren-mega-20261019` | Stacked after PR #44; whole-candidate exact-HEAD independent Review and Owner product acceptance remain pending. |
| U3 integrator branch | `codex/g07-g08-u3-expansion-20261020`; initial integration HEAD `73fb6642b5bfbc8fe7ca8c3a4bd0d70fa97f77de` | Isolated from the primary checkout. This is the bootstrap/source-audit/Save v2/Host worktree start; the fully integrated and verified runtime candidate is pinned in the next row. |
| Integrated runtime code HEAD | `c560d5a2dc1a2acaf7f6a0027ca8d943fbf624eb` | Final U3 runtime candidate after world, Li stage, Host bridge/catalog, player journal, age-precision correction and regression-matrix integration. |
| Final code regression | Godot 4.7.2, 27/27 process cases PASS, all ordinary exits 0; U3 world 83/83; campaign-state migration 20/20 | Full summary and per-case logs: [U3 integration evidence](../evidence/u3-integration-20261020/README.md). Known inherited Dialogue Manager theme / UID and headless shutdown diagnostics are recorded there. |
| Windows internal candidate | `D:\Dev\Repos\_verification\g07-g08-u3-age-range-20261020\package\Run-Internal-Playtest.cmd`; EXE SHA-256 `965a30945047340a73bc79d366470560e15a4b55059c8b4ed5262f75af414222`; ZIP SHA-256 `eceb90473f147047b05c8af4350e4d66a6e4d8769123207679c8937b667b1c15` | Godot 4.7.2 Windows x64 Debug, embedded PCK; import/export and responsive startup smoke pass. Internal technical candidate only; rights remain unresolved; full manual player journey and Owner acceptance not run. |
| Local source root | `D:\Dev\Repos\book-dissect\books\BOOK-FRM` | Read-only source material. No original prose is copied into the game repository. |
| Raw input identity | `00_input/《凡人修仙传》（校对版全本+番外）作者：忘语.txt`; manifest SHA-256 `2fc1698410418bf136448807335c6359bf515b75e6f9c1e1d1f443a1c928e6cc`; observed raw SHA-256 `248fd9e25c08c97297841b9b6c04757e1f08dba7bb6c736f4a598d830c26327a`; normalized SHA-256 `ced89e5ff46d4fa15c9493c53e20348111ada61a5a805ea729b39d5e577f30c8` | `source.reviewed=false`; the full-corpus mismatch remains unresolved. No reviewed chapter cards exist. |
| Direct U3 extraction check | CH0011–CH0069: 59 chapter files compared against the current normalized source offsets and manifest character counts; each selected slice matched after newline normalization and the chapter-separator LF | This validates the selected chapter slices only, not the raw full-corpus fingerprint or other chapters. Details and per-chapter checks are in [U3 source packet](../content/U3-Source-Packet-20261020.md). |
| U3 game chapter mapping | `u3_frm_gc_bottle_anomaly`; `u3_frm_gc_four_year_return`; `u3_frm_gc_hidden_preparation`; `u3_frm_gc_mo_confrontation`; `u3_frm_gc_valley_physician` | Concise paraphrase and timepoint mapping in [U3 source-game mapping](../content/U3-Source-Game-Mapping-20261020.md). Spatial connectors are explicitly gameplay adaptations. |
| Adaptation / asset rights | **Unresolved** | Windows Debug build is private technical validation only. Existing third-party/template resources and 《凡人修仙传》 adaptation/redistribution rights are not cleared by source inspection or export. |

The historical rows below document earlier planning/source pins and are not the current U3 branch state.

## GitHub and source tree

| Item | Pin / observed state | Use |
| --- | --- | --- |
| Planning PR | #38, Draft/Open; HEAD `720e254a202c06cde0361e6c4ac39137b85005e6` | Campaign plan and Owner content-source override. Latest planning review `5569452460` is a written comment against this exact HEAD and reports no blocking planning findings. The reviewer account matches the repository owner; it is not a third-party GitHub native APPROVE. |
| Existing playable source PR | #37, Draft/Open; HEAD `09227b417a19153057f897c6c82ce970dd563003` | Existing Godot/Host/Save/NPS implementation. Verified as an ancestor of #38 HEAD; #37 remains unmerged. Its W1 GUI sample is engineering regression only, not Fanren content. |
| Repository visibility | `PRIVATE` at `gh repo view` check on 2026-10-19 | The internal branch/PR is not publicly visible at that check. This is not a publication or adaptation-rights grant. |
| PR #38 base branch | `codex/g07-w1-windows-gui-acceptance-20261019` | This is the current #37 code branch used under the plan. |
| Integration base | #38 exact HEAD above | The candidate branch starts from #38; no sibling Draft PR is assumed integrated unless its commit is explicitly applied here. |
| Working branch | `codex/g07-g08-fanren-mega-20261019` | Isolated integration worktree; primary checkout is not modified. The intended integrated Draft PR should target #38's base branch so it is stacked after the independently reviewed plan. |

## Lane F source pin

| Item | Observed value |
| --- | --- |
| Draft PR | #39, Draft/Open, base `docs/g07-mega-implementation-20261019` (PR #38 head branch) |
| Lane HEAD | `0ad5d44c426ae80668ce0dedad053f083b8e66f6` |
| Contribution | Reusable HUD/journal/inventory/equipment UI, integration hooks, focused UI runner, and refreshed full regression runner. Exact applied commit and integrated evidence are tracked in `Implement.md`. |

## BOOK-FRM local source pin

| Item | Observed value |
| --- | --- |
| Local source root | `D:\Dev\Repos\book-dissect\books\BOOK-FRM` |
| Book ID / raw input | `BOOK-FRM` / `00_input/《凡人修仙传》（校对版全本+番外）作者：忘语.txt` |
| Manifest raw SHA-256 | `2fc1698410418bf136448807335c6359bf515b75e6f9c1e1d1f443a1c928e6cc` |
| Current raw SHA-256 | `248fd9e25c08c97297841b9b6c04757e1f08dba7bb6c736f4a598d830c26327a` |
| Current normalized SHA-256 | `ced89e5ff46d4fa15c9493c53e20348111ada61a5a805ea729b39d5e577f30c8` |
| Audit state | `source.reviewed=false`; no reviewed chapter cards; stored automated pass predates the 2026-08-16 source modification. The whole-corpus fingerprint therefore remains unresolved. |
| Narrow checked slice | `CH0001`–`CH0010`, direct chapter files compared against the current normalized-text offsets and manifest character counts: 10/10 match. This is a narrow extraction check, not resolution of the raw hash mismatch. |
| Game repository handling | Keep original text local. Commit only chapter IDs, relative paths, concise paraphrase, knowledge/age constraints, and rights state. |

The directly audited packet is [Source-Packet.md](../content/Source-Packet.md) with proposed mapping in [Source-Game-Mapping.md](../content/Source-Game-Mapping.md). It establishes Han Li is ten at CH0001, Wuyan is thirteen, Mo Dafu is over sixty, and many supporting characters have no exact age stated. CH0006 includes group basics and straw-dummy practice before Mo shifts Han and Zhang to the unnamed formula after a month. The opening slice has no dated, canon combat encounter: CH0004 is supervised traversal; CH0010 states Han is restricted from weapon practice. CH0012 recalls one childhood group fight and Han being beaten, but does not date it relative to that restriction. CH0015–CH0019's bouts are watched by fourteen-year-old Han, who does not participate. Any new attack/combat interaction must be classified as `GAMEPLAY_ADAPTATION`; do not present it as a new source event, imply the CH0012 memory's date, or grant Han Zhang's technique.

## U0 regression evidence

At candidate base `720e254…`, the existing W1 regression was hardened against a missing enemy, missing `HealthController`, and invalid zero `max_hp`. Godot 4.7.2 run after project import:

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path apps/rpg-godot --scene res://tests/nps/w1_chapter_flow_runner.tscn --quit-after 2600
```

Observed `W1_RESULT passed=31 failed=0`, process exit 0, `SCRIPT ERROR=0`, and `W1_FAIL=0`. Log: `D:\Dev\Repos\_verification\g07-g08-mega-20261019\integrator-u0\w1-fail-closed-rerun.log`. The runner intentionally exercises a failed-save case that logs an `ERROR:` line, and the engine still reports existing shutdown resource warnings; this is not a clean-log claim. This is the old W1 test fixture, not a Fanren gameplay test. The complete legacy matrix remains pending the F-lane runner integration.
