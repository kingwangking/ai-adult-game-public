# U1-B NPS event contract

Status: lane-owned presentation proposal for integration on top of source `720e254a202c06cde0361e6c4ac39137b85005e6`.

| Stable event ID | Source mapping | Stage scene | Suggested Host action ID |
| --- | --- | --- | --- |
| `frm_event_departure_from_home` | `BOOK-FRM/02_chapters/CH0001.txt`–`CH0002.txt`: Han Li's village life, recommendation, departure at age ten, and first stop at Qingniu Town. | `res://scenes/nps/frm_departure_from_home.tscn` | `frm.story.departure.completed` |
| `frm_event_qixuan_admission_trial` | `BOOK-FRM/02_chapters/CH0003.txt`–`CH0005.txt`: arrival at Cai Xia Mountain, supervised admission route, missed noon summit cutoff, named-disciple placement, and transfer to Shenshou Valley. | `res://scenes/nps/frm_qixuan_admission_trial.tscn` | `frm.story.qixuan_named_disciple.placed` |

The action IDs are recommendations for the Integrator's Host/catalog mapping. The stages emit presentation cues only; they do not call `interaction_requested`, write Canon, award items/experience, or change a quest/map. The Host must decide and persist any approved story transition using its normal activation/receipt path. Replaying either fresh Stage instance resets all local illustration, audio, inspection and storyboard state.

## Media and lifecycle

- `frm_departure_from_home` is an original procedural vector scene with authored paraphrase text, local inspection, and a quiet tonal loop generated from code at runtime. It does not load the W1 WAV or request network/paid generation. A rejected sample-rate configuration leaves the scene operable in a visible silent fallback.
- `frm_qixuan_admission_trial` is an original vector storyboard. Three player inputs animate Han Li partway up the rope; they do not change the fixed missed-cutoff/record-pupil outcome. The player may inspect source-grounded detail, advance through arrival → supervised trial → placement, or use the existing Stage pause/skip/abort lifecycle.
- No romance or sexual content is present. The CH0001 material identifies Han Li as ten; all scenes are nonsexual.
- All visual and sound work here is original code-generated internal placeholder media. It is not approved final art/music and has not received an aesthetic/rights release review. The underlying novel adaptation is authorized for internal R&D only by project policy; public distribution/commercial adaptation rights are not asserted.

## Source interpretation limits

The departure text uses only the locally verified chapter facts: Han Li is ten and fourth in a household of seven, gathers firewood and berries for his younger sister, leaves a little over a month after the recommendation, and reaches Qingniu Town after three days of travel. The second Stage stops at the CH0005 named-disciple placement to avoid compressing later training/test chronology into this admission event. It preserves that Han Li misses the summit cutoff and remains as a named disciple based on his performance. Full source prose remains in `BOOK-FRM`, not this repository.

## Verification

With Godot `4.7.2.stable.mono.official.ed1daf0bf`, import the project and run the focused suite:

```powershell
& $godot --headless --editor --path apps/rpg-godot --import --quit
& $godot --headless --path apps/rpg-godot --scene res://tests/nps/frm_performance_runner.tscn
```

The isolated lane run completed import with exit 0 and the focused runner with **44 PASS / 0 FAIL**, exit 0. The captured runner log had no `SCRIPT ERROR`, `Parse Error`, or `ERROR:` entries. It exercises direct Stage load/play/inspect/advance/pause/resume/mute/complete, invalid audio configuration fallback, mismatched EventId rejection, partial-climb animation freeze/resume, fresh-instance replay, and the existing Conductor start/abort/skip restoration path. This is headless functional verification: it does not establish audible playback on a user's device, Windows GUI legibility, final illustration/music quality, or release rights.
