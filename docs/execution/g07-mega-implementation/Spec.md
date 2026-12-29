# G07–G08 Mega Implementation — Campaign Spec

Status: **U3 integrated technical candidate; product acceptance and exact-HEAD independent Review pending.** This spec follows the current Owner override in [AGENTS.md](../../../AGENTS.md); older W1-at-a-time instructions are historical and superseded for development.

## Goal

Continue the playable adaptation of 《凡人修仙传》 with the player as 韩立, using the existing Godot RPG, Host-owned Canon/save state, NPS conductor and scoped NPC adapter. The current U3 delivery extends the reviewed CH0001–CH0010 opening through source-bounded CH0011–CH0069 events. It is an internal technical candidate, not a licensed or Owner-accepted product.

## Required integrated behavior

- Continue normal game progression through the sealed bottle, four-year time jump, gate observation, Li Feiyu's fixed aid/threat, medicine and training, Mo Dafu confrontation, possession aftermath, six-month valley return and CH0069 courtyard arrival.
- Add connected exploration spaces, cultivation/timepoint state and player input without inventing source events, victories, diagnoses, cures, age certainty, powers, techniques or rewards.
- Preserve identities, age certainty, knowledge scope and fixed outcomes across character dialogue, optional AI NPC context, authored multi-modal performance, UI, save/Continue and read-only replay.
- Route durable story effects through the existing Host/NPS and save architecture; keep optional NPC inference off by default and no live model, network or credential connected.
- Run the integrated regression matrix and produce an internal Windows x64 Debug package with reproducible evidence.

## Source and adaptation boundaries

- Use `D:\Dev\Repos\book-dissect\books\BOOK-FRM` as read-only source. Keep original prose out of Git; repository material may contain chapter anchors, concise paraphrases and limited factual quotations required for engineering traceability.
- Treat CH0011–CH0069 as a selected, directly checked slice. The full-corpus raw hash mismatch remains unresolved, `source.reviewed=false`, and source possession does not grant adaptation or distribution rights.
- Mark traversal, interaction pacing and UI representations as gameplay adaptations where the novel does not specify them. Keep the CH0069 minor nonsexual and outside relationship mechanics.
- Reuse the current Godot/Host/NPS/UI/save stack; no new engine, generic runtime, provider, paid API, external disclosure, merge or release is in scope.

## Acceptance and gates

U3 technical acceptance requires the connected source-bounded content, correct timepoint/Host outcomes, replay-safe authored performance, useful exploration/progression/UI, passing integrated regressions and an exportable Windows candidate. Evidence is recorded in [Implement.md](Implement.md) and the [U3 evidence packet](evidence/u3-integration-20261020/README.md).

The full packaged campaign has not been manually played by the Integrator. Keep PR #45 Draft and stop for exact-HEAD independent Review plus Owner concentrated product play/feedback. Do not claim product GO, merge, rights clearance or public distribution.

## Plan references

- Execution and wave plan: [Plan.md](Plan.md).
- Current U3 integration decisions and exit criteria: [U3 Iteration Design](integration/U3-Iteration-Design-20261020.md).
- Cold-start execution packet: [LocalCodex-Task.md](LocalCodex-Task.md).
