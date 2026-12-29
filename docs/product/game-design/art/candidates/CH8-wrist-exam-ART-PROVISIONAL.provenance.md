# CH8 Wrist Examination Illustration Candidate

**Status:** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_RELEASE_AUTHORIZED` · **source illustration, not a game screenshot**.

## Output

- Image: `ch8-wrist-exam-ART-PROVISIONAL-INTERNAL-DEBUG-TRIAL.png`
- Dimensions: 1672 × 941 px
- File size: 2,481,651 bytes
- SHA-256: `AAB87ACDE6FEB79F9C6B7309CBA98C8660AB86F761D809F12E07AB1520FDC5CF`
- Full local path: `D:\Dev\Repos\_verification\ch8-wrist-exam-candidate-20261029\ch8-wrist-exam-ART-PROVISIONAL-INTERNAL-DEBUG-TRIAL.png`
- Tool: built-in Codex `image_gen`; no CLI or paid external API. One generation and one targeted correction. The generated original remains under `C:\Users\LOCAL_USER\.codex\generated_images\...`; this verification copy is byte-identical to the final generated output.

## Source facts (paraphrase only; no novel prose copied)

- Source checked locally: `D:\Dev\Repos\book-dissect\books\BOOK-FRM\02_chapters\CH0008.txt`, lines 8–38.
- During the practice assessment, Doctor Mo examines Han Li's right wrist/pulse. Han notices the older hand feels cool and rough/calloused; he feels uneasy when Mo reacts with surprise and excitement to an involuntary movement of his inner energy.
- Mo puts his book on a table before the examination. The source does not specify the table's height/material or the room's stone construction in this passage.
- The consulted passage does not state an exact age. The image therefore avoids an age number, visible face, and a claim of adult identity.

## Design inferences

- The stone interior and low wooden table follow the requested art direction, not a precise room description from the cited passage.
- Robe fabric, cuff color, skin tone, hand placement beyond the stated wrist examination, composition, light, painterly texture and palette are visual choices. Existing family-room and early-youth turnaround candidates were used only for palette/painted-finish reference:
  - Family-room candidate SHA-256: `17A5EF99716957AECD6962D736427E06503485C30E0E7F1D154CA66576939974`.
  - Early-youth turnaround candidate SHA-256: `7E0D8B62B35AE2B4DF2F9F85FB9D83A476068BAD5DF8D8E53B12D27939E215C0`.
- The final image depicts one older-looking examiner hand touching the youth's right inner wrist pulse point. No face, torso, other person, eroticization, instrument, readable writing or supernatural glow is shown.
- The logical stage is 640×360; its caption panel is `Rect2(24, 218, 592, 142)`. The focal wrist is placed in the upper half and the lower area is kept low-detail/dark to support review against that caption-safe area. This is composition guidance only; the candidate has not been integrated or tested in Godot.

## Generation record

The first image was reviewed and not selected because it showed a second examiner hand pressing on the wrist. One edit was then requested to remove the extra hand, clarify a single-hand pulse check, and move the finish toward restrained ink-and-wash picturebook rendering while preserving the scene, framing and lower caption-safe region. The final candidate remains a static concept image; it does not establish approved character appearance, room canon, animation, runtime behavior, rights clearance or release approval.

## Bounded Godot consumption

GAME-I viewed the raw final image and selected it for a private CH8 insert-shot trial, under the current local all-roles instruction. Repository copy `CH8-wrist-exam-ART-PROVISIONAL.png` is byte-identical. The existing `frm_opening_ch6_9_event.gd` uses the existing SHA/dimension-checking private loader with Debug + `OPENING_ART_TRIAL=1` and `OPENING_ART_ROOT`. Only the two `han_exam` beats show it; other action beats retain their current placeholder staging rather than falsely depicting acceptance/shoulder-grabbing in this wrist image. A small camera push-in uses the existing paused stage clock; subtitle, Continue/Skip and Host settlement stay unchanged. Missing/off/mismatched bytes keep the existing vector fallback.

Actual native renderer captures are in `D:/Dev/Repos/_verification/opening-assessment-wrist-art-native-20261029`; initial run passed 98/0, exit 0. Root visually checked beat 3: wrist unobstructed and full caption legible. This is injected-runner rendering, not OS input, full-module acceptance, final art approval or an exported-package result. The earlier `NOT_GODOT_CONSUMED`/composition-only statement describes the generation handoff, before this dated consumption note. The geometric people in other shots remain unfinished.
