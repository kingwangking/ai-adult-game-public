# Project Skill Selection Record

Status: **Bootstrap Selection V1 / no new installation** (2026-10-08). Source authority: this project. Method: `personal-assets:project-skill-selection` stable v1.0.0.

> **Historical skill-selection snapshot:** The engine-TBD statements below describe 2026-10-08. Active Draft PR #64 uses Godot 4.7.2 with native scene, script, export and focused runner workflows; see [Current State](../status/current-state.md). This note does not install a new skill or change project authority.

## Current engineering reuse route (2026-10-25)

`engineering-reuse v1.0.0` is installed at [the project-local Skill](../../.agents/skills/engineering-reuse/SKILL.md) from `kingwangking/personal-assets` PR #20 exact Draft HEAD `c6d5aeef4001931a64331e48ea70532cc98b46c9`. In the GAME-R isolated worktree, five source files matched that SHA; installer dry-run, apply and `--verify` returned exit 0. The installation task used its pinned-source and offline installer workflow. Current Codex session discovery of the project-local Skill and a second player-feature consumer are still unverified. Use the route for bounded reuse checks; project ownership, Host/Save/Canon and asset rights remain authoritative. The historical selection below describes its date, not current installation state.

## Historical classification (2026-10-08)

- `project.kind=software`; **greenfield game product**, stage = product discovery / requirements.
- At this bootstrap snapshot, runtime/engine/shape was **TBD**; the active #64 candidate now uses Godot 4.7.2, without implying merge or release approval.
- Recurring tasks expected: research/product design, future game UI/UX, AI-assisted production, build/tests and code review, asset provenance, optional bounded NPC-Agent integration.
- Current stage needs **no added executable game-engine skills**. Game-specific installation before choosing engine would distort architecture.

## Inspected actual local skill environment (2026-10-08)

Inspected the authorized Windows machine's `C:\Users\LOCAL_USER\.codex\skills`, `C:\Users\LOCAL_USER\.agents\skills`, `C:\Users\LOCAL_USER\.claude\skills` directory names (metadata only).

Observed Codex directory entries: `.system`, `figma-generate-design`, `figma-generate-library`, `figma-implement-design`, `frontend-design`, `playwright`, `screenshot`; observed `.agents/skills/impeccable`. Existence **does not prove successful invocation, suitability, or permission for this project**. External skill source/version or bundling hasn't been audited.

## Selected minimal set

| Capability | Choice | Scope | Current status / ownership |
|---|---|---|---|
| Project lifecycle & Campaigns | Personal knowledge assets `software-engineering.execution-model`, `ai-working.functional-campaign` | routed knowledge, not installed skill | **Selected guidance**, review applicability; project docs own live state |
| Repository review | Codex native review capability (if available in active harness) or independent GitHub reviewer context | built-in / task runtime | **Selected review approach; concrete tool availability to verify when used**, do not duplicate as external package |
| Project documentation/ADR | `docs/` and repository-native four-file execution protocol | repository-native | **Selected; no external skill necessary** |
| Frontend visual craft | existing `frontend-design`, possibly `impeccable` | task-conditional | **Deferred until chosen game's real UI work**; not preinstalled into repo |
| UI automation | existing `playwright` | task-conditional | **Deferred until applicable playable/web UI stack**, not presumed suitable for arbitrary engine |
| Game engine test/toolchain | engine-native tooling / maybe specific future skill | project-local if needed | **Historical 2026-10-08 status**; active #64 uses Godot native import, focused runners and Debug export without a new project-local skill |
| NPC Agent framework | applicable mature Agent/SDK references | task-conditional | **Unselected** until C-AI value gate |

No project-local skills have been installed or copied. This is an **intentional minimal selection** under the mandatory selection process, not a skipped governance step.

## Reevaluation triggers

At accepted concept and engine selection (C02/C04), inspect actual relevant `SKILL.md` and installer/license/version and then select only needed project-local skills; do not copy system skills or all global tools. At real gameplay UI/asset task, review above candidates for fitness and overlap. Any installation gets a separate recorded reference and scope, with project product requirements ahead of method.

## Routing

`AGENTS.md` links here during skill selection, review and recurring implementation work. Do not load this record for ordinary prose/creative generation.
