# GCH-OPEN-01 — Opening Module Beat Cards

> **当前路由说明（2026-11-04）**：该来源有界早期 Beat Cards 的直接核查范围为 **CH0001–0009**；后续已认可 CH01–10 的玩家规则、CH10 拾瓶及 Host/Save 合同以 [SRS](REQUIREMENTS.md)、[GDD S18](GDD.md) 和 [PLAY-01](PLAY-01-PLAYER-EXPERIENCE-SPEC.md) 为准。早期 NOT OWNER-APPROVED 是当时脚本版本标记，不可据此否定后续 Owner 对模块的已认可 Scope，也不得以本旧稿直接制作新剧情。

> **Status: SOURCE-BOUNDED DESIGN PROPOSAL / NOT OWNER-APPROVED / NOT IMPLEMENTED.** Scope: the proposed first complete game module mapped to BOOK-FRM CH0001–CH0009. It is one opening module inside the broader CH0001–CH0099 product, not the whole game and not a commitment to reuse any old scene, art, combat system, HUD, or branch. No original novel prose is copied here. Internal R&D only; no adaptation or release rights are implied.

Related documents: [Product Restart Design](PRODUCT-RESTART-DESIGN.md), [Source Arc Selection](SOURCE-ARC-SELECTION.md). This document makes a source-bounded design usable for interaction prototyping and content production; it does not claim that the module is implemented or player-accepted.

## 1. Module promise and source boundary

**Player promise:** live through Han Li’s move from a poor village into the Seven Xuan Sect, personally control a demanding timed ascent, then experience a compressed but consequential period of practice whose evaluation differentiates Han Li and Zhang Tie. The player’s execution changes the route, physical cost, and moment-to-moment feedback. The source-fixed historical results remain fixed: Han does not reach the summit by the deadline, is retained for further training because his performance stands out and he appears able to endure martial training, later demonstrates a small result from the taught formula, and becomes Mo’s personal disciple; Zhang has no result from that formula and is offered another method suited to him.

| Source-verified locally | Design constraint |
|---|---|
| CH0001 identifies Han Li as ten and establishes the family situation and opportunity to leave (L16, L28–39). | No romantic or sexual content. Do not infer an exact age later in the module. Family dialogue choices cannot rewrite why he leaves. |
| CH0002–0003 cover the trip through Qingniu Town and arrival at Cai Xia Mountain (CH0002 L10, L23; CH0003 L5–9). | Show elapsed travel with a legible transition; do not invent extra stops, errands, or a free-roam quest chain. |
| CH0004 lays out the timed ascent and depicts exhaustion, a near-slip, a nearby senior ready to protect Han, and his continued climb toward the hanging ropes (L3, L22–36). | The climb is active player-controlled traversal. No “press E at checkpoint” substitute. Route quality must be observable and costed. |
| CH0005 says Han and Zhang miss the summit deadline but are kept because their performance stands out and they appear capable of enduring martial training; they are assigned a trial period before the later assessment (L5–10). | The retention rationale is source-grounded. Do not imply Han passed the summit test, won a hidden pass/fail roll, or was retained for an invented score. |
| CH0006 describes initial instruction and a later formula lesson (L18–27). CH0007–0008 describe extended practice and an assessment; Han and Zhang are assessed on the formula rather than the combat assessment given to other candidates (CH0007 L3, L6–17; CH0008 L2–15). | No mandatory combat encounter. Do not transfer other candidates’ combat test to Han or Zhang. Compress repetition, not the cause/effect. |
| CH0008 resolves the assessment: Han’s small result leads Mo to make him a personal disciple; Zhang’s result differs and Mo offers him another method (L21–39). CH0009 shows the next stage of practice, Han’s small first-layer result/injury and recovery, and Zhang’s different training (L8–17, L25–26). | The player can shape the process, preparation, and feedback, but cannot exchange the source-fixed outcomes between the two characters. |

**Time note:** the selected passages describe the later assessment with slightly different “near/over half-year” phrasings. Until a local source mapping reconciles exact day counts and sequence, the UI says **“数月后 / 约半年”** and uses a labeled montage; it does not show a precise date counter. That local uncertainty does not block the rest of the module design.

