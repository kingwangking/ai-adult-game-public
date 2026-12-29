# G07–G08 Mega Implementation — Documentation / Handoff

Status: **U4 integrated internal technical candidate; full GUI validation was skipped for this run at the Owner's instruction and remains NOT VERIFIED; exact-HEAD independent Review and Owner product acceptance remain pending.** This page records the current handoff for [Draft PR #45](https://github.com/kingwangking/ai-adult-game/pull/45). It does not approve merge, product GO, rights clearance or distribution.

## Candidate

- Work branch: `codex/g07-g08-u3-expansion-20261020`, isolated from the primary checkout.
- U3 runtime source: `c560d5a2dc1a2acaf7f6a0027ca8d943fbf624eb`; later commits add the migration regression, full-matrix evidence and documentation.
- Base: PR #44 exact reviewed HEAD `ba0a3bd4ce81c3da8675bb1ec8d1676cda88f173`.
- Source boundary: selected, directly checked BOOK-FRM CH0011–CH0069, following the existing CH0001–CH0010 opening. Full original prose remains in the local source repository.
- Runtime path: existing Godot 4.7.2 RPG with Host-owned canonical state/save, NPS conductor/settlement/replay, existing character/dialogue/UI and default-off local scoped NPC adapter.

## Verification and playable package

### Current U4 extension

- U4 connects treatment and Li Feiyu's decision (CH0070–0073), age-18/eighth-layer technique training (CH0074–0075), a summarized Caixia night raid/death-pact outcome (CH0076–0095), and the return-home performance (CH0096–0099). This is a connected summary adaptation, not thirty independently playable chapters.
- The Host owns mana/stamina, technique use, map routing, chapter flags and one-time story receipts. NPS stages provide interactive dialogue, original code-drawn cues and procedural local audio; they cannot award Canon or rewards. The U4 runner proves the integrated code path **23/23** and the full Godot regression matrix is **33/33 processes, 0 failed**.
- Current U4 Windows package location and hashes: see [U4 evidence](evidence/u4-expansion-20261020/README.md). Startup smoke is not full play verification. Movement was not observed, and the Owner instructed us to skip manual GUI play for this run. No GUI checkpoint was completed or waived as passing; combat, treatment/training/raid/return media, fresh-process Continue and read-only replay remain **NOT VERIFIED / OPEN**.
- Two consecutive window-state capture timeouts ended the current automated GUI-control attempt. No coordinates or keyboard result are inferred from tests. Resume from the new package using the GUI checklist in the U4 evidence README.

- Godot regression wrapper: **27/27 process cases passed**; all ordinary processes exited 0 and the wrapper detected no parser/compile errors. U3 world is 83/83, campaign state/migration is 20/20, opening path 91/91, character lane 147/147, scoped NPC 57/57, UI 49/49, Li performance 20/20 contract + 24/24 playback. Exact summary, logs and package build records: [U3 evidence](evidence/u3-integration-20261020/README.md).
- Internal Windows Debug launcher: `D:\Dev\Repos\_verification\g07-g08-u3-age-range-20261020\package\Run-Internal-Playtest.cmd`.
- The package imports/exports and starts a responsive window. This proves technical startup only; the Integrator did not complete the whole packaged campaign by manual GUI.
- Adaptation rights and third-party asset distribution rights remain unresolved. Keep this package private/internal.

## Review and Owner gates

- PR #44 final Review was a written owner-account COMMENT reporting no blocking source findings. It was not a native GitHub APPROVE and did not prove the full campaign GUI journey.
- PR #45 has no independent Review on its latest exact U4 HEAD. Keep it Draft and unmerged; request exact-head independent Review and Owner concentrated product play before calling acceptance.
- Raw full-book hash discrepancy remains unresolved (`source.reviewed=false`). Novel adaptation and inherited third-party asset distribution rights are not established. Optional live AI inference is **NOT TESTED**. Provenance/rights details are tracked in [Source Pins](integration/Source-Pins.md), the [U4 source packet](content/Source-Packet-CH0070-CH0099-20261020.md) and [U4 evidence](evidence/u4-expansion-20261020/README.md).

## Cold-start references

Read [Spec](Spec.md), [Plan](Plan.md), [Implement ledger](Implement.md), [LocalCodex Task](LocalCodex-Task.md), [Current State](../../status/current-state.md), [Source Pins](integration/Source-Pins.md), [source packet](content/U3-Source-Packet-20261020.md), [source-game mapping](content/U3-Source-Game-Mapping-20261020.md), and [U3 evidence](evidence/u3-integration-20261020/README.md). Check the live PR before making any status claim.
