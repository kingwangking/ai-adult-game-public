# GCH-OPEN-01 B3 七玄门攀行背景候选 C

Status: `ART_PROVISIONAL / INTERNAL_RESEARCH_ONLY / NOT_OWNER_APPROVED / GEOMETRY_NOT_VERIFIED`. This is a full-screen environment candidate for composition review. It is not runtime art, a gameplay screenshot, a collision map, or a claim that the route is ready to consume.

## Gameplay anchors supplied by GAME-I

The logical canvas is 1024×576. The route and story anchors supplied by the integrator are:

| Feature | World point(s) |
|---|---|
| From-town entry | `(76,470)` |
| Briefing | `(170,310)` |
| Bamboo slope | `(304,392)` |
| Rock-wall ascent | `(510,398) → (510,178)` |
| Rock rest at 42% | `(510,306)` |
| Fixed rope on rock face | `(686,276) → (800,128)` |
| Rope rest | `(734,214)` |
| Noon cutoff | `(922,390)` |

The actual mechanic is ascent along a fixed rope attached to the rock face, not crossing a suspended bridge or a deep gorge. The walkable connector from `(800,128)` to `(922,390)` must remain open and legible as a descending trail. No new location or story beat is introduced here.

GAME-I reports current collision as world bounds plus three blockers: `(94,145,24×30)`, `(840,93,26×28)`, and `(851,432,28×26)`. There is no climb-platform polygon in the inspected implementation. The rest point tolerance is `0.42 ± 0.055`; the accompanying phrase “rock 20+ world units” was not further scoped and is not treated as an art dimension. These facts define limits, not a complete terrain/collision contract. Painted ground must not be treated as walkability proof.

The initial implementation files were read in the dirty `local-valley-integration` worktree at the time of production. Their hashes recorded in the predecessor candidate A note are historical inspection evidence; recheck the live integration tree before consumption because its working files may have changed.

## Candidate source and provenance

- Generated image source: `C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-882bcce4-8373-48c9-9f7e-ec480de39307.png`.
- Repository copy: [candidate C](20261029-GCH-OPEN-01-B3-qixuan-climb-background-candidate-C-ART-PROVISIONAL.png), 1672×941 px, 4,165,699 bytes, SHA-256 `F8EE1C9E1CDC9166AEF9C6B1813BD2F6B62C179465C03CE2080F043274FA50B2`. The original output is retained byte-for-byte; it is near 16:9, not exactly 1024×576.
- Candidate C was a targeted edit of the prior provisional candidate B, to replace the rejected bridge-like construction with rock-face rope climbing and a more continuous trail. The source B image SHA-256 is `337B0043599FE8275B54BB231824901DF4D6AB1C1AA16A51F3F7D2028C82C1F0`; B was also an unapproved candidate, not source game art.
- Style-only reference: [B1 front-room candidate](GCH-OPEN-01-B1-01-front-room-ART-PROVISIONAL.png), SHA-256 `48F3A38E15AA598E231A0BFC84FB9EEC40331467D1A81FE790A55E107A939ADA`. It informed the warm hand-painted/ink-edged finish only; no image pixels or source art were copied.
- Prompt intent: single Chinese mountain-trial environment, attached rope on solid rock, natural rest ledges, bamboo slope, continuous walkable trail between the supplied anchors; no characters, labels, text, UI, icons, signage, baked collision markers, or newly invented story.

## Diagnostic projection and review

- [Coordinate overlay C](20261029-GCH-OPEN-01-B3-qixuan-climb-coordinate-overlay-C-DIAGNOSTIC.png), SHA-256 `B43616D0107847047340B1D15E211B959F14F07FF3E63EDDE7E7F32B4B33BDF0`. It projects the supplied 1024×576 world points proportionally to the candidate image dimensions. Magenta indicates rock/rope target segments; cyan dashed indicates the walkable connector target. It is an inspection aid, not runtime art.
- The image now reads less like a literal suspended bridge than candidates A/B, and presents several connected-looking rock ledges and a bamboo approach. It still contains strong depth/fog and layered cliff forms. On the diagnostic overlay, the rope-top-to-cutoff connector crosses rock/vegetation without one unmistakable continuous trail; the fixed-rope treatment and each anchor's precise visual correspondence also remain uncertain. This is not a geometry or walkability pass.
- No playable collision polygon has been supplied for the climbing path. The candidate must not be stretched, cropped, or wired to collisions on the assumption that its painted shelves define the current gameplay route. A real integration pass must compare the full-screen scene against actual player movement and adjust the local prototype layout/collision if needed, keeping the specified source beat and route semantics.

## Limits

This image is an authored environment candidate, not a screenshot from Godot. It has not been imported into the runtime scene, tested with player movement, reviewed by WEB-COORD, or approved by the Owner. It is not public-distribution artwork. No game source or collision was modified. Keep it isolated pending a route-aligned composition and explicit art-consumption review.
