# Han Li early-youth town / travel turnaround candidate A — provenance

**Status:** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `NOT_RELEASE_AUTHORIZED`

**Original art-design scope:** CH0002–CH0004 travel / Qingniu-town / entry-test appearance. This is a three-view, one-pose candidate for isolated AnimatedSprite2D inspection. It is not a walk cycle, complete gameplay character, Canon record, final art approval, or public adaptation/distribution permission. Its use at CH0005 or CH0006–CH0009 is not established by the original art design; later clothing and physical appearance are not described by that mapping and must not be assumed identical.

## Source-grounded design

- BOOK-FRM `02_chapters/CH0002.txt`, L6: Han is described as a dark-complexioned child in the “ten-something” range; this does not establish a precise age. The candidate carries no age label.
- `02_chapters/CH0003.txt`, L3–8: the source describes a slight build and identifies Han with children from poor rural backgrounds; the contrasting brocade clothing belongs to Wu Yan, not Han.
- `02_chapters/CH0004.txt`, L8, L15, L19: Han is not yet a sect disciple and only imagines wearing disciples' clothes; his existing clothes withstand crawling/climbing and are damaged in the ascent. This candidate therefore has no sect robe or insignia.
- Design constraints checked against `GCH-OPEN-01-BEAT-CARDS.md` B2/B3 (design tree HEAD `b4e70cdd2881e71345c22873be4cf6bcdf699507`; SHA-256 `30444E9EC915DA0598767D0211C02593B15A494D8E8E07D3D99B99C4F9DF5EC6`) and `SOURCE-ARC-SELECTION.md` (SHA-256 `2E8FB446EA599D5F1C240EEF4E272200F8E535D474B7F395D420BC0AE0B85C6F`). The documents keep later birthdays unspecified and prohibit transferring CH0001's exact age to later timepoints.
- Source file SHA-256: CH0002 `3CC18B72B26143B32FF082A529D62C8C73875CEDCD01461019C84E627807268F`; CH0003 `F0D19A212F76365368F3B4710FA98898676D7607DBEE8BE46AFEB6E638A7F999`; CH0004 `A41546459ABD60F3EF34DC60CEAD0A234423DE6C7679B561C23ED40AF565AC16`.

**Visual inference, not source fact:** plain muted-earth travel clothing, sturdy construction, worn knee patch, and tied-up hair are design inferences. The hair treatment is especially unverified. Face/hand complexion was darkened in the final image pass to better match the source description. The clothes are not established source canon. No weapon, sect badge, age number, or romantic/sexual styling is present.

## Output and Godot mapping

- PNG: `apps/rpg-godot/local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png`
- SHA-256: `7E0D8B62B35AE2B4DF2F9F85FB9D83A476068BAD5DF8D8E53B12D27939E215C0`
- Dimensions / format: 1536×1024, RGBA (`Format32bppArgb`), 1,940,989 bytes.
- Transparency spot checks: canvas corner `(0,0)` alpha 0; inter-view gap `(500,500)` alpha 0; body `(256,500)` alpha 253. This confirms alpha at these samples only; not a comprehensive edge-halo certification.
- `SpriteFrames`: `apps/rpg-godot/resources/art_trials/hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.tres`, using Godot-native `AtlasTexture` regions from the PNG. Regions are all 320×960 and share a bottom-foot baseline at local y=945:
  - front / `idle-down`: `Rect2(151, 22, 320, 960)`; alpha≥128 visible bounds `(157,31)–(466,967)`.
  - profile facing left / `idle-left` and `idle-right`: `Rect2(608, 22, 320, 960)`; visible bounds `(669,35)–(867,967)`.
  - back / `idle-up`: `Rect2(1067, 12, 320, 960)`; visible bounds `(1075,29)–(1379,957)`.
- Recommended preview: common source canvas 320×960, `scale = 54.0 / 960.0 = 0.05625`, `AnimatedSprite2D.offset = Vector2(0, -465)` with centered rendering so the visible foot baseline meets the actor root. At this scale, visible figure height is about 52.7 world px; visible width is approximately 17.4 front, 11.2 profile, and 17.1 back.
- `idle-right` reuses the left-facing profile texture; set `AnimatedSprite2D.flip_h = true` for right-facing presentation and false for left. Mirroring also mirrors the asymmetrical clothing patch.
- The resource intentionally contains only one-frame idle directions. It does not contain walk/run/attack/hurt clips and is not a drop-in replacement for the entire current player state machine. At original candidate creation, no normal level was changed or tested. Later, isolated CH0002–CH0004 town and climb debug consumers were added; they do not turn this candidate into approved final runtime art. Small-scale readability and movement animation remain `NOT_VERIFIED`.

## Additional CH0006–CH0009 internal debug consumer (2026-10-29)

This dated note records one bounded use of the existing candidate; it does not revise the original source mapping above or assert that the visual design is unchanged in canon.

