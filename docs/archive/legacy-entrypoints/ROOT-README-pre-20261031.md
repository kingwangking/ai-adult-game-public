> **2026-10-31 项目入口**：`main` 已包含 Godot 游戏源码；下文大量 2026-10-08～28 “Draft/Main unchanged” 是各自历史快照，不构成最新任务状态。人类请从 [项目治理](governance/README.md)、[实际结构](governance/project-view.md)、[现行 SRS/GDD](docs/product/game-design/README.md#current-role-route)进入；Agent 请从 [AGENTS.md](AGENTS.md)与[五步入场](governance/agent-onboarding.md)进入。真实状态、设计/艺术/Windows 验收、发布许可分别核对当前 Issue/PR 与证据。
# AI Adult Game — private playable baseline candidate

> **Current isolated integration candidate (2026-10-28):** This branch combines the current game from PR #64 with the main-based technical and audit candidate from PR #131. See [integration evidence](docs/execution/owner-pr-convergence-20261028/README.md) for the exact parents and validation of the resulting commit. The older source and package statements below belong to their dated candidates. Main, release, and final art decisions remain with the Owner.

This main-based Draft proposes the existing offline **《凡人修仙传》 lightweight action RPG**, from the opening through CH0099. It is a complete Godot project, not a merged/released product. Main stays unchanged until independent Review and explicit Owner GO for this PR.

## Play locally

Open [project.godot](apps/rpg-godot/project.godot) in existing Godot 4.7.2 and run the main scene. New Game requires no API key. Arrow keys move; A attacks; E/Enter interacts; **Enter advances dialogue responses**; Esc or the journey button opens menus and Save. The ordinary package uses existing placeholder art; private trial sidecars are separate and excluded from Git/ordinary ZIP.

The tested Windows binary source is `26136d2ef8d48dd336904d3771620c29c8c7806c`. Candidate-specific evidence covers opening gathering/family dialogue/Save→process exit→Continue, a legitimate late seven-cue homeward EU/recovery, and the repaired ordinary fallback's full readonly replay. Software notices are now added through packaging only; executable and embedded PCK bytes stay unchanged. See [current state](docs/status/current-state.md) and the [single candidate packet](docs/execution/bootstrap-playable-v0/README.md) for exact archive/source hashes, screenshots, failures, remaining P2 and audit/Review status.

## Boundaries

Game Host owns Canon, rules, permissions and saves. CH0100+ remains frozen. Private adaptation research and provisional media are not public-release rights. Final art, natural5–10minute pacing and real-model quality remain separate product gates. No auto-merge, release, paid calls or campaign reset; PR #64 production remains independent.

## Historical discovery snapshot — 2026-10-08 (superseded)

The original project-discovery text is retained below for provenance; it is not the current implementation scope or launch guide.
# AI Adult Game

> **Current development route — checked 2026-10-27:** The Owner's priority is complete player-facing Experience-Unit delivery across assigned gameplay, presentation, and integration work. GAME-I alone owns shared-game integration; playable story remains CH0001–CH0099. See [Current State](docs/status/current-state.md), [Project Map](docs/agent/project-map.md), and the [latest evidence packet](docs/execution/r2r-campaign-conversations/evidence/20261026-presence-cr06b/README.md); the [Owner directive](https://github.com/kingwangking/ai-adult-game/issues/80#issuecomment-6399430332) and [GAME-I assignment](https://github.com/kingwangking/ai-adult-game/pull/64#issuecomment-6399437669) define scope.

> **Keep the three refs and package evidence separate — checked 2026-10-27:** [main at `4f672a5`](https://github.com/kingwangking/ai-adult-game/tree/4f672a5caf1dea0c03d4ae809a4db27fb4dff73f) remains integrated truth and contains no Godot project; its C00/C01 discovery status is main-specific. [PR #131 at `12ec9db`](https://github.com/kingwangking/ai-adult-game/commit/12ec9db0c9467d2e239b6f81adbc41459e21504e) remains frozen, Draft/Open, with scoped review complete and Owner merge GO pending. [PR #64](https://github.com/kingwangking/ai-adult-game/pull/64) remains active Draft/Open; remote-tracking `origin/campaign/r2r-game-integration-20261022` points at `09e4ed1e831ab07dcae53dcec7671e845adb1761`, while local HEAD `e315afe661a51817fb55395ca53a6d59a82c2c04` is documentation/evidence-only. Refresh the live PR and worktree before new work. The latest private Windows Debug candidate in the [evidence packet](docs/execution/r2r-campaign-conversations/evidence/20261026-presence-cr06b/README.md) is source `342fd34f2e56ac60390f517e5f9f850ed4391ad3`, ZIP SHA-256 `B60A1E456194C5E00695016B6E4240F31FDCB669E98762D789C4D93371CF9E87`. Its bounded GUI verified five-beat Wind replay, readable high-contrast Save, Save `04536E8C86D639250659D15D14A8A88B8B0188C5F769B29FE805655682C42B68`, actual process exit and fresh Continue with that Save unchanged. The older a7ba package’s Save-text contrast defect was resolved in 342f; the separate Village Q→E same-package regression is recorded against a7ba, not 342f. The `09e` footer/focus GUI is source-only and is not in the 342f binary. These bounded checks do not establish full-game acceptance or `PLAYABLE_CORE_CONVERGED`; no merge, final-art or release GO is implied.

**Historical bootstrap snapshot (2026-10-08): product discovery / new project bootstrap.**

An independent, **adult-oriented AI-era game**. The primary product is a game with playable rules, characters, interaction, presentation, and authored content—not a generic Agent runtime, NPC chatbot, or technical reliability demonstration.

## Core approach

1. **Game first.** A game-world host owns rules, consequences, gameplay, NPC identities/states and save files. A first playable slice must work without requiring AI APIs.
2. **AI-assisted production.** Use AI coding wherever practical; explore mature AI-assisted writing, images, voices, audio, music and video to reduce prototype cost. Human judgment owns product experience, art direction, rights and acceptance.
3. **Optional runtime NPC intelligence.** An explicit opt-in Agent capability may provide identity-aware dialogue, memory and permitted action proposals. The host supplies scoped context and tools, checks requested effects, and remains the only game-state authority. Player-supplied API keys / paid runtime service are possibilities, not a requirement or permission-policy bypass.
4. **Mature reuse first.** Existing game engines, tools, asset workflows and Agent frameworks take precedence over inventing a new platform. `kingwangking/ai-character-runtime` is a **candidate technical asset**, not the mandatory game core.
5. **Player value and costs decide the design.** Compare baseline gameplay to bounded-AI enhancement for fun, latency, development burden, player expense and platform/provider compatibility before widening scope.

## Historical bootstrap boundaries (2026-10-08)

At the 2026-10-08 bootstrap no executable existed. The active Draft #64 now contains a Godot RPG and private Windows Debug candidates; see [Current State](docs/status/current-state.md) for the exact evidence and remaining Owner, rights and release gates. Do not infer final approval from a candidate build.

The intended adult audience, lawful content, consent/age boundaries, distribution rules, performer/voice/model rights, and model-provider usage terms must be evaluated during product design. Never store credentials in the repository.

## Start

- [Agent entry](AGENTS.md)
- [Documentation index](docs/README.md)
- [Product vision](docs/product/vision.md)
- [Current project state](docs/status/current-state.md)
- [Architecture boundary](docs/architecture/host-agent-boundary.md)
- [Engineering governance](governance/README.md)

Repository uses `main` as integrated truth and PR-based changes after bootstrap; product direction must not be silently changed by an Agent.
