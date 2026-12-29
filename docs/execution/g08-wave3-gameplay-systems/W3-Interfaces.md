# W3 Lane Interfaces and Acceptance Checklist

## Stable integration contracts

| Producer | Request/result | Integrator behavior |
| --- | --- | --- |
| World/Nav | existing `discovery_requested(map_id, discovery_id)` and local route interaction IDs | verify map, proximity, route/time prerequisite and Host-owned acceptance; no new Canon event |
| Combat | transient `EncounterLocalOutcome` dictionary/resource with encounter/profile, defeated/failed/retry and resource deltas | display/re-arm local encounter; reject Canon XP, quest, inventory, progression or NPS receipt mutation |
| Cultivation | typed temporary `PracticeLoadout` with stable ID and allowed modifiers | validate age/chapter/unlocked skill/time; persist only as a gameplay-adaptation field using existing Host/DataManager path and versioned migration |
| NPC | existing interaction request plus bounded Explore topic ID and current context | validate actor/profile/map/location/chapter/proximity/privacy before recording current approved private memory; never save raw untrusted Agent text |
| UI/media | view-model signals for route hint, local outcome, skill/resource status, NPC prompt | render current authoritative state; no state writes from UI, media or NPS Stage |

## W3 exit checklist

- [x] Two or three already-authored CH<=99 zones selected and all normal progression prerequisites confirmed.
- [x] Two routes/landmarks have tested physical collision and matching visible affordances; discovery/return works and repeated discovery does not repeat effects.
- [x] Two meaningfully different gameplay-adaptation enemy profiles use real collision, attack timing and damage; at least one dodge/counter, defeat and retry is state-verified.
- [x] Optional practice runs ×3 and defeat/retry ×2 without Canon/XP/inventory/quest/NPS receipt change.
- [x] A legal practice loadout affects a combat/resource result; locked technique and resource underflow are refused; current and prior saves survive migration/reopen.
- [x] Correct source-timepoint NPC interaction is readable/in-range; absent/wrong chapter/actor/out-of-range/future facts refuse; permitted private Explore feedback survives valid save/Continue without Canon change.
- [ ] Primary controls/objective/result/status are readable; W/R/F hints do not conflict with arrow movement; pause/skip/replay do not leave input/audio leaks.
- [x] Godot cold native import succeeded on a cache-free project copy, then the regression matrix plus W3 scenarios ran on that same imported copy with captured process exits and real assertions (44/44).
- [ ] Partial: real Windows GUI opening-session Save → OS-process exit → normal Continue → committed NPS read-only replay passed; the exact save stayed at 6,132 bytes / SHA-256 `BED1057FA42C57E39C52145F1A6BAFDE9CBA467214D5C495FC72600FB74A49C6`. This session only reached CH0001; W3 later-chapter loadout/private Explore persistence and old/invalid-save byte preservation remain unverified.
- [x] Private Windows x64 Debug package has source, EXE and ZIP SHA-256 manifest and a responsive isolated startup. Real opening-session GUI evidence is captured; full W3 route and Owner visual/audio judgment remain separate open gates.
- [x] Independent exact-source Review at `472aea6109f57c31059023213c749007f9fa9b39` reports no blocking findings; PR remains Draft/Open/Unmerged. Owner play and rights remain separate and open.

Evidence for headless and package checks: `evidence/w3-integration-20261020/README.md` and `evidence/review-fix-20261020/README.md`. Real opening-session process/replay evidence: `evidence/live-session-20261020/README.md`. Remaining checks are full W3-specific late-chapter GUI play (including practice loadout and private Explore across process restart), Owner visual/audio judgment, and old/invalid-save byte-preservation. Technical package and the bounded opening-session route are verified; they do not establish full W3 product acceptance.

Focused state/process rerun on 2026-10-21: `evidence/focused-state-20261021/README.md`. The clean-import run passed the practice-loadout (23/23), CH0074 recovery (43/43), private Explore world flow (109/109), and separate-process native Save/Continue fixture (3/3 + 13/13). It confirms the stable W3 fields and Host recovery behavior at the regression level. Its process writer uses deterministic fixture state; the actual late-state packaged-game GUI Save → process exit → Continue remains unverified because candidate window capture timed out twice. Keep the preceding GUI checklist item partial. The cold editor import also repeated the Dialogue Manager editor-plugin `DMCodeEdit` nil-times-float script error already present in prior W3 logs; it remains distinct from these passing game test processes.

Owner-directed status on 2026-10-21: keep the late-state GUI item **OPEN / NOT VERIFIED**. With the package window foregrounded, the captured screen showed CH0001 Han family village (age 10) and no save in the isolated profile; `sky` still failed its frame capture. See [the foreground capture and retry record](evidence/focused-state-20261021/README.md). W3's independently reviewed source gate is clear, so the incomplete E4 product check does not block a separate W4 productization stack; it does not mark W3 or the overall game accepted.

## Fixed boundaries

- Canon/timepoint remains Host-owned and capped at CH0099.
- All optional encounter, training and clues are labeled `GAMEPLAY_ADAPTATION`; no synthetic novel outcomes.
- No upstream `book-dissect` task, content ingest, novel or CH0100+ work, new provider/runtime/dependency or public distribution.
