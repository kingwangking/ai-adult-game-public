> **历史 Source/Package 证据（E，2026-10-31 归类）**：本记录的“Draft/Open/Main 不变/GO_PENDING/Windows PASS”是历史日期与**精确源码/包**的结果，不是今日实时 PR 状态或当前 CH0001–0010 体验通过。后续相关代码可能已进入主干；请核 [实时项目上下文](../../../governance/project-context.md)与 [执行历史索引](../README.md)，勿按旧任务重新生产或外推测试。

# Owner PR convergence — 2026-10-28

## Exact inputs

- Main: `4f672a5caf1dea0c03d4ae809a4db27fb4dff73f`
- PR #64: `d454eb8e0683ec85187a7c1ff97fcfb97a5db713`
- PR #131: `12ec9db0c9467d2e239b6f81adbc41459e21504e`
- This branch started from main, merged #64, then merged #131 with 60 actual conflicts (58 Godot paths and two project guidance files).
- The final merge commit is the tested candidate; read its exact SHA from Git and the PR.

## Resolution

Every conflicting application path was compared against its #131 stage and retained from the newer #64 stage. No #131-only application source path exists; its 151 unique files are bootstrap audit material and remain in the candidate. The older #131 stage does not add translation keys, world-level functions, or new Save behavior that is missing from #64. These decisions were made after inspecting the differences, rather than by a global merge strategy.

- SaveFileManager: retained fresh independent load with `CACHE_MODE_IGNORE`; older #131 used `CACHE_MODE_REPLACE`.
- Title, settings, dialogue balloon, world UI and NPS: retained subsequent #64 input, layout, safety and accessibility changes.
- Enemy scene: #64 removed an inherited player sprite atlas from the enemy scene.
- Translation CSV: #64 contains every #131 key plus four settings keys; compiled translation resources stay paired with that CSV.
- Stage and combat scripts: #64 adds later presentation and retry behavior; #131 old-only lines were reviewed for semantic loss.
- `AGENTS.md` and `docs/status/current-state.md`: retained newer history and added the current integration/Owner boundary.
- No shared #64 or #131 worktree was modified. No main merge or release was performed.

## Backup image exclusion

The following 14 tracked backup/autosave blobs came from #64 and are excluded from this main-based candidate. They remain recoverable from the #64 parent history. The current game references the normal files, not these backup names.

| Path | #64 blob |
| --- | --- |
| `apps/rpg-godot/entities/enemies/enemy-1.png~` | `6825ab488e6df4d0fc61ef77d85a36394deb2f16` |
| `apps/rpg-godot/entities/npcs/chara-forest.png~` | `ae0d4b2c0cd575d9426f8ddc7b1234a6599ff1d0` |
| `apps/rpg-godot/entities/player/chara-hero.png~` | `dab13d1d59cf5ecdf75436c5d7b94c69f06576aa` |
| `apps/rpg-godot/items/weapons/swords.png~` | `aca7714dac550f80a69fa0b15395a2df396bc5c0` |
| `apps/rpg-godot/scenes/props/.spikes.png-autosave.kra` | `2969afa52740c752553ea0628bff284649c6bbae` |
| `apps/rpg-godot/scenes/props/chest.png~` | `1d8d373d234586dcbbf39f123c7ed5df8bd8b1a6` |
| `apps/rpg-godot/scenes/props/door.png~` | `bb1498578c665b23b040c5b22b4d8737dcd0b375` |
| `apps/rpg-godot/scenes/props/gate1.png~` | `3b95eda046b638d88c738ccd317d4dee77bf96e6` |
| `apps/rpg-godot/scenes/props/lever.png~` | `a898c22e7148ee14eec4ac0512f782852f0d6aa0` |
| `apps/rpg-godot/scenes/props/objs1.png~` | `38029d01098cc65e6eb9ac253d8f979dfb540622` |
| `apps/rpg-godot/tilesets/grounds.png~` | `a48ad94cc01b2c12c5060b290a1516dd8417a825` |
| `apps/rpg-godot/tilesets/grounds_s.png~` | `d69d3f06f2d98fbb3ca46b5f6d03fcda95fa84fd` |
| `apps/rpg-godot/tilesets/tops.png~` | `623553c29230cea45056fff65876924696f71a12` |
| `apps/rpg-godot/tilesets/walls.png~` | `045e80eb1697acacf448aea3c9ba527b657356e1` |

## Verification

### Windows candidate and save boundary