## 2. Local source-integrity receipt

Read-only check on 2026-10-29. BOOK-FRM was not modified.

| Check | Observed result |
|---|---|
| Manifest path | `manifest.json` points to `00_input/《凡人修仙传》（校对版全本+番外）作者：忘语.txt`. |
| Raw bytes | 15,224,764 bytes; no BOM; strict UTF-8 decoding fails; GB18030 round-trip reproduces the exact raw bytes. The text has 144,886 CRLF pairs and no lone LF/CR. |
| Declared vs raw SHA-256 | Manifest declares `2fc1698410418bf136448807335c6359bf515b75e6f9c1e1d1f443a1c928e6cc`; current raw bytes hash to `248fd9e25c08c97297841b9b6c04757e1f08dba7bb6c736f4a598d830c26327a`. The declaration is reproduced exactly by converting CRLF to LF while retaining GB18030. The observed discrepancy is line endings, not evidence of changed chapter content. |
| CH0001–CH0009 content | Each source chapter was located by its title through the next chapter title and compared with its `02_chapters/CHnnnn.txt` counterpart. After removing whitespace for comparison, all nine bodies match. Their file character counts match `manifest.chapters[].characters`; IDs, sequential numbers, titles, and paths agree with the first nine boundary records. |
| Offset caveat | Stored `chapter_boundaries.start` / `manifest.headingStart` offsets do not equal the matching title positions in the current `normalized.txt`; the drift grows from 13 characters at CH1 to 278 at CH9. Chapter text and title mapping still match, but these stored offsets are not reliable locators for this design. Use chapter file + line anchors and per-file hashes in `SOURCE-ARC-SELECTION.md`. |
| Coverage limit | `processing_state.json` still records draft chapter cards and no reviewed-through chapter. This is not a full-book or full-CH1–99 source audit. The local CH1–9 comparison is enough for this bounded beat proposal; unresolved details below remain frozen locally. |

The source code paths defining the diagnostic behavior are `book-dissect/scripts/normalize_text.py`, `detect_chapters.py`, and `split_book.py`; the normalizer explicitly converts CRLF to LF, which accounts for the declared hash. No game repository file contains source prose.

## 3. Shared interaction rules

- **Canon is authored; Explore is local.** Host commits age/timepoint, chapter phase, the ascent result, training evaluation, and character progression once. Stage, animation, dialogue, and replay present those facts but cannot change them.
- **Two action traces have real immediate use:** `ClimbTrace` changes the player’s next traversal segment, route position, elapsed challenge time, and temporary strain/recovery; `PracticeTrace` changes the next practice vignette’s starting posture, rest state, and the visible rhythm/effort of that session. Both are local process state, not permanent stats, XP, or hidden relationship scores. The final Canon outcomes do not read them as a pass/fail switch.
- Any route, strain, time, or recovery change must be visible when it occurs and consumed by the next step. If two distinct input traces converge to the same route/cost/feedback, the interaction is not ready to call playable.
- A story beat may contain **at most one optional local interaction**. Optional flavor is labeled as such and cannot create fake durable progression. No daily checklist, repeated sign-in, or long half-year calendar simulation.
- Autosave/manual safe-save only at the boundaries listed below. Host owns the coherent snapshot and unique transition receipts. Do not save a half-resolved climb or assessment; do not replay a performance to grant the outcome twice.
- All 10-year-old-timepoint content remains non-sexual. If a character’s exact age or knowledge at a later point is not supported by the source, omit the implication or mark that local detail `FROZEN_PENDING_SOURCE_CHECK`.

## 4. Beat cards

### B1 — A reason to leave

**Source:** CH0001 L16, L28–39; transition into CH0002.

**Script:** [O01 home/offer/departure presentation](GCH-OPEN-01-O01-DEPARTURE-SCRIPT.md).

**Player goal:** understand the family pressure and the opportunity to leave with the uncle; make the departure legible as Han’s next step.

**Playable space / verbs:** a short home approach and front room with move and the existing interact input. The player carries the wood/berries already present in the source scene, sets down the wood, greets the uncle, then listens to the conversation already underway. Do not add a new family interview, sibling visit, resource-collection chore, or dialogue choice.

