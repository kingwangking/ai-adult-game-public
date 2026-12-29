# G08-W2 — Implement / Next-wave Ledger

> **2026-10-20: LOCAL W2 EXECUTION STARTED.** Runtime source pin is PR #47 exact HEAD `f634442ee03db57bf63abe73493a777034768733` on `codex/g08-gameplay-first-integrator-20261020`, PR #47 Open/Draft/Unmerged. Independent exact-HEAD Review reports no blocking findings and closes P1 `F-G08-47-01`; nonblocking P2 `F-G08-47-02` is the cold-source harness path mismatch. Current implementation branch: `codex/g08-wave2-gameplay-depth-20261020`, based directly on the reviewed runtime HEAD. The upstream knowledge/dissection line is separate and is not a local deliverable.

| Gate | Current evidence | Status |
| --- | --- | --- |
| W2 input runtime | G08 PR #47 exact reviewed HEAD `f634442ee03db57bf63abe73493a777034768733`, 89 paths; clean first import and 35/35 independent matrix verified on this exact source | PINNED; CH0099 ceiling |
| #47 independent Review | P1 `F-G08-47-01` closed. Nonblocking P2 `F-G08-47-02`: full matrix does not use the imported cold copy | P1 CLOSED; P2 RECEIVED INTO W2.0 |
| W2.0 clean import/matrix bootstrap | Regression harness routes all cases to the first-imported clean copy and asserts the project path; exact W2 working tree cold run | **35/35 PASS**, runner exit 0 |
| W2 source SHA pin | Work branch `codex/g08-wave2-gameplay-depth-20261020` starts at reviewed #47 `f634442ee03db57bf63abe73493a777034768733` | PINNED |
| W2 A/B/C/D/E lanes + Integrator | A/B/C/D feature packages integrated; E/Integrator process-safe Continue and end-to-end test matrix integrated | IMPLEMENTED |
| W2 integrated clean import / 40-case matrix | First native import on a fresh copy with no `.godot`, then all 40 processes run on that imported copy; exact source `0cfe4e9b6408d7153fa523b75943fa6a24668daa`; no new script parser errors | **40/40 PASS** |
| W2 private Windows Debug package | Godot 4.7.2 x86_64 Debug export, ZIP validation and isolated Windows GUI startup smoke from exact source `0cfe4e9b6408d7153fa523b75943fa6a24668daa` | **PASS** |
| W2 Draft PR / independent Review | PR #49 remained Draft/Open/Unmerged at exact HEAD `084e1c1d48692722e5117c2461398c69e8bdeffd`; independent review confirms the process-replay P2 is closed and reports no P0/P1/P2 findings | REVIEW CLEAR; OWNER OPEN |
| W2 Owner play/feedback | Product acceptance from concentrated game experience | OPEN |
| CH0100+ runtime | Explicit Owner freeze; only other upstream web line may prepare future novel assets | FROZEN |
| Merge/Release/Rights | No Owner GO or rights clearance | BLOCKED |

**Source/fact boundary:** PR #47 independent exact-HEAD review was substantive COMMENT from the connected account, not native APPROVED; its written decision is no blocking findings, P1 closed, with a nonblocking P2 harness gap. W2 PR #49 was independently reviewed at exact HEAD `084e1c1d48692722e5117c2461398c69e8bdeffd`; the reviewer reports no P0/P1/P2 findings and confirms that post-Continue replay goes through the authored Stage and NPSConductor. The scripted test calls `skip_all()`, so it does not establish full audiovisual playback or GUI/Owner acceptance. The W2.0 and integrated cold-source run outputs are recorded here. GUI/Owner play, online agent quality, licensing/redistribution rights and merge/release remain separate gates. No CH0100+ preparation is assigned to local Codex.

## W2.0 — source intake and clean matrix bootstrap

- Source baseline: PR #47 exact HEAD `f634442ee03db57bf63abe73493a777034768733`; PR #47 `https://github.com/kingwangking/ai-adult-game/pull/47`; PR #48 plan review `https://github.com/kingwangking/ai-adult-game/pull/48` is no-blocking planning-ready. PR #47 independent re-review `https://github.com/kingwangking/ai-adult-game/pull/47#pullrequestreview-5582047843` closed `F-G08-47-01`; `F-G08-47-02` remains a nonblocking P2.
- Fixed `apps/rpg-godot/tools/test/run-regressions.ps1`: all 35 processes now run against the clean project copy created with `.godot` and `.git` excluded, after the first native editor import. The runner asserts every case uses this imported copy; parser/error and exit-code checks remain strict.
- Godot 4.7.2 cold-source run: **35/35 PASS, 0 FAIL**, runner exit 0, empty first `.godot` cache confirmed, first import `parser_error=False`, all cases marked/exit checked. Summary: [regression-summary.txt](evidence/w2-source-intake-20261020/regression-summary.txt); detailed native stdout/stderr and all case logs remain under `%TEMP%\g07-g08-ui-qa-ai-adult-game\20261020-162214\logs`.
- Runtime story cap CH0099. Upstream book-dissection line is independent; no novel content read/processed here.

## W2.1 — A/B/C/D/E packages + Integrator

