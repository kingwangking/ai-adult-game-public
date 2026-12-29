# G08-W4 Productization — Documentation / Developer Handoff

**Read:** [Program](../../program/G08-W3-W4-Gameplay-and-Productization.md) → [W4 Spec](Spec.md) → [W4 Plan](Plan.md) → [Shared acceptance](../g08-w3-w4-shared/Acceptance-and-Interfaces.md) → [Implement](Implement.md) → [W4 Codex task](LocalCodex-Task.md).

## Source prerequisites

W3 MUST have an integrated and **independently reviewed** source candidate based on W2 #49. Pin newest exact W3 HEAD at time of execution and capture known defects and open experience gaps. This docs-only W4 Plan is not a runtime base and should not result in Codex checking out an old W2 branch and reimplementing W3. Allow W4 storyboards/art/license/profiling prep in parallel but not unreviewed final runtime integration.

## Mature source reuse

- Reuse actual local Godot top-down/RPG 2D CharacterEntity/Health/StateMachine/Inventory, G08PracticeEnemy/HitBox/HurtBox, G08CultivationCombatAdapter.
- Reuse FRMExplorationMap, original existing map IDs/discoveries and environment/missing asset fallback.
- Reuse Dialogue Manager, FRMNPCPresenceActor, FRMCharacterProfile and Host-owned personal Explore memory. NPC Agent default deterministic/offline; future runtime knowledge router produced in `book-dissect` is not an automatic service dependency.
- Reuse NPSStage/NPSConductor/Ledger and existing authored CH≤99 events; animate **presentation only** without altering plot result IDs or durable rewards.
- Reuse DataManager/SaveFileManager and W2-proven normal Continue/read-only replay. Existing regression harness clean copy not replaced.
- Prefer engine built-ins (AnimationPlayer, Camera2D, AudioStreamPlayer2D, Control/Theme/Font) over external author-less GitHub asset imports. If third-party material enters, license/attribution/source + archive manifest are mandatory.

## Agent lane outputs

Every W4 lane supplies meaningful before/after scene/interaction (and screenshots where authorized), `changed_paths/source_sha`, referenced reused components, visual/audio/asset rights list, focused tests, regression failure/negative cases, and a narrow shared integration contract. Single Integrator connects and owns global changes. PRs remain Draft. Do not reopen story content production as a workaround for feeling short.

## QA & approval

Demonstrate W4 P4-V1/V2/V3 with true pass/NOT_VERIFIED matrix. Technical and human GUI gates distinct: no owner test means no visual/perceptual/long-session acceptance; a responding title does not constitute game play. Product quality report should prioritize actual user experience gaps, not file counts/feature screenshots. Windows artifact internal only; source adaptation and media redistributions rights not cleared.
