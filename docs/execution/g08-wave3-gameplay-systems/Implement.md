# G08-W3 Execution Ledger

**Planning/base source:** PR #49 exact HEAD `4ae0acf0de40d877ca569724f8fbe173b59c4946`; independent exact-HEAD review found no P0/P1/P2 and leaves the Draft unmerged. PR #50 is the separately reviewed docs-only master plan; its W3 implementation approval is limited to this local gameplay wave. W2 40/40 clean-import matrix, scripted 3/11/7 process phases and private Windows Debug package are baseline evidence only, not W3 outcomes.

| Phase | W3-specific deliverable | Current status |
| --- | --- | --- |
| W3.0 | Source pin, player-loop delta, owned paths and lane contracts recorded in `W3-*.md` | COMPLETE; source `4ae0acf0de40d877ca569724f8fbe173b59c4946` |
| W3.1 A | Physical exploration/landmark loops in existing world | COMPLETE; integrated `cc8213a` |
| W3.1 B | Multi-behavior enemy combat, real collisions and recovery | COMPLETE; integrated `126bf3e` |
| W3.1 C | Practice cultivation/gear and persistence contract | COMPLETE; integrated `baf2d3d` |
| W3.1 D | Correctly situated NPC world reactions/private Explore | COMPLETE; integrated `81e829c` |
| W3.1 E | Human-readable HUD/goal/skill/media game feel | COMPLETE in integrator commit `3f6e2a3` |
| W3.1 F | Clean-source/process-save QA and private Windows package | COMPLETE in integrator commit `3f6e2a3` |
| W3.1 I | Shared-core integration and one continuous player loop | COMPLETE in integrator commit `3f6e2a3` |
| W3.2 | New test outcomes, final exact source and Windows ZIP hashes | COMPLETE; 44/44 matrix and private Windows x64 Debug package recorded in evidence |
| W3.3 | Exact-head independent source Review / consolidated Owner GUI | Source Review PASS at `472aea6`; opening-session GUI/process route PARTIAL; full W3 Owner acceptance OPEN |
| CH0100+ story | Owner freeze | FROZEN |
| Merge/release/IP | Draft; adaptation/media redistribution clearance absent | BLOCKED |

See `W3-Gap-Delta.md`, `W3-Source-Pins.md`, and `W3-Interfaces.md` for the execution contract. During integration record exact lane commits/paths, commands and exit codes, clean import, old-save migration, package source/hash and unresolved findings. Do not reuse W2 test counts as W3 evidence, invent outcomes, or modify upstream `book-dissect` work.

## Integrated W3 result — 2026-10-20