**Immediate feedback:** arrival brings Han into the parents’ and uncle’s already-started conversation; the player understands only the source-supported opportunity to go to town and earn money. The player does not decide whether the father accepts or whether the uncle recommends Han.

**Resolution / recovery:** if the player leaves an interaction unfinished, the objective remains readable and the existing NPS Stage can be resumed or skipped. There is no fail state. Boarding is a presentation transition only; the existing Host resolves chapter progression later.

**Performance target:** quiet domestic framing; show the father, mother, and uncle in the first visit, and the parents at the later departure. Siblings are not placed in these shots without source support. Return movement control for the final step to the carriage. Captions carry all required information if audio is off. Final visual style is undecided; no existing art is automatically approved for reuse.

**Presentation boundary:** O01 presentation does not write formal Canon or Save state. The existing Host may confirm chapter progression later; no new state schema or receipt is part of this design.

**Observable acceptance:** without a guide, a new player can explain that the uncle offers a chance to take the test, not guaranteed admission, and can identify the next destination. The player can advance or skip the presentation without added chores; this presentation alone does not write Canon or Save state.

### B2 — Travel into an unfamiliar group

**Source:** CH0002 L10, L23; CH0003 L5–9.

**Player goal:** arrive with the group at the mountain and understand that the next action is an entry test.

**Playable space / verbs:** one short, controllable travel segment on the escorted route, followed by a clearly labeled travel montage for the source-described days. The player may move and observe the group; there is at most one optional talk/observation beat. This is not a new detour, gathering loop, or route-choice branch.

**Immediate feedback:** staying with the party keeps the route and arrival framing coherent; stopping to observe reveals only source-grounded visible group context. No unseen faction knowledge or persistent character affinity is awarded. The party’s progress is shown in the transition and carried into the next scene as current location/timepoint.

**Resolution / recovery:** if the player wanders to the edge of the escorted space, the playable path redirects to the party with a clear route cue; it does not create a fictional side quest or change arrival. Travel can be skipped after its recap is available.

**Performance target:** a short playable silhouette/landmark sequence hands off to a map-scale or layered travel composition, then returns to control at the mountain. Do not add named stops beyond CH2–3 evidence. If Wu Yan is shown at this point, retain the source’s CH3 age fact (13) and keep the interaction non-sexual.

**Save boundary:** safe save after the travel transition lands, before starting the test. No mid-montage save.

**Observable acceptance:** the player can state that the group has reached the entry test; the travel duration is communicated without turning into repetitive walking; leaving the test scene and continuing cannot reset arrival or duplicate the transition.

### B3 — The timed ascent

**Source:** CH0004 L3, L22–36; CH0005 L2–10.

**Player goal:** make controlled progress through the bamboo approach, rock face, and hanging-rope section before the noon cutoff. The source’s summit target and Han’s canonical shortfall are stated plainly; the game does **not** promise that player skill can rewrite that event.

**Playable space / verbs:** continuous movement and active climbing on the authored route. The player chooses pace and footholds, times grip/release actions, and may take one brief rest only at a safe rope/ledge. No interaction prompt substitutes for traversing a section. Keep the current segment, next secure hold, time to cutoff, and temporary physical strain legible without covering the climb.

**Immediate feedback and consequence:** successful inputs move Han to a real next foothold and advance route position; poor inputs lose time, return him to the last secure position, and increase temporary strain. The nearby senior’s protective position is visible as source-grounded context, not a magical rescue button. `ClimbTrace` is consumed by the next segment and the post-ascent recovery presentation. It is not a persistent “skill” stat. Make the difference concrete in the same graybox: a clean grip trace passes the upper holds and enters the rope section with lower strain; a missed grip returns to the prior hold, spends challenge time recovering, and must traverse the recovery line before entering the rope section. These are different traversed positions and costs on the same authored ascent, not a new Canon route or event.

**Canonical resolution / recovery:** at the source-locked deadline Han does not reach the summit. The Host resolves the same retention result because CH5 says the pair’s performance stands out and they appear able to endure training, then routes them into the trial training period. A bad input is recovered locally at a secure hold with an explicit time/strain cost; it does not kill Han, make a false summit pass, or silently teleport him through the route. The final assessment wording never claims the player earned a different Canon result.

