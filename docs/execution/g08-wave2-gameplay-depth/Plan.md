> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# G08-W2 — Local Codex Full Execution Plan

**Read [Program](../../program/G08-Wave2-Gameplay-Depth.md) and [Spec](Spec.md).** This docs-only plan is stacked on planning parent PR #46; it MUST start implementation later from **fixed + independently reviewed #47 runtime exact HEAD**, not this docs-only branch alone.

## Wave 0 — Reception of remediation and planning (first)

- Check PR #47 CURRENT HEAD, independent Review and exact P1 closure; confirm no newly introduced parser issue in a virgin Godot import and source code. Until then stop this step at **PLAN_READY / EXECUTION_BLOCKED_BY_F-G08-47-01**, while letting the *existing* local #47 fix proceed.
- Record new source SHA, base branch, Review URL; list #47 maps/actors/combat/UI/stages interfaces and previously unverified GUI/Continue facts. Fast gap delta, reuse actual template files, ensure no duplicate engine.
- Integrator owns shared `project.godot`, FRMWorldLevel and map routing, Player/Input, DataManager/SaveFileManager, CampaignState, Host/NPS/Global. Agents only own their respective paths/scenes/tests.

## Wave 1 — Five owned full-feature packages (rolling independent multi-Agent execution)

- **A world**: actual multi-area navigable world spaces and real collision/wayfinding in existing scenes, hazard/scene identity/return loops; procedural visual placeholders improved through controlled assets without inventing further canon.
- **B combat**: active enemy behaviors with genuine attacks, hit reactions, robust control, tactical use of W/R/F and weapon/gear resource persistence; failure/restart loop that does not settle fixed Canon events, XP or quest flags.
- **C people**: existing characters act as world agents in constrained time/identity/knowledge scope; private memory and encounters persist only in authorized Explore fields; no automatic Live service.
- **D audiovisual**: replace selected existing sparse NPS/cue scenes with audiovisual sequences and environmental art/audio/combat feedback; reliable skip/replay/error fallback; licensed assets only.
- **E product/QA**: unified menus, input guidance, HUD, enemy/skill/quest effects, interactive save and continue, settings/accessibility, clean checkout import test, whole game process-run validation, real Windows build.
- **I Integrator**: no second canon authority or save architecture; accept only narrowed interfaces and tested results; package one continuous route not disconnected demos.

## Wave 2 — Product-grade integration + tests

- Verify all prior regressions and new negative cases; initial clean import on no `.godot` cache. Distinguish editor plugin inherited warnings from **new game-specific parser errors**. Do not hide the failure via second import.
- Verify actual user-facing mechanic boundaries (attack telegraphs/collision/health/stamina/mana/dodge, skills vs enemies, NPC knowledge, NPS cue/skip/replay).
- For native Windows process restart: save resources/equipment/exploration/NPC memory→quit→launch new process→Continue→replay no duplicated rewards; isolate test profile and capture before/after data.
- The prior #47 Owner instruction skipped GUI this round; do not retroactively claim GUI pass. If future Owner continues skip, record NOT VERIFIED and proceed technical iteration.
- Create reproducible private Windows Debug package, zip and hashes, exact tested/source SHA, independent whole-package Review.
- No auto merge/public publishing/unauthorized model tokens, stay CH≤99.

## Wave 3 — One concentrated Owner play then bulk changes

Single whole-build preview after technical gate, collect major issues and fix in bulk; do not ask the Owner to approve each tiny button or scene.

## Handoff

[Local Codex task](LocalCodex-Task.md). Maintain [Implement ledger](Implement.md). This planning work does not modify G08 #47 in-flight fixes or web-side book-dissect workflow.