| Lane | Owner | Status | Source/tests |
| --- | --- | --- | --- |
| A — world/exploration | W2-A | IMPLEMENTED / INTEGRATED | Commit `48539e4cfd0db8d351b51337bfbdd4d1736167f8`; hidden ravine now has two rejoining routes, six visible colliding thorn obstacles, clearer return/discovery signs; focused Godot 4.7.2 run **86/86** and integrated cold-copy runner PASS. GUI not verified. |
| B — combat/cultivation | W2-B | IMPLEMENTED / INTEGRATED | Commit `20cb44e55e6853f0ae1450094bd0e2ea6e33de38`; R evade/restored HurtBox + target-locked counter window, tuned strike, and negative/fallback coverage; focused Godot 4.7.2 run **54/54** and integrated cold-copy runner PASS. GUI not verified. |
| C — situated NPCs | W2-C | IMPLEMENTED / INTEGRATED | Commit `50a844754492ce3a4054f729313dc426db45952f`; portrait idle-breath resets on bind/absence and pauses during dialogue; presence run **47/47**, character lane **147/147**. No collision/Host/save ownership changes. GUI not verified. |
| D — audiovisual/NPS | W2-D | IMPLEMENTED / INTEGRATED | Commit `e73bb95e09f678113eb66bb2505f8dad925db4a7`; Caixia cue fades/pacing, deterministic authored PCM accents, subtitle cleanup/fallback; Caixia run **143/143**, treatment shared-helper regression **51/51**. Reused repo-local art; no external assets/dependencies. GUI and sound quality not verified. |
| E — UX/QA | Integrator | IMPLEMENTED / INTEGRATED | Commit `4380310` validates existing Continue saves before exposing the normal title action and gives a recoverable error. A fresh OS process now uses the normal Continue action, starts the saved map's existing `NPSConductor`, and replays the authored departure Stage. The replay returns `readonly_replay`, keeps the single settled Host receipt and progression, and leaves the save bytes unchanged. Focused phases passed **3/3**, **11/11**, and invalid-save **7/7**. |
| I — integration | Integrator | INTEGRATED | Started at reviewed PR #47 source pin and keeps shared Host/Save/Input/Global surfaces centralized. Integrated all A/B/C/D packages; added isolated UX process-restart and clean-copy matrix coverage. |

### W2.1 integrated fresh-import and regression evidence

- Godot 4.7.2 run against exact code commit `0cfe4e9b6408d7153fa523b75943fa6a24668daa`: **40/40 PASS**, 0 failures, exit 0. Full summary and detailed selected logs: [evidence/w2-integration-20261020](evidence/w2-integration-20261020).
- The run copied the project without `.godot` or `.git`; confirmed cache absent before the first native import. All 39 subsequent test processes use the same first-imported copy, enforced by the regression runner. All cases have `parser_error=False`; each required durable result marker and zero exit code was checked.
- Added clean-copy regression cases for the deeper hidden ravine, dodge/counter combat, and separate-OS-process Save→normal Continue→map restoration→actual `NPSConductor` Stage replay. The replay must emit a `readonly_replay` Host receipt, preserve XP, inventory, and quest state, retain one committed event, and leave the durable save byte-for-byte unchanged. The regression now starts this runner as a project test scene so project autoloads and NPS types are initialized exactly as in the game. Existing Dialogue Manager invalid UID fallback warnings and shutdown resource/ObjectDB diagnostics still appear in selected existing resource loads; they do not present as new game-script parse errors or test failures.
- Process continuation is **headless and scripted**. Full human GUI exploration, visual perception/audio quality, and Owner concentrated product approval remain **NOT VERIFIED / OPEN**.

### W2.2 private Windows candidate

- Reused the checked-in `Windows Desktop` x86_64 Debug/embedded-PCK preset and existing packaging Runbook. Godot 4.7.2 first import and export both exited 0; isolated package launched a responding Windows window with the expected title and no parser/compile error.
- Build source is exact code commit `0cfe4e9b6408d7153fa523b75943fa6a24668daa`; complete manifest, summary and selected import/export/startup logs are in [evidence/w2-integration-20261020](evidence/w2-integration-20261020).
- Private playtest ZIP: `D:\Dev\Repos\_verification\g08-w2-internal-windows-20261020-p2-fix\G07-G08-Internal-Playtest-Windows-x64-Debug.zip`. SHA-256: `dc0aabb968d97a90135c51aca7e2bfc81f05d643a935ec40995f94c9c979f184`. Executable SHA-256: `8a12dab7bb7eb7393f3f34d3d03a0d8311845e609a46264d9821780ad85944b2`. Unpacked launcher: `D:\Dev\Repos\_verification\g08-w2-internal-windows-20261020-p2-fix\package\Run-Internal-Playtest.cmd`.
- This is a technical startup smoke only. Full human gameplay traversal, visual/audio product quality, Owner acceptance, and redistribution rights remain unverified/open.

## W2.2 / W2.3 — integration and gates

The W2 candidate, expanded 40-case clean-import matrix, and rebuilt private Windows technical package are complete. Draft PR [#49](https://github.com/kingwangking/ai-adult-game/pull/49) is open against the exact reviewed #47 runtime branch and remains unmerged. The first exact-head Review's post-restart replay gap is addressed: the fresh process now uses normal Continue, replays the authored departure Stage through the map's `NPSConductor`, confirms `readonly_replay`, checks no duplicate rewards, and confirms the save file is byte-identical. Independent exact-head Review at `084e1c1d48692722e5117c2461398c69e8bdeffd` reports no findings. Full human GUI traversal, full audiovisual playback and Owner concentrated play remain open. No merge or public release is claimed or authorized. Story stays frozen at CH0099.