**Anti-fake-challenge gate:** compare at least two deliberately different player traces during a real play session. The clean-grip and missed-grip examples above must produce visibly different foothold sequences, elapsed time, temporary strain and recovery feedback, while both resolve to the source-fixed deadline event. The player must understand that their actions changed the climb they experienced even though they did not alter the authored recruitment outcome. If the route, cost, and feedback remain effectively identical, do not label this a playable challenge; redesign the traversal or present it as authored performance until it has real interaction.

**Performance target:** maintain spatial orientation while the camera reveals the height and deadline; keep the safety hold and strain feedback readable; sound/motion communicate grip, breath, and time pressure without requiring audio. No combat or summit victory flourish.

**Save boundary:** save at the stable staging point before the attempt and again after the Host has resolved the outcome. No save/quit during an unresolved traversal. A retry restarts the current climb segment through Host-authorized local recovery and cannot duplicate chapter progression.

**Observable acceptance:** the player physically traverses every required section without a press-to-complete prompt; can identify why a missed grip cost time; can see the difference between a careful and poor trace; and can accurately recount the fixed non-summit/retention result and its source-grounded reason.

### B4 — Learn, practice, and recover over time

**Source:** CH0005 L9–10; CH0006 L18–27; CH0007 L3, L6–17; CH0008 L2–7.

**Player goal:** understand the new training assignment and see how repeated effort produces visible but limited feedback.

**Playable space / verbs:** no six-month sign-in loop. Use **two or three distinct representative playable practice moments**: (1) follow the initial basic instruction and adjust pace; (2) after the source-indicated transition, attempt the taught formula and choose whether to continue or rest; (3) optionally, make one focused attempt before assessment. A labeled montage connects the repeated days between these moments. Each representative beat has one central practice interaction; at most one optional local observation, such as watching Zhang attempt the same formula.

**Immediate feedback and consequence:** player input controls the current practice rhythm and whether Han pauses to recover; feedback is a clear breathing/pose/effort cue, not XP or a fabricated cultivation-level bar. If the player continues through strain, the next vignette begins with a visibly less-rested stance and a recovery cue; if the player pauses, it begins composed and the immediately preceding vignette shows the time spent resting. `PracticeTrace` is consumed this way, within the same authored span. The player’s practice action remains visible later without changing the Canon’s source-defined small result.

**Character contrast:** show Zhang’s no-effect result through the source-grounded action/observable response, not an arbitrary ability number or a player-selected personality branch. Han’s effort and Zhang’s diligent but different result should both be visible. Do not let a player “optimize” Zhang into Han’s result or use AI to make new Canon claims.

**Resolution / recovery:** practice can be paused and resumed within its representative scene; fatigue is temporary and rest visibly clears the immediate burden. A poor practice input does not permanently lower ability, skip time, or change who learns what. The half-year duration and later assessment remain source-led.

**Performance target:** use distinct camera/pose/sound/caption grammar for instruction, repeated effort, and time compression. The montage is a dramatic compression with a before/after state, not four identical check-ins. Any visible formula marks are authored design shorthand pending source-safe review, not copied novel wording.

**Save boundary:** safe saves between complete practice vignettes and after the montage transition. Save the Host’s chapter phase and any permitted current-scene state; discard unresolved input timing. Do not create one save receipt per training day.

**Observable acceptance:** in one uninterrupted module session, the player experiences no more than three repeated-practice play segments, can point to at least one feedback difference carried into a later segment, and never sees a persistent stat change that the source or design does not support.

### B5 — Assessment and two different next paths

**Source:** CH0008 L2–15, L21–39; CH0009 L8–17, L25–26.

**Player goal:** present the training result and understand why Han and Zhang leave the assessment with different next instructions.

**Playable space / verbs:** a short, actively controlled demonstration of the taught formula, followed by Mo’s examination. The assessment uses the source-specific formula/physical examination; it is not combat and has no hidden “pass the brawl” branch. The player controls whether to begin the demonstration and its pacing, not the final identities or Canon outcome.