- BOOK-FRM CH0005 has Mo tell the newly admitted children to rest and come see him in the evening. CH0006 then has Zhang wake Han, give him food, and take him to Mo after dinner; about a month later, Mo separates the pair from the other lessons and begins teaching the unnamed formula. CH0007 opens more than half a year after admission and says the formal test was already over two months earlier. Source inputs: `02_chapters/CH0005.txt` (SHA-256 `76CE2E21838083E0DAA543577E3D2B9C286F512A5129C93596328AB957867B15`), `02_chapters/CH0006.txt` (SHA-256 `F57F8E45FE54A6D43D769059B4C51266494374DC0FA2D1A32D076113B38470B7`) and `02_chapters/CH0007.txt` (SHA-256 `D064201EA4F0EFA8D015BC562D39D512F5B38886B1D01398709AD57E913B27D3`). These anchors establish sequence and elapsed time, not a precise later age, height, clothing continuity, or a canonical redesign.
- **Local design inference only, outside the original art's approved scope:** for a private CH0006–CH0009 gameplay trial, retain one provisional early-youth visual language so the avatar does not revert to the unrelated yellow/red geometric placeholder between scenes. This is an authoring choice, not source fact or approved art direction; the chapters do not establish that Han keeps the same clothes, hairstyle, or body proportions through the elapsed months. No CH0001 age-ten specification is carried forward, and no adult character art is used. Final Owner art approval remains separate.
- Local consumer: `apps/rpg-godot/scenes/levels/frm_opening_training_level.tscn` plus `apps/rpg-godot/scripts/frm/frm_opening_training_hanli_art_trial.gd`. It loads the existing four one-frame `idle-*` views only when debug flag `OPENING_ART_TRIAL=1` and the PNG matches the SHA above. At `scale=33.75/960` and foot baseline 945, it overlays the candidate on the current Level-owned Player and restores the Player's original sprite visibility when the consumer exits. It does not create movement frames, alter shared Player resources, Host outcomes, Canon state, or Save data. The original shared Player remains the fallback if the flag, bytes, resource, or setup validation fails.
- Use status remains `ART_PROVISIONAL` / `INTERNAL_DEBUG_TRIAL` / `NOT_OWNER_APPROVED` / `NOT_RELEASE_AUTHORIZED`. The new consumer's isolated native screenshot and visual fit are still `NOT_VERIFIED` until a separate root-owned render is reviewed; its headless checks are technical evidence only.

### Related private Mo actor consumer

- The existing WEB01 Mo atlas was recovered byte-for-byte at `D:\Dev\Repos\_verification\web01-recovered-20261024\g08_gp_web01_mo_dafu_npc_80x200.png`, SHA-256 `47F164FA2D5F7B4477CCA1B7D0E6A330301DCB28B1B1C5C8AE10166C82F4F687`, 80×200 RGBA, 1,857 bytes. It is a four-direction gameplay atlas (two frames per facing), not a portrait or a complete motion set. The same bytes were copied to the worktree-ignored private sidecar `apps/rpg-godot/internal_art/web01/g08_gp_web01_mo_dafu_npc_80x200.png`; the recovered source and destination hashes and dimensions matched.
- The prior source integration is commit `ab296b2d1fe47e3f916386bf4b05bb61c1517649`, which used this atlas through the existing `FRMNPCPresenceActor` private loader; its dated reuse and Windows trial evidence is in `docs/execution/r2r-campaign-conversations/evidence/20261024-shenshou-runtime-art-pass/README.md`. This is implementation and byte-source provenance only, not an art approval, rights grant, or proof that a later package contains the file.
- The training Level reuses `FRMNPCPresenceActor` and the existing `FRMWorldLevel` interaction path. `FRM_EU01_ART_TRIAL=1` activates the existing SHA/size/decode-checked sheet loader; without the flag the actor keeps its existing generated fallback. The local CH5 `mo_intro` presence is retired when its existing medicine-instruction campaign flag is set; the existing CH6 `formula_instruction` actor route is current until its existing completion flag. E remains the single world-target action and Q remains the actor dialogue input; no new Host, Save, Canon, or input action was added.
- This sidecar is private to the local worktree and is ignored by Git. It is not in a portable candidate package. A package that needs this trial must separately place the same verified bytes at `<package>/internal_art/web01/g08_gp_web01_mo_dafu_npc_80x200.png` and explicitly enable `FRM_EU01_ART_TRIAL=1`. No public use or release rights are implied.

## Generation / edit provenance

Created on 2026-10-29 with the built-in Codex `image_gen.imagegen` tool. No paid CLI/API or external reference art was used. The existing provisional Qingniu town map candidate B (SHA-256 `6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90`) was viewed to guide the descriptive painterly style brief, but it was not sent as an image reference or copied into the character image.

1. Initial prompt requested a transparent three-view sheet: one slim, dark-complexioned early-youth rural boy for CH2–5; sturdy neutral earth-tone travel clothing; no sect uniform/weapon/age text; consistent foot baseline; clean separation; no background. The returned 1536×1024 file SHA-256 was `8E57DAA9EA0351C7ACB1A108F178B4D14BF52695CBBF43DF4A1E8D64999DD104`; it was rejected because it was RGB with an opaque checkerboard.
2. A built-in imagegen edit used that file as its reference and requested only checkerboard removal with real alpha, preserving figures. Result SHA-256 `52176A38671A88D62C686C05C0F96F602A9930150D1F14F276DE0E6A51A85A40`; alpha was present.
3. A second built-in imagegen edit requested only consistent darker sun-browned visible skin while retaining the transparent background and preserving the figures/clothes. Final result SHA-256 is the PNG SHA above. Alpha spot checks passed; per-view crop bounds were measured from the final result, not the first render.

## Decision still required

This candidate is supplied to the product owner / GAME-I for visual review and optional isolated debug consumption. It does not claim that the portrait camera and painterly finish match the town map in-game. Review it at the actual 48–60 WU scale against the town scene before use. Keep it isolated until the root explicitly elects to consume it. No final art direction, authorship/right transfer, adaptation license, or release permission is implied.
