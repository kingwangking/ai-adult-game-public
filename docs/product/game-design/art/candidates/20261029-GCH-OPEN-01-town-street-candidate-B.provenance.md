# Qingniu Town Street Candidate B — provenance

Status: `ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL / NOT_OWNER_APPROVED / NOT_RUNTIME_CONSUMED / NOT_RELEASE_AUTHORIZED`. This is one full-screen composition candidate for internal review, not a gameplay screenshot or approved production art.

## Design input

GAME-I supplied a 1024×576 logical layout for the town exploration beat:

| Element | World coordinates |
|---|---|
| Street centerline | `(12,420) → (260,382) → (510,392) → (750,354) → (1010,386)` |
| Street width | approximately 66 world units |
| Inn area | `x=320..616, y=256..424` |
| Third-uncle rear-yard visit | approximately `(338,360)` |
| Wang Hufa roadside interaction | approximately `(666,305)` |
| Player enters from left | approximately `(106,436)` |
| Accompanied exit toward right | approximately `(908,390)` |

The requested player sequence is enter from the left, go to the inn/rear yard, then continue right with the escort. These are composition/interaction anchors; the integrator may align local anchors and collision to a chosen visual layout while preserving that order. No people, words, UI or interaction markers are included in the art.

At inspection the integration worktree was branch `codex/local-valley-integration-20261029`, HEAD `4e312b9c99ccd756cb5a10baa54f2d0b74dc928b`, with local modifications. Relevant local source file hashes:

- `apps/rpg-godot/scenes/levels/frm_opening_town.gd`: `476737A2B29FF11DAA33459BC77F914DA1046D0F25706353A9097EFB7B46DE7F`
- `apps/rpg-godot/scripts/frm/frm_opening_town_navigation.gd`: `C0983EF564965D3F63A23B4052318B31AF978BAA0AB2A88EC9213E73D785FB94`
- `apps/rpg-godot/scripts/frm/frm_opening_town_map_art.gd`: `3E04D81685A0915573B5606E47C293070E020442F3385A095D9DED7ECDA02783`
- `apps/rpg-godot/scripts/frm/frm_map_art.gd`: `84213A5E066DF8C7F41061DBF2634553A3004996FC1B7D15364FFA4546EE3B91`

These are provenance references to a dirty integration checkout, not a claim of source merge or runtime validation. Recheck the current tree before integration.

## Image generation

- Final output source: `C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-9acc0a07-07e8-449f-9573-91959f2560fc.png`.
- Repository image: [Candidate B full image](20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png), 1672×941 px, 3,782,579 bytes, SHA-256 `6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90`. The image is near 16:9 but is not a 1024×576 render or a claim of exact pixel mapping.
- Built-in Codex `image_gen` only; no paid CLI/API fallback. Tool model identifier and cost were not observed.
- The first text-only composition exploration (not selected for delivery) is preserved outside the repository at `C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-74193268-3eb7-4be7-99db-44a40da269b3.png`, SHA-256 `08A10F58E71C72D6ABDC68F7FC4FF2226FB4DFC4EA0303F2F477F22A2B3A4530`.
- Candidate B is a targeted edit of that exploration, focusing on moving the open rear yard down beside the inn, narrowing the street, and flattening the camera. The source candidate A is not a selected production deliverable.
- Prompt intent: a cohesive hand-painted small Chinese market town; one clear left-to-right street, central inn, compact courtyard at the supplied rear-yard anchor, open roadside pocket, rightward outskirts; no characters, animals, letters, signage, interface, icons, route overlays, or imported copyrighted art. The image's building shapes and environmental details are design inference only.
- Style was checked against the existing provisional B1 yard candidate (`GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png`, SHA-256 `A46811A057884C8B01035F9672A98E4D36537104DC9162506A1BE2E7C27E53FE`) for warm natural materials and textured roof/ground treatment. The imagegen edit used the generated town exploration as its edit target; no external artwork pixels were imported.

## Coordinate inspection

- [Coordinate overlay B](20261029-GCH-OPEN-01-town-street-coordinate-overlay-B-DIAGNOSTIC.png), SHA-256 `A4B4BF25D90D76EADD7EE973A1D11DA66D0C29419D2DC1E17CBC516C05B6DBEE`, projects the supplied road centerline and 66-unit translucent width band, inn rectangle and four interaction/entry/exit anchors onto the full image. It is a diagnostic only; never import it as game art.
- The broad street remains continuously visible from left to right and its width appears close to the requested corridor. The overlay shows that the open court and inn sit near the intended central area; the rear-yard anchor is close to the courtyard's street-side gate, so the integrator may slightly reposition the local interaction/collision point into the yard while keeping the route sequence. The roadside anchor falls in open ground just north of the street. Entry and exit anchors fall within the painted path corridor.
- The output is near top-down but still shows some wall/eave sides, so it does not fully satisfy the production brief's strict C1 vertical-orthographic camera. It includes a small stream/footbridge and surrounding stall details beyond the exact gameplay requirements; these are optional environmental inference, not source facts, and can be removed if they compete with the intended route.
- No collision or traversal was tested against this background. Painted path is not a collision truth; the overlay only checks rough visual correspondence. The complete screen should be inspected in the actual game before any normal-level consumption.

## Usage limits

No Godot scene or gameplay source was changed. No runtime image import, GUI review, WEB-COORD review, Owner visual approval, or distribution rights approval is claimed. Keep the candidate isolated until the complete visual layout and intended use have been reviewed.