**Immediate feedback and consequence:** during the demonstration, the player sees the result actually represented in Han’s current body/pose. `PracticeTrace` is consumed only as a recap of what was practiced and the immediate presentation; it cannot suppress or manufacture the source’s observed small energy result. Zhang’s result and Mo’s alternative instruction are separate Host-authored facts.

**Canonical resolution / recovery:** Host commits once: Mo makes Han a personal disciple; Zhang is offered the other method appropriate to him; both continue on their source-grounded paths. If the player interrupts, the scene resumes at the assessment staging point without rerolling or duplicating the decision. The chapter closes on the training-path distinction, with CH9’s first-layer/injury-and-recovery material used as the closing consequence, not a new combat encounter.

**Performance target:** build the turning point from readable body/hand observation, Mo’s reaction, and the two distinct responses. Keep captions synchronized and essential. End with a playable return to the practice space; do not leave the player behind a long unskippable scene.

**Save boundary:** Host save immediately before the assessment and atomically after the two character outcomes are committed. Story replay is read-only; it must return to the current live state and cannot reissue either outcome.

**Observable acceptance:** the player can explain the difference between Han’s and Zhang’s source-grounded outcomes; can demonstrate the action rather than press a one-button “pass” prompt; and sees the outcome persisted once across a fresh Continue without combat or a duplicate reward.

## 5. Frozen details and source handoff

The following details are **not** invented to fill a card. Omit them from Canon runtime until a more precise local source mapping establishes them. A `PROTO_NON_CANON` greybox may use placeholders only if it labels them clearly and does not serialize them as FRM facts.

| Detail | Local handling |
|---|---|
| Exact geometry, route branching, foothold names, and time spent in each climbing section | Freeze exact geography. Design only a readable climb surface from source-supported bamboo/rock/rope phases; any extra traversal affordance must be presented as production staging, not a novel fact. |
| Exact reason, scoring rubric, and named decision-maker for retaining Han/Zhang beyond the CH5 wording | CH5 L9 supports “performance stands out” and ability to endure training. Do not invent a numeric score, hidden pass threshold, or additional reason. |
| Exact calendar date, exact half-year duration, and birthday/age after CH1 | Use “数月后 / 约半年”; do not display an exact age/date without a source check. |
| Unnamed formula’s precise wording, symbols, and motion | Keep the formula unnamed and abstract; no copied text or invented canon technique description. |
| Any earlier child-group fight recalled later, who participated, and its playable timing | Exclude from this module until the original event is mapped to its actual timepoint and participants. CH0007’s combat test for other candidates is not a substitute. |
| Character knowledge or dialogue not shown in the cited span | Do not infer a conversation, AI belief, or new relationship delta. |

No subsequent chapter module is designed here. This module must reach mature player quality before the team asks the Owner for the concentrated module review described by the production process. A finished document, graybox, headless run, or source check alone is not that completion gate.

## 6. Module-level player-quality acceptance

Evaluate the actual module as a continuous player experience, not by test count:

1. A first-time player understands the home departure motive, the travel transition, the timed ascent objective, and the assessment result from the game itself.
2. The climb is genuinely controlled: player movement—not an interaction prompt—traverses the route. Good and poor play produce observably different route progress, time/strain cost, and recovery feedback before the same source-fixed Canon resolution.
3. The approximately half-year training passage is represented by two or three mechanically and visually distinct moments plus a readable montage; it never becomes repeated calendar check-ins.
4. At least two action categories (climbing and practice) give immediate feedback that changes a subsequent step or are clearly bounded to the current challenge process; there are no invented permanent stats.
5. Han and Zhang’s differing results are visible and comprehensible, and the other candidates’ combat test is not applied to them.
6. A safe save, real process exit, and fresh Continue restore the correct side of the beat boundary; resolving/replaying a performance cannot duplicate Canon outcomes.
7. Visual, animation, sound, and caption choices are composed for the scene and remain readable/accessibility-safe. No old candidate art enters runtime by default; provenance and intended-use checks remain separate from this design.
8. Actual player observation must confirm pacing, comprehension, and recovery quality. Until that happens, label the module `DESIGNED / NOT PLAYER-VERIFIED`.
