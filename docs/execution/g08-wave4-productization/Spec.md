# G08-W4 Spec — Integrated Player Experience, Visual/Audio Quality and Windows Product Reliability

**Current state (2026-10-21):** W4 execution is active on `codex/g08-w4-productization-20261021`, based on W3 PR #51 HEAD `1794dca1d407f82bfdba72d5d8516cd5356f5b1e`. Its runtime source matches the independently reviewed source at `472aea6109f57c31059023213c749007f9fa9b39`; later commits on #51 changed evidence and status documentation only. W3 late-state GUI Save→process-exit→Continue remains **OPEN / NOT VERIFIED**, and does not count as W4 evidence. See [source pins](W4-Source-Pins.md) and [current ledger](Implement.md). Reference [W3/W4 Master Program](../../program/G08-W3-W4-Gameplay-and-Productization.md) and [Shared Acceptance](../g08-w3-w4-shared/Acceptance-and-Interfaces.md).

## 1. Product definition

Convert W3's meaningful mechanics into a **cohesive, approachable, replayable and audiovisually intentional single-player Godot RPG experience** through existing 《凡人修仙传》韩立 CH0001–CH0099 story. A player shouldn't need test commands or developer notes to know where to go, which button acts, why combat failed, which abilities currently work, what changed after an NPC dialogue, how to pause/skip an authored cutscene or recover an older save.

**Not in scope:** CH0100+ storyline, switching protagonist/novel, creating new unrelated game genre/engine, automatic live/paid NPC inference, unlicensed source material/public release, importing `book-dissect` pipeline, replacing the current authoritative Save/Host/NPS.

## 2. High-quality coherent product slices

**W4-V1 / Beginning onboarding (currently source-valid opening CH≤99):** From title New Game, actual introduction; player moves, interacts, discovers first meaningful goal, reads narrative/dialogue, understands skill locks and save/continue; can find the next original story step. Don't use developer shortcuts as normal gameplay. Correctly portray younger Han at earlier chapters, and prevent later NPC/skill knowledge leakage.

**W4-V2 / Mature existing scenario (already valid later CH≤99):** From a legitimate chapter-approved save/checkpoint after relevant training, enter playable Shen Shou Valley/existing Cai Xia-related map; navigate, recognize dangers/targets, fight with meaningful enemy behavior and W/R/F techniques, receive correct loss/win/feedback, talk to available NPC, experience one approved NPS stage. No new fixed original battle result.

**W4-V3 / Durability & revisit:** Save within the normal game, exit Windows process, relaunch normal Continue, check map/gear/resources/discovery/private memory, replay a previously committed existing NPS event read-only; no resource/quest/XP duplicate; corrupt save remains intact and UI can start new session without crashing. Repeat after relevant schema migrations. Product GUI proof requires actual GUI driving/observation, not a headless scripted runner.

## 3. Major product-quality lanes and evidence

