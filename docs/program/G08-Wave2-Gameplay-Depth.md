> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# G08-W2 — Gameplay Depth & Whole-Game Reliability · Next large execution campaign

> **EXECUTION STARTED 2026-10-20.** Local Codex executes the game-experience line A–E + Integrator on the existing CH0001–CH0099 runtime; the upstream book-dissection/knowledge route is independent and is not a local task. PR #47's clean-import source gate is satisfied at **HEAD `f634442ee03db57bf63abe73493a777034768733`**, reviewed with no blocking findings; P1 `F-G08-47-01` is closed. The remaining nonblocking P2 `F-G08-47-02` is a regression-harness bootstrap gap and is included in W2.0; it does not reopen the fixed NPC preload P1. Current W2 execution branch and subsequent source pins are recorded in the implementation ledger.
>
> W2 implementation derives from exact reviewed runtime PR #47 HEAD `f634442ee03db57bf63abe73493a777034768733`, not the docs-only PR #46/#48 branch. PR #47 remains Draft/Open/Unmerged. The review separately leaves Owner GUI/product acceptance and asset rights open.

## 1. Player value and the reason for Wave 2

G08-W1 has added connected map traversal/survey in ten CH<=99 maps, optional two-opponent Valley practice, W/R/F gameplay, source-scoped private NPC presence, NPS scene enhancement and a more usable HUD. Repo archives G08 35/35 warm-cache matrix, Windows Debug export/startup and focused 45 combat, 79 exploration, 103 integrated flow, 57 UI checks. The independent clean first-import P1 on #47 is closed on `f634442`; #47's new exact-head review also identified the nonblocking harness bootstrap P2 now being received in W2.0. Full GUI, actual mouse/keyboard combat timing, captured audiovisual quality, Save→OS process restart→Continue, and Owner play remain NOT VERIFIED.

W2 should **deepen and stabilize gameplay**, not clone W1 route markers or keep shipping feature demos as if finished. Stop at CH0099, no new source novel chapter, NPS Canon Stage or Quest/Event; future book content prep is a separate web-led upstream line.

## 2. Full functional production lanes

| Lane | Player-visible whole-package goal | Review and regression quality |
| --- | --- | --- |
| W2-A world/exploration | Replace major illustration-only level surfaces with actual distinguishable navigable zones, obstacle/collision-aligned scenery, line-of-sight/interact affordances, believable transitions/spawns; make quests understandable in-world without debug actions | Map reachability with real collision; transitions, returning/discovery state/save, UI/quest targets; missing asset fail-closed |
| W2-B combat/cultivation | From optional two-opponent practice to a **cohesive, repeatable combat & training loop**: telegraph/attack cooldown/hurt/stagger/dodge/counter/death/retry/resource-feedback/balance, equipped weapon persistence, W/R/F resource and movement mechanics | Actual player input/HurtBox/HitBox against enemies, bounded resource/respawn, no free repeated Canon/XP/stage rewards, no stuck death/control |
| W2-C NPC agency in explored world | Situated movement/behavior/reaction, discoverable routines, meaningful repeat/nonrepeat personal Explore and memory feedback, accessible dialogue and safe knowledge at exact story timepoint | Presence/position/proximity/knowledge/privacy, no remote NPC memory rewrite, no Host bypass, no premature later-story facts |
| W2-D visual/audio/game feel | Replace provisional code-drawn/one-shot tones in **key existing** Valley/raid/treatment/leaving routes with reliable character animations, combat and environment SFX/music, camera pacing, subtitle/skip/pause/replay quality | Licensed/traceable resources, media fallback, synchronized audio/animation states, stop/skip/replay cleanup; explicitly log unverified perceptual quality |
| W2-E product/system confidence | Coherent input tutorial, map/journal/hotkey feedback, resource/gear display, font/settings scaling, deterministic Save/Continue and old schema migration; Windows package usable without reading implementation manual | Fresh checkout first editor import, full 35+ expanded matrix, native Windows physical input route if allowed, **cross-process** save/Continue and read-only replay; evidence SHA/hash and GUI status truthful |
| W2-I single Integrator | Single shared Host/Save/NPS/Player/World and Godot project owner, integrate A–E, preserve original CH≤99 Canon and regression confidence; resolve interface collisions, performance and state bugs in bulk | Exact source SHA, isolated profile, clean first import (new scripts zero Parser Error), all process exit results, packaged debug Windows artifact, independent exact HEAD Review |