- Runtime began at PR #49 exact HEAD `4ae0acf0de40d877ca569724f8fbe173b59c4946`; planning remained pinned to PR #50 exact HEAD `08697bcbcdc76cf5c3173b8c859fd5a617942cf0`. The W3 candidate is stacked on PR #49's branch `codex/g08-wave2-gameplay-depth-20261020`.
- Draft PR [#51](https://github.com/kingwangking/ai-adult-game/pull/51) is Open/Unmerged against PR #49's branch; its current exact head is tracked by GitHub. Do not merge before independent review and Owner acceptance.
- Lane commits: D NPC `81e829c` (lane source `7eaa179d8f382ee993dae2cfefe60041731ed0dc`); A exploration `cc8213a` (source `2570cdf76cb1bf64f689115b7450955b81ad71d8`); C loadout `baf2d3d` (source `78026d1e8ff9ad258a67201707b9bfc5509a23f7`); B combat `126bf3e` (source `8ac391a34d0eda1d902cc9c11c2181651550f6d1`). Integrator `3f6e2a3cf6aca87e63fed6aa7ca571a44b6be7c8` owns shared Host/save/UI wiring and regressions.
- Final Windows Godot **4.7.2.stable.official.ed1daf0bf** cold-import harness: **44/44 process cases PASS**, exit 0, on the cache-free imported copy. Focused W3 results: exploration 132/132; world flow 109/109; NPC presence 57/57; combat patterns 30/30; practice loadout 23/23; integrated U4 flow 35/35. W3 save compatibility: legacy write 4/4 and legacy Continue 1/1. Full log and summary copies are in `evidence/w3-integration-20261020/`.
- Windows x64 Debug embedded-PCK package was built from integrator source commit `3f6e2a3cf6aca87e63fed6aa7ca571a44b6be7c8`: import 0, export 0, isolated GUI startup smoke responsive with no parser error. EXE SHA-256 `8bc556d0a4bc87aaae2b955c27323bbdc51fcdb151718b1e0d82278e0fdcccb2`; ZIP SHA-256 `e5b7938d9ee542fcf5572a62f9eb950ec508a8e51eb231cab7a21a04b2427297`. Internal artifact location and full manifest are in the evidence README.
- At that integration checkpoint, human GUI/audio and exact-head independent review were **NOT VERIFIED**; the later review and live session are recorded below. The private package establishes technical runnability only; adaptation and inherited asset redistribution rights remain unestablished. CH0100+ remains frozen; no merge, GO, or release is claimed.

## PR #51 review remediation — 2026-10-20

- Review of exact HEAD `8da532397de85b496346995fa82cbf4d34356c9d` identified P1 `F-G08-51-01` for intermittent CH0074 Host death/retry restoration and a diff-check failure from trailing whitespace in captured logs. Both were reproduced locally and addressed in fix commit `d88b2e254ea978e676fb0980bad0ae7f69323c84`; implementation and evidence details are in [review-fix record](evidence/review-fix-20261020/README.md).
- The Host now acknowledges a retry only after the player has stable HP, `move` state and controls, and the encounter revalidates the acknowledgement before restart. Delayed player disable requests use latest-request-wins; async recovery is bounded and canceled on map exit. Tests consume explicit retry/end signals rather than fixed-frame timing.
- Three separate cache-free full regression runs passed **44/44** each; each U4 player flow passed **43/43**, combat patterns **33/33**. Three additional isolated-profile U4 stress processes passed **43/43** each. The Windows Debug package was rebuilt from the fix commit; import/export and startup smoke pass.
- Checked-in log copies have whitespace-only normalization; original generated outputs remain in their run folders. `git diff --check` is clean after normalization.
- Independent exact-source re-Review at `472aea6109f57c31059023213c749007f9fa9b39` closed the P1 with **NO BLOCKING FINDINGS**; see Review #5585864786. The opening-session Save/process Continue/read-only replay is now verified below. Full W3-specific later-chapter play, Owner GUI/audio judgment and old/invalid-save byte-preservation remain open. Keep PR #51 Draft/Open/Unmerged and CH0100+ frozen.

## Live Windows GUI/process acceptance — 2026-10-20

The W3 Windows Debug candidate was operated in an isolated profile. This records a real opening-session route and a real OS-process persistence cycle; it does **not** claim that the complete W3 later-chapter systems were all played through the GUI.

- Candidate: `D:\Dev\Repos\_verification\g08-w3-internal-windows-20261020-reviewfix\package\G07-G08-Internal-Playtest.exe`, built from source fix `d88b2e254ea978e676fb0980bad0ae7f69323c84`; EXE SHA-256 `035BB4CFAC72AB63F65A5785B9AE86FE930D6E0E669749F646F7644E2F5E9B0A`; ZIP SHA-256 `41C9B0BAB85490BD4DBDCCFCA1578233FC6D1473E1CDF5D0E52003980BE6D132`.
- Under a fresh isolated APPDATA/LOCALAPPDATA profile, New Game movement and interaction reached firewood gathering (XP increased by 3), berries, family conversation and the third-uncle encounter. The two-beat `CH0001–CH0002 | 离开村庄` presentation completed and Host committed `frm_event_departure_from_home`.
- Pause-menu keyboard activation saved the committed event. After the game process exited, the same executable/profile reopened to the title menu; Continue restored the village and the committed event. The journal exposed the read-only replay entry; replay displayed the authored departure scenes and returned to the map.
- The persisted `save.tres` after the event save, after process restart/Continue, and after replay was **6,132 bytes**, SHA-256 `BED1057FA42C57E39C52145F1A6BAFDE9CBA467214D5C495FC72600FB74A49C6`. It contains the departure receipt/flag and the real opening-session flags for gathered firewood, gathered berries, spoke with family and third-uncle visit. Replay added no save-byte delta or duplicate receipt.
- Windows executable PID after relaunch: `58648`. The profile is isolated at `D:\Dev\Repos\_verification\g08-w3-gui-acceptance-20261020\appdata\`; no default user save was used. The first fresh-session save before departure was 4,879 bytes / SHA-256 `3A071A398B7EBE3A212445C1E34ADB14D36D3CD0116D7C939BD9A1B380552C68`; the departure receipt was then saved explicitly before exit.
- Clean game-window screenshots are in [the live-session evidence folder](evidence/live-session-20261020/README.md). `@oai/sky` window-state capture timed out on two attempts during final-state inspection; OS screenshots were used for the saved and post-replay visual record. No further GUI input was sent after the recovery retry failed.

### Remaining acceptance gates

- This player session stayed in the CH0001 opening and did not exercise later W3 chapter state, `practice_loadout_id`, private Explore memory, optional-practice defeat/retry, or their preservation through a real GUI Continue. Existing 44/44 matrix and focused assertions cover the technical paths but are not a substitute for that player-session acceptance.
- Old/invalid save byte-preservation has not been demonstrated in this real GUI session. Full W3 route readability, input/audio quality and Owner concentrated play remain open.
- The isolated candidate is for internal validation. Licensed-novel adaptation and inherited asset redistribution rights remain unresolved. PR #51 stays Draft/Open/Unmerged; CH0100+ remains frozen. No GO, merge or public release is claimed.

## Late-state GUI retry — 2026-10-21

- Owner brought the isolated Windows candidate to the foreground. The exact package window still showed the CH0001 Han family village map (age 10) with the pause menu open; its isolated profile contained no save. Captured screenshot: [live-window-early-map.png](evidence/focused-state-20261021/live-window-early-map.png).
- `sky.get_window_state` continued to fail with `FrameArrived timed out: timed out waiting on channel` after focus. The normal OS helper was misaligned by DPI virtualization; a Per-Monitor-V2-aware invocation captured the actual game window. No game input or save/Continue action was sent during this retry.
- **Disposition:** W3 late-state loadout + private Explore + practice death/recovery through actual packaged-game Save → OS-process exit → normal Continue remains **NOT VERIFIED**. The existing focused Godot/process assertions remain valid at E2 and do not substitute for that E4 player route. Owner directed us to record this as open and proceed with W4.
- W3 runtime source remains independently reviewed with no blocking findings at `472aea6109f57c31059023213c749007f9fa9b39`; P1 `F-G08-51-01` is closed. This is the source gate for a separate W4 stack, not W3 product acceptance or Owner GO. PR #51 remains Draft/Open/Unmerged.