| Lane | Actual player-visible deliverable | Acceptance expectation / negative cases |
| --- | --- | --- |
| **W4-A Scene direction & environmental art** | Distinct readable Valley/road/raid/homeward existing-area scene staging, layered obstacles/decals/parallax/light where appropriate, correct collision/silhouette, camera focus/transition/pan, authored visible entry/exit | At least two world zones obviously distinguishable in captured GUI, terrain/obstacles match collision, player never disappears behind scene geometry, low-spec fallback & source/rights manifest |
| **W4-B Combat feel & control polish** | Noticeable hit/impact/telegraph animation, enemy danger readability, measured skill/evade/counter timing and latency, UI feedback on W/R/F Mana/Stamina/Health, fair restart flow and input buffering when needed | Real attacks/iframes/weapon/resource behaviors reflect Host; poor FPS cannot cause double/ghost hit; pause/skip stops combat if intended; no permanent soft lock on defeat |
| **W4-C Character staging, NPC & NPS media** | Current in-world NPC placement/orientation/animation, response clarity, authored NPS scene blocking, camera transitions, soundscape/music/voice-safe design with accessible subtitles, skip/replay cleanup | At least two existing CH≤99 NPS/character situations feature perceptible staged visual/audio difference in actual GUI **if tested**; missing media falls back without crash, no AI/future knowledge or reward authority |
| **W4-D Product UX / accessibility** | An understandable title/onboarding/tutorial, integrated map/journal/task goal, combat/gear/cultivation statuses, usable dialogue focus, save/Continue/error prompts, remappable/clear input hints if feasible, pause/audio/text accessibility | Keyboard-only normal play complete, screen scaling and Chinese typography at 1280×720, 1920×1080 and non-default window modes measured; input captures/timepoints correct, no hidden essential hint |
| **W4-E Stability, QA, performance & provenance** | No uncaught errors on clean first import and 40+ existing regression processes, representative 20–40m designed player route, 30m technical soak where feasible, actual packaged Win x64 source/binary/ZIP SHA and asset provenance | No new parser/load errors, not leaking media/timers/scene nodes during skip/retry/warp; Save→OS restart, read-only replay, old/corrupt save; record measured timing/fps/memory not made-up 60fps PASS |
| **W4-F Pack operations and feedback triage** | One-click private launcher, safe isolated profile, readable screenshot/log evidence (subject to authorized GUI), known limitations + reproduction steps, prioritized owner feedback queue and batch fix passes | The tool does not silently publish/overwrite player saves, package doesn't contain unlicensed copied novel text/secret keys, GUI/AV evidence status truthful |
| **W4-I Integrator** | Single source branch combines all final assets, player interactions, NPS/Save state and QA; coordinates approved scene/menus/resource migration, captures exact final HEAD evidence | Exclusive shared core writes and compatibility, owned media licenses, baseline regressions, no unauthorized W3 feature drift |

## 4. Acceptance matrices and targets

**Functional gates are objective; feel/visual quality is partly subjective, never auto-passed by headless tests.**

- Player route: title → choose New Game → find an objective without debug UI → travel/do existing-Canon task → unlock only source-time lawful skill → use ability/gear in existing training scenario → NPC → NPS → save/quit/Continue → see persistent state, replay idempotent.
- Combat UX: player can distinguish enemy windup vs actual hit, successful evade, counter hit/failure, resource cost and defeat; recorded actual GUI/media when Owner permits. Verify input focus in menus and cinematics.
- Quality/resolution: capture comparisons at 1280×720 and 1920×1080 and one non-default window size; ensure legibility, Chinese font glyph coverage, avoid clipping/occlusion, preserve controller and keyboard mapped commands; if screenshot not captured, mark media NOT VERIFIED.
- Performance: instrument same source SHA on representative actual Windows hardware for startup time, in-scene frame time, hot reload, memory growth after repeated stage skip/retry. **Targets set after measured baseline**; 60fps or 30m is a quality design goal, not an assertion or universal hardware guarantee. Inconclusive means NOT VERIFIED.
- Audio/asset: all audio cues clean on skip/mute/reload, no residual players; missing asset fallback; any imported font/image/audio carries provenance + usage/license or remains internal-only.
- Host/save/privacy: W2's existing fresh-process Continue and `readonly_replay` remain passing; GUI fresh-process normal save is distinct and must be reported honestly; no story Canon reward/age/knowledge changes.
- High-stakes product gate: Owner consolidated GUI/AV play when available. If Owner skips, game source development and automatic validation can finish but W4 **PRODUCT ACCEPTANCE stays OPEN**, no production/release GO.

## 5. No fake completion

- Do not count a test scene screenshot as a normal full-game interaction, an automated NPS cue result as excellent scene staging, or test fixtures as user-driven persistence. Mark separate per-evidence-grade status.
- Product slice can prioritize 2–3 **existing** zones/scenes for quality, instead of promising entire CH0001–99 at cinematic fidelity. Any untouched areas and remaining placeholders listed explicitly.
- No substitute for real source rights; internal Debug candidate can be previewed privately only when allowed. Main merge/release requires separate Owner approval.

**W4 deliverable:** integrated, reproducible Windows internal product candidate + reviewed source, scoped stable gameplay/UI/media, actual regressions, provenance/manifests and consolidated Owner-feedback plan. All status evidence written only after implementation.