- Game source `280b88977396790fbfe1c59e8f49a2403f9e703f` passed Godot 4.7.2 clean import, package profile check, Windows Debug export, and package headless startup. The 41,277,971-byte private ZIP is `D:\Dev\Repos\_verification\owner-convergence-20261028\candidate-280b889\Owner-Convergence-20261028-Internal-Candidate.zip`, SHA-256 `CA9B9ADCE24BEECD71DCE096D8DA68C8CDBD68B9E9EE83F6E6471051A076FA08`. See [package result](evidence/package-result-280b889.json). The package contains its `LICENSES` directory and is an internal candidate, not a public rights clearance.
- Against that clean source, the normal production title → New Game → authored Han village actions and completed family dialogue → approved NPS departure → pause Save writer exited `0` with `20/0` checks. A fresh Godot process using the same isolated profile then selected Continue, restored the authoritative Host state, and completed read-only replay without changing durable save bytes; reader exited `0` with `19/0` checks. See [process metadata](evidence/normal-save-process-280b889.json). The isolated profile and logs are under `C:\Users\LOCAL_USER\AppData\Local\Temp\normal-save-process-20261028-215236-662be5f3`.
- The malformed-save title flow ran separately in an isolated Windows profile at source `280b8897`: `64/0`, process exit `0`. It verified invalid, missing-journey, unavailable-map, and invalid-player saves remain blocked without changing original bytes. The previously failed five Chinese recovery messages are now imported and displayed as authored two-line guidance. See [bad-save log](evidence/bad-save-280b889.log).
- The earlier merge-only commit `ae525e76557c31d91461371bb227716cdb878360` passed `native-import`, `nps-smoke`, `g08-input-map`, `g08-combat-patterns`, `frm-story-host`, `frm-world-flow`, and `ui-flow`; subsequent application changes were limited to the title recovery copy and translations. This is targeted Host, NPS, combat, world, and UI evidence, not a full campaign replay.

### Real GUI scope

The exported `280b8897` executable was started with a fresh private `APPDATA`/`LOCALAPPDATA` profile. OS window captures show the [title](evidence/title-280b889.png) and the [Han village after pressing New Game](evidence/han-village-280b889.png). The title → New Game transition is `GUI PASS`. `@oai/sky` can send taps but could not hold movement long enough to move Han in this window; movement, interactions, combat, GUI Save/exit/Continue and the timed 5–10-minute play session remain `GUI NOT_VERIFIED`. The process-boundary test above is synthetic authored-state evidence and is not reported as GUI play.

### DPI capture correction and actual GUI play on the final game tree

The earlier two PNGs were captured by a PowerShell helper that was not DPI aware. On this machine, that process saw a virtual 1536×864 screen while Godot saw the physical 1920×1080 screen at 120 DPI, with a 1920×1030 usable rectangle. Its window screenshot was truncated at the virtual boundary. This was a capture defect, not evidence that Godot clipped the controls. The helper was invoked again after `SetProcessDpiAwarenessContext(PER_MONITOR_AWARE_V2)`; the same 1024×576 game window then showed its complete client area. The original two PNGs remain above as provenance for the mistaken finding; use the corrected captures below for visual judgment.

The exact game source at `7c7b9b7c532dde370f3091162db2ec8cf74e7fd9` was exported as a private Windows Debug package. Its 41,277,979-byte ZIP is `D:\Dev\Repos\_verification\owner-convergence-20261028\candidate-7c7b9b7\Owner-Convergence-20261028-Internal-Candidate.zip`, SHA-256 `255B92BDD7E4A04931AFC6E64C36BFFD90DA7EC80D52B02319C0B68A634F2C02`; game project tree SHA-256 `B6FA4873AE5653FBDCD3F4F06384C920DAB91BA11A376915699C05753FA54B2F`. Its [package result](evidence/package-result-7c7b9b7.json) records clean source, import/export/startup exit codes and the package path. The extracted package contains `LICENSES`; this is private technical provenance, not public art or original-IP distribution clearance.

Real OS captures from this exported game show the complete [title with four actions](evidence/title-7c7b9b7-dpi-aware.png), [Han village HUD after Continue](evidence/continue-7c7b9b7-dpi-aware.png), [movement after an extended right-arrow hold](evidence/moved-7c7b9b7-dpi-aware.png), [pause Save result](evidence/save-7c7b9b7-dpi-aware.png), and [restored position after process exit and Continue](evidence/restart-continue-7c7b9b7-dpi-aware.png). In the isolated profile, PID 59156 moved right, saved from the visible pause menu and exited by normal window close. The 4,917-byte `save.tres` had SHA-256 `443DD3E94CF4BC012A73093B548C5FB528BDD89B33E5632041AE6522D3CC8F05`. PID 60040 restarted the same ZIP/profile, selected Continue, and displayed the moved position; the save SHA stayed identical. The screenshot correction and this real movement/Save/Continue path are GUI PASS on this machine.

These captures are at the current Windows 125% scale. A separate 100% OS-scale screenshot, 140% in-game text scale, corrupt-save dialogue screenshots, NPC interaction, combat and the timed 5–10-minute player session remain GUI NOT_VERIFIED. No Godot source layout change was made on the basis of the faulty capture. Existing internal candidate art remains subject to its provenance and Owner usage limits. No main merge or publication is authorized by this evidence.
