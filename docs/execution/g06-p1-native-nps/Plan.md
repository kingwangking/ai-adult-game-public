# G06-P1 → P2 implementation plan (source-first, no invented RPG engine)

> **P2 更新（2026-10-17）：** 与原始 DataManager/SaveFileManager 共用文件的 durable Activation/Checkpoint/Receipt 已实现并经多进程、阶段性 OS.kill 与 GUI/Playground/Save-Reload 测试；详细 [P2-Report](P2-Report.md)。P2 的**正式 Canon/XP/Inventory/角色关系实际提交权接线仍未完成**；下文未勾选的全业务验收 Gate 保持 OPEN，不得因为测试成功而整体勾选 P2。

> Implementation branch source is the actual original 2026-09 `stesproject` Godot project, *not* the old isolated G05/P23 prototype or migrated Flare. Parent architecture: [G06 NPS PR #26](https://github.com/kingwangking/ai-adult-game/pull/26). This is staged work, not an authorization to merge or use paid APIs.

## Gate P1 — native composition (partially verified)

- [x] Exact official original Godot RPG source SHA pinned; license texts preserved.
- [x] Godot 4.7.2 fresh headless import and native process boot (exit 0), **with warnings/errors**.
- [x] Same Level Scene now hosts NPS Conductor with existing player/camera intact.
- [x] Conductor↔Stage minimal lifecycle; four distinct media types all external-owned Scenes.
- [x] Native Godot 21-case smoke proof of cue / local hotspots / audio / motion / pause / return / abort.
- [ ] Native GUI 5–10 minute operation, camera/input interaction and screenshots; fix source/plugin art warnings based on actual root causes.
- [ ] Verify original upstream's actual movement, attack, interaction, transfer and save/load after NPS overlay.
- [ ] Audit external visuals, fonts, plugin and all redistributable assets, including no orphaned CC/source rights.
- [ ] Independent exact-source/PR Review.

## Gate P2 — actual Host outcome semantics

- [ ] Reuse original template's existing Game State/Save owner as sole authority, do not create another SaveManager.
- [ ] Implement durable `EventActivationId/CheckpointEffectId` receipts via existing saved game state and legal player action dispatch.
- [ ] Fixed Canon event may be presented by NPS but only Host validated resolution may commit once. Reset state if stage fails.
- [ ] Skip/Abort/Interrupted/Failed/Replay all observable, allow safe return to Level, no duplicative XP/items.
- [ ] Separate process crash after confirmed Explore effect, before final Host outcome, after Host commit before UI ACK, and read-only replay test.
- [ ] Keep all baseline RPG attack, inventory/Save/Load, level travel and NPC fixed dialogue operational.

## Gate P3 — real diverse content and author efficiency

- [ ] Demonstrate a **truly readable, inspectable handwritten letter** (not generic heading text), pure music/voice emotional performance, panel-based illustration and actual internal animated media from approved sources.
- [ ] Maintain character/location identity, Chinese typographic precision, provenance, rights and Godot media codec pinned.
- [ ] Three non-isomorphic author tasks measure net edit time and manual glue; 2/3 ≥25% glue or reused type >30 mins triggers comparison to Dialogic/other mature author tools before expanding custom code.
- [ ] Real native Windows GUI/audio experience and player/Owner aesthetic assessment.
- [ ] Never require online model for fixed story/required media.

## Gate P4 — controlled AGI Character Runtime

- [ ] Runtime optional, default off; explicit call budget/provider/knowledge boundary, fresh play instance, cancellation, fallback.
- [ ] Preserve Canon/save/quest ownership and privacy; no unauthorized purchase/API or unlicensed character/voice.

**Order**: finish P1 native GUI + upstream rights/audit; implement P2 Host lifecycle; P3 diverse authored content; P4 optional Agent. Avoid increasing StageConductor responsibilities or turning original template into a bespoke engine.