**Priority**: correctness P1 from #47 -> W2 gameplay depth + real player loop -> systematic presentation/UI/QA polish. Rendering/animation should be meaningful and authorized to distribute; do not fabricate a GO just because a test scene/headless marker passes.

## 3. Execution waves

**W2.0 Remediation reception, source pin and gap delta (short)**: wait for #47 independent new-HEAD Review marking `F-G08-47-01` resolved, verify source SHA/diff and regression on clean first import; do not reimplement this remediation in a competing branch. Compare G08-W1 delivered A–E with player experience targets. Check original owned paths and familiar reusable template/plugin integration. Lock scope/compatibility contract. If #47 remains failing P1, prepare W2 plans only, **not** substantive new game implementation off failing source.

**W2.1 Massive parallel full-function work packages**: Codex multiprocess agents own isolated resource/test/scene areas, one Integrator owns project.godot, `frm_world_level.gd`, player & global input, DataManager/SaveFileManager, CampaignState, NPS Catalog/Conductor/HostBridge. Deliver complete W2-A/B/C/D/E lanes in Draft PRs (or clearly tracked integration commits), auto tests per lane and cross-game invariants. No micro-approval for every enemy, animation or bug; reuse mature Godot components/actual template code.

**W2.2 Whole-candidate integration and explicit failure paths**: assemble playable chain inside already approved CH≤99: menu/validated QA checkpoint → explore alternate zone → real enemy variety → W/R/F movement/combat + HP/Mana/Stamina → NPC feedback → varied two NPS performances → real Save→exit Windows OS process→relaunch Continue→read-only replay. Test old state/schema migration and build-package integrity. No direct script calls setting unearned story flags to claim a player path; optional isolated QA fixture must carry DEV_ONLY and not pollute formal save.

**W2.3 Independent Review and Owner consolidated experience**: source/Host/save/security and clean import Review on exact candidate HEAD; capture real GUI controls/audio/screenshot if Owner authorizes and tooling works. When skipped or timed out, mark NOT VERIFIED and avoid misleading 'product accepted' claims. If only P2 gameplay defects remain, continue bulk adjustments; fix P0/P1 first. Produce Windows internal Debug package, clean-source import logs, QA route/fixtures, test summary, EXE/ZIP SHA and known perceptual/rights deficits.

## 4. Gate, independence, rights

- **CH0099 playable narrative ceiling** remains absolute; new CH0100+ novel GameArc/schemes are not Codex tasks. Upstream [book-dissect PR #12](https://github.com/kingwangking/book-dissect/pull/12) runs independently and does not add a downstream wait condition.
- No new Host authority, reward duplications, unapproved Live LLM/paid service, stealth content or publication of unlicensed original text/third-party assets. G08 story outcome and on-screen NPC knowledge must respect provenance.
- **No auto merge** of #47, #46, this plan, or W2 gameplay PRs. No unauthorized public distribution. All source/GUI/owners gates distinct.
- W2 output is a substantially deeper game experience and reliable save/build, not a fiction chapter count or a new generic system architecture.

## 5. Executable handoff

See [Local Codex W2 task](../execution/g08-wave2-gameplay-depth/LocalCodex-Task.md), [Spec](../execution/g08-wave2-gameplay-depth/Spec.md), [Plan](../execution/g08-wave2-gameplay-depth/Plan.md), [Implementation ledger](../execution/g08-wave2-gameplay-depth/Implement.md). No Code or authored game assets delivered by this documentation-only plan.
