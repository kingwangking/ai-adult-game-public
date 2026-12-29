# G08-W4 — Productization Execution Ledger

**INTEGRATED TECHNICAL CANDIDATE — 2026-10-21.** W4 uses the exact W3 PR #51 source-reviewed runtime baseline documented in [W4-Source-Pins](W4-Source-Pins.md). Source review at `472aea6109f57c31059023213c749007f9fa9b39` had no blocking findings and closed P1 `F-G08-51-01`; PR #51's current `1794dca` adds only W3 evidence/status documentation after that code head. Runtime candidate source is `f48278060f684ec57f5e9eb0fbf00031c49dcf2f`; later commits on this W4 branch add evidence/status documentation only. W3 late-state GUI Save→exit→Continue remains **OPEN / NOT VERIFIED**. W4 Owner GUI/AV acceptance, independent Review, and rights remain open; the candidate is not merged or released.

| Gate | Required record | State |
| --- | --- | --- |
| W4.0 | Reviewed W3 exact-HEAD source; source pin, rights, storyboard, perf baseline | COMPLETE; W3 late GUI gate remains separately open |
| W4-A | Existing-world atmosphere/camera/readability | Map-art distinction implemented; normal-renderer art-crop capture/difference 6/6 and route/exploration 132/132; game-camera composition and full-game GUI readability open |
| W4-B | Actual player combat feel, animation, input correctness | IMPLEMENTED; combat patterns 37/0, cultivation/combat 61/0; subjective timing/feel open |
| W4-C | Existing in-period NPC/NPS staging and audio | IMPLEMENTED; treatment 58/0, Caixia raid 150/0; audio/perceptual GUI acceptance open |
| W4-D | Onboarding/controls/UI/font/focus/accessibility | IMPLEMENTED; `ui-flow` 57/0 and focused accessibility 17/0; real-window keyboard/typography acceptance open |
| W4-E | Clean-native Godot, cross-process Save/replay/preferences, performance/soak, private Windows Debug | Reliable-exit cold matrix: 48/48 pass, 48/48 codes captured as 0, clean import; export ZIP/startup verified; 30-minute NPS cleanup soak 1,727 cycles / 1,800.472 s; packaged gameplay Save/Continue and GUI performance open |
| W4-F | Honest GUI/AV evidence and Owner single playtest feedback loop | Candidate launcher and two Owner walkthroughs prepared; OWNER GUI/AV OPEN / NOT VERIFIED |
| W4-I | Shared-core integrated product candidate from reviewed W3 | INTEGRATED at runtime source `f482780`; no new CH0100+ content or shared Host/Save schema drift |
| Full W4 Review | Exact final code/pack review, remediated blockers, documented deferrals | PR #52 P1 `F-G08-52-01` fixed in `72e478f`; real exit-7 and null-code negatives pass; full 48-case cold matrix has 48 captured exit=0 results. New exact-HEAD independent review remains pending |
| Source story ceiling | CH0099 / no future novel production in Codex | FROZEN |
| Release/merge/rights | Internal only Draft, rights not cleared, no auto merge | BLOCKED |

**Integrated evidence:** [W4 integrated validation packet](evidence/w4-validation-20261021-f482780/README.md) links the superseding [reliable-exit cold matrix](evidence/p1-exit-capture-20261021/README.md), five-launch headless startup sample, completed 30-minute cleanup soak, and export manifest/hash. The earlier 48-case logs are retained as history; the new run is authoritative for process exit status. Invalid-UID fallbacks, empty translation CSV, and exit-time ObjectDB/resource notices remain recorded.

**W3 GUI record:** [W3 late-state Save/Continue attempt](evidence/w3-late-save-continue-20261021/README.md) is OPEN / NOT VERIFIED; the current capture attempt timed out twice before a frame and sent no input.

**Remaining technical/product gates:** a Windows-process working-set sample was only 5.1 MiB / 1.1 MiB private for the headless soak and is treated as implausible, so memory/FPS are not claimed. The completed soak retained stable root/audio counts but Godot emitted two ObjectDB and one resource-use shutdown notices. The packaged EXE was verified for headless startup only; its exported template disables `--scene` overrides, so automated test-scene Save/Continue could not be invoked from the package. Owner must test the actual GUI route and packaged persistence. Full-game GUI readability/audio feel, actual 20–40 minute play comfort, and asset/novel distribution rights remain unaccepted or uncleared.

**The owner may authorize continued coding without having played W3/W4**; such permission does NOT retroactively approve unverified GUI/media product quality or any release.
