# U3 Iteration Design — 2026-10-20

## Baseline and intent

- Build from the independently reviewed PR #44 candidate at `ba0a3bd4ce81c3da8675bb1ec8d1676cda88f173` (PR #44 base planning HEAD `720e254a202c06cde0361e6c4ac39137b85005e6`).
- PR #44 is Open/Draft/Unmerged. Its final exact-HEAD Review reports no blocking source findings and explicitly allows feature iteration alongside Owner play. The complete Windows GUI journey and Owner's product verdict remain open.
- Extend the playable adaptation of the actual 《凡人修仙传》 source. Do not introduce another setting, rewrite already reviewed CH0001–CH0010 findings, or treat an existing source adaptation as a novel-fidelity guarantee.
- The source packet is directly audited from the owner-provided local `BOOK-FRM` chapters. The integrated iteration boundary is CH0011–CH0069, split into five source-grounded game-chapter arcs. Generated chapter summaries were navigation only; source decisions were checked against the local chapter files. Raw novel text remains local and read-only; repository content uses concise original paraphrases, chapter anchors, timepoints and rights state. See the dated U3 source rows in `Source-Pins.md` and `content/U3-Source-Packet-20261020.md`.

## Product and system decisions

1. Continue with the existing Godot 4.7.2 Top-Down RPG, `FRMCampaignState`, `DataManager`/`SaveFileManager`, Host, NPS conductor/outcome ledger, Dialogue Manager, player UI and scoped NPC adapter. Add source-specific content and thin adapters. Do not add a second save store, world runtime, quest database, media player, engine or Agent framework.
2. Keep Han's known facts and player-visible chapter state timepoint-scoped. A training interaction, memory, stage, AI response or exploration flag cannot change a fixed source outcome or grant an unsupported technique, realm, victory, item, age or chronology.
3. Route new authored story performance through the existing catalog and Host settlement. New no-reward story beats must be idempotent and save/replay-safe. NPS stages and character/Agent text remain projections, not Canon authorities.
4. Keep optional NPC simulation default-off and local/deterministic for this candidate. It receives only Host-derived, current-timepoint observations; no live provider, network request or API key is connected (`LIVE NOT TESTED`).
5. New art/audio in this iteration is internally authored or code-drawn and tracked as `local_internal_unlicensed` until provenance and distribution rights are established. Technical package readiness is not asset or adaptation clearance.

## Source-boundary and iteration strategy

- The Source Steward checked the continuation from CH0011 through CH0069. This arc contains the sealed bottle and eight-night observation, the four-year transition, watched gate bouts and fixed medical/threat outcomes, bottle experimentation, Li's training, Mo's fixed confrontation, the six-month valley return, and the CH0068–69 physician-call/courtyard endpoint. It does not establish an early player-victory combat, curing Li Chang, or reaching Changchun Gong layer seven. Exact proposed chapter/map IDs are recorded in the source-game mapping before implementation.
- First use the audited continuation to expand exploration, time passage, cultivation/training understanding, actual character interactions, optional NPC context, authored media and UI as one coherent player experience.
- Where the source has no player victory, preserve that outcome. Where the source establishes a fight, make the combat controls and required result playable while keeping canon rewards/techniques sourced. Do not force every chapter into combat.
- Integrate work in batches across the world, NPS, characters, Agent and UI packages; then run the whole candidate matrix and create an internal Windows Debug package for review and concentrated Owner play.

## Exit criteria for this iteration

- A continuous New Game path advances from the reviewed CH0001–CH0010 baseline through the directly audited new source boundary with clear time jumps and chapter cues.
- New character conversations and optional NPC use correct identities, ages, knowledge/timepoint limits, and no Canon write capability.
- At least one new source-backed authored multi-modal event is playable, skippable, replayable and safe to continue after save/reload.
- Exploration/progression/combat controls have source-grounded outcomes; save/Continue and read-only replay do not duplicate effects.
- Regression results, Windows export/import/startup, package hashes, evidence and remaining risks are recorded against exact source/HEAD.
- Stop at the whole-candidate independent Review and Owner product-acceptance gate. Do not merge, mark ready, or publish.

## Integrated candidate result — 2026-10-20

The runtime candidate is `c560d5a2dc1a2acaf7f6a0027ca8d943fbf624eb` on `codex/g07-g08-u3-expansion-20261020`. The Integrator consolidated the world maps, CH0020 multi-modal performance, Host receipt/map binding, source-limited Mo NPC context, character/dialogue lane, UI story journal, source-bounded age correction, and regression cases before building the Windows internal package. Godot 4.7.2 full regression passed 27/27 process cases. The new world runner passed 83/83; campaign-state migration passed 20/20; the Li stage contract and playback runners passed 20/20 and 24/24; the existing opening path passed 91/91. Full test and build evidence is [here](../evidence/u3-integration-20261020/README.md).

The package export and responsive window startup are technical checks only. Integrator did not complete a manual full-campaign GUI journey. The exact-candidate independent Review and Owner concentrated product play remain required; adaptation and third-party resource rights remain unresolved. Keep this PR Draft and do not merge or publish.
