# GCH-OPEN-01 B1 yard and house environment candidate A

**Status:** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL_CANDIDATE` · `NOT_OWNER_APPROVED` · `NOT_GODOT_CONSUMED` · `NOT_RELEASE_AUTHORIZED` · `NOT_COLLISION_MAP`

## Intended use

A full-scene environment/paint-style candidate for the B1 opening-home courtyard. It explores continuity with the existing provisional hand-painted front-room plate. It contains no characters, UI, text, logos, or gameplay collision instructions. It is not a gameplay screenshot and does not establish source-story facts.

## Source and provenance

- Generated with the built-in Codex image generation tool on 2026-10-29; no external image-generation CLI/API was used.
- Raw generated source retained at `C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-bed1fcbc-eacd-4641-b4ef-8832e0f5fc95.png`.
- Style reference only: `GCH-OPEN-01-B1-01-front-room-ART-PROVISIONAL.png`, SHA-256 `48F3A38E15AA598E231A0BFC84FB9EEC40331467D1A81FE790A55E107A939ADA`.
- Generated source and copied candidate SHA-256: `A46811A057884C8B01035F9672A98E4D36537104DC9162506A1BE2E7C27E53FE`.
- Dimensions: 1672×941 px (3,683,391 bytes at generation). Ratio 1.777896, within 0.007% of 16:9. No resize, crop, or distortion was applied. Do not describe this as a 1280×720 or 2× export.
- Rights/use: local internal R&D candidate only; Owner's final visual and rights review remain pending. Do not redistribute or treat possession of the generated image as release permission.

## Scene contract used for the prompt

The target preview is `apps/rpg-godot/scenes/prototypes/opening_home_preview.gd`, source coordinates on a 640×360 logical canvas:

- House rectangle: x=300–496, y=62–192; roof visual envelope roughly x=283–520, y=27–98.
- Existing open front-wall passage: x=369–431, y=166–202; outside return/player point `(398,207)`; indoor floor patch x=319–477, y=84–169.
- Firewood interaction center `(244,70)`, area x=206–282, y=50–90.
- Existing dirt route polygon: `(205,243)`, `(377,185)`, `(424,185)`, `(304,288)`, `(235,321)`; player start `(196,270)`.
- Existing decorative anchors: trees near `(76,65)`, `(554,83)`, `(566,284)`; rocks near `(166,151)`, `(529,228)`.

## Visual fit inspection and limits

The generated composition retains a readable open yard, a house entrance, a left-rear wood stack and a clear earth trail. It follows the reference plate's warm earth, dark weathered timber and textured painterly treatment. However, visual landmark inspection found a meaningful placement mismatch: the house/wood stack and apparent doorway center sit roughly 30 logical pixels left of their target x anchors; the house's front edge/threshold appears roughly 35–45 logical pixels above its target y band. A single translation cannot align both the roof and threshold. The image therefore remains a style/layout candidate, not a coordinate-aligned full-map background and not a collision/path map.

Before any integration, the consuming scene must register the image without distortion, compare a landmark overlay against the source polygons and current GUI frame, and keep all existing collision/interactions authoritative. Prefer re-composition or separate house/ground layers over silently moving gameplay hitboxes or stretching the image. No integration was performed by this art task.

## Exact generation prompt

> Create one complete, purely environmental 2D game background plate for an internal art candidate. Use the attached front-room image strictly as a visual-style reference: cohesive hand-painted game environment, textured weathered timber and packed earth, warm muted ochre/clay browns, subdued olive greens, restrained soft daylight, high visual craft, readable shapes. Do not reproduce the interior layout. Camera is a clear orthographic top-down / slight 2D RPG map view (not isometric, no perspective horizon). Canvas composition must be 16:9 and map directly to a 640x360 logical game scene; if output is larger, maintain exact 16:9 ratio and proportional landmarks. Scene is a small poor rural Chinese household courtyard, plausible and restrained, no fantasy embellishment, no people or animals, no text, no UI, no labels, no logos, no baked collision lines.
>
> Map coordinates below refer to a 640x360 logical canvas with origin top-left. Compose exactly around these anchored landmarks and preserve open walkability: the compact single-storey earthen-wall and weathered timber house body occupies x=300..496, y=62..192; its modest sloped tile/straw-darkened roof/eaves may visually extend to x=283..520, y=27..98. Keep a clearly visible open front doorway in the front/south wall at x=369..431, y=166..202; show a continuous threshold/indoor-to-outdoor dirt path at world point (400,185) down to the yard point (398,207), and do not place a door leaf, pot, step, wall, bush, or prop in this passage. The indoor room footprint x=319..477, y=84..169 is not to be painted as opaque roof; show the doorway threshold and a modest visible dim floor patch through the entrance if compatible, while the rest of the house remains roofed.
>
> Place a small tied firewood stack behind-left of the house centered at (244,70), within x=206..282 and y=50..90; leave it visually distinct and accessible. A worn packed-earth footpath should visibly occupy the existing route zone bounded by (205,243),(377,185),(424,185),(304,288),(235,321), connecting the starting yard around (196,270) to the open front door. The broad main yard floor spans the lower half and remains mostly open for a small player sprite. Keep a clear left-side walking route from the yard to the rear-left firewood stack. Restrained shrubs/trees and a few stones may frame the outer edge near (76,65), (554,83), (566,284), (166,151), and (529,228), but keep those regions sparse enough not to obstruct the walk path or firewood interaction. No new gates, fences, walls, paths, buildings, or props that imply blocked movement. The composition should be grounded, quiet and intimate, with hierarchy: house and doorway, firewood task, readable dirt route, open playable yard.
>
> This is a static environment plate only, not final approved production art. Keep clean composition and natural painterly detail, no characters at any scale, no shadow/silhouette resembling a person. Full-screen 16:9 art, scene alone, no frame, no presentation mockup.

## 2026-10-29 downstream consumption receipt

Earlier NOT_GODOT_CONSUMED wording records delivery-time state. The GAME-I first-module private prototype now consumes this exact candidate in `opening_home_preview.gd` at `b1fe8ba680db2b87b51c13d11c114ad147aac31c`, through the existing SHA-checking loader and shared OPENING_ART_ROOT. Actual local collision/interaction anchors were adapted to the yard image; the image itself is not collision data. Native-renderer captures and limits are recorded in `docs/product/game-design/prototypes/opening-native-evidence/20261029/README.md`. This is internal consumption, not final visual approval, animation acceptance, normal New Game integration or public rights.
