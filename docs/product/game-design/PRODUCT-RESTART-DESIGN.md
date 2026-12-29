# Product Restart Design — Chapter-led Narrative Action RPG

> **当前路由说明（2026-11-04）**：本篇是 2026-10-29 的历史产品重启提案，**不是**最新 GDD 或获批的 CH01–99 正式制作范围。当前产品与已认可的 CH01–10 以 [SRS](REQUIREMENTS.md) / [GDD v1.6](GDD.md) 为准；本篇只作需求演变/方法来源。下文原始 Status 保留写作时点事实。

> **Status: DESIGN PROPOSAL / NOT OWNER-APPROVED.** Written 2026-10-29 for a fresh product-design → prototype → art → program cycle. This document is actionable enough to build a greybox prototype; it does not approve a final art style, release, commercial use, paid services, or any unverified novel adaptation. Source workspace: `main` at `ec9278e9ec36dbd52f7a52e851f7afb9b55790dc`. Product-reference comparison: `research/20261029-product-references.md` (official store descriptions; descriptive claims, not hands-on evaluations).

## 1. Product proposal

**Player promise.** Play as Han Li through a chapter-led cultivation journey adapted from the first 99 chapters of *A Record of a Mortal’s Journey to Immortality*. Between authored story turns, the player controls his routine and risk: explore a place, inspect clues, talk to people, practice, prepare, and choose when to face a challenge. Actions produce visible consequences in capability, resources, relationships, and available routes. Carefully authored audiovisual story performances give those consequences emotional weight. The game remains playable offline; optional character AI can enrich bounded conversations but never supplies required progression or authoritative world facts.

**Product shape.** A single-player, protagonist-controlled, chapter narrative action RPG. Its primary unit is a complete chapter loop: an authored setup, a space for player-directed action, a consequential challenge, a clear resolution, and a next hook. The design is neither a visual novel with occasional clicks nor an unbounded cultivation sandbox. Exploration, combat, cultivation, characters, items, and AI exist to make the player’s choices between story turns legible and satisfying.

**Experience pillars and tests.**

| Pillar | Player-visible promise | Design test |
|---|---|---|
| Story with agency | The player understands the current story pressure and chooses how to approach it | Before advancing a beat, the player can state the goal and at least one preparation/action choice |
| Consequential routine | Everyday exploration, training, investigation, and conversation matter to the next authored event | At least one optional action changes a displayed capability, resource, relationship, clue, or route |
| Fair risk and recovery | Challenges communicate danger and let a player recover from a bad outcome | Failure explains what happened and offers a costed retreat/retry path without silently losing Canon progress |
| Character-grounded world | Characters react to their identity, situation, and plausible knowledge | The same prompt or event can produce different authored or bounded AI responses while Host facts stay fixed |
| Performed story | Important turns use image, motion, sound, dialogue, and readable captions as one composed event | Story can be paused/skipped, understood without audio, and reviewed without replaying rewards |

## 2. Durable direction, historical assumptions, and reuse

### Durable direction carried into this proposal

- The game is based on Han Li and *A Record of a Mortal’s Journey to Immortality* for private development, with the playable story boundary at CH0001–CH0099. Do not invent later Canon or presume commercial adaptation rights.
- The product is an actual playable RPG; authored story and multimodal performance lead, with a lightweight action/RPG layer supporting player routine and agency.
- Optional in-game character AI may improve bounded character interaction. Offline authored play remains complete. Host owns facts, permission checks, progression and outcomes.
- Preserve age, consent, source, privacy and release constraints. Use age-/timepoint-correct character data; do not sexualize underage timepoints. Internal possession or generated origin is not a release license.

### Historical solution assumptions not adopted as product requirements

Specific old routes (including Shenshou Valley), mission chains, combat skills, cultivation exercises, HUD layouts, art boards, scene cues, EU/W/EU slice schedules, previous 120/60-slice plans, and particular PR/worktree branches are legacy inputs. They are not mandatory content, quality targets, approved design, or evidence of a finished product. Do not continue a legacy route merely because code or a screenshot exists.

### Reuse candidates, subject to fit and rights checks

The current source review identifies a Godot 4.7.2 top-down foundation, Host/Canon and Save ownership, a DataManager/SaveFileManager path, NPS Stage/Conductor, import/build recipes, and tested Windows packaging as candidates. Previous exploration, combat, UI, dialogue, and story scenes may be inspected individually. Retain only components that satisfy this design and pass a source/behavior check; adapt or discard the rest. Existing art is internal/candidate unless provenance, intended use and approval say otherwise. Reference research is recorded separately; it does not select a visual style.

## 3. Macro narrative structure within CH0001–CH0099

The game uses **functional dramatic arcs**, not an assumed one-game-chapter-per-novel-chapter mapping. Actual chapter IDs, events, ages, knowledge, faction state, and ordering must come from a later source audit against the authorized book-dissection material before a Canon arc is authored. The following five-part envelope is a planning hypothesis, not a claim about exact novel events:

1. **Entry and constraint:** establish the protagonist’s immediate situation, a concrete need, and what the player can safely do.
2. **Learning and leverage:** expose a repeatable routine (learn, gather information/resources, prepare) and let the player see how knowledge changes options.
3. **Widening pressure:** introduce a new place or faction/person whose goals differ; connect optional action to a later authored consequence.
4. **Crisis and payoff:** resolve a prepared challenge with a legible authored turning point; permit retreat or recovery when the player is not ready.
5. **Transition and next horizon:** close the current arc’s promised question, persist the result, and present a grounded next objective without crossing CH0099.

An arc may span multiple source chapters or a chapter may contain multiple playable beats. No new Canon fact is inferred from this envelope. If the source audit cannot establish a beat, leave it as an explicitly non-canonical prototype fixture or omit it from the adapted game.

## 4. Core loop and player-facing information architecture

```text
Authored story performance: pressure + immediate goal
                         ↓
Player receives a controllable place and a readable objective
                         ↓
Explore / inspect / talk / practice / prepare / challenge
                         ↓
Host checks legal action and commits consequence once
                         ↓
Visible feedback: capability, item, clue, relationship, route or setback
                         ↓
Player chooses when to resolve/advance the authored beat
                         ↓
Authored resolution performance + next hook → next controllable place
```

Routine actions should usually take seconds to a few minutes, produce useful feedback, and not require a calendar simulator. A major beat should interrupt the routine clearly, offer pause/skip, then return to play or close the arc. Not every conversation needs AI; a fixed authored line is preferable when it is clearer, cheaper, safer, or canon-sensitive.

**Information architecture:**

- **Title:** Continue (only when a valid save exists), New Journey, Settings, Credits/Legal.
- **Field HUD:** one primary objective, compact health/action resources, contextual interaction, and a small map/compass only when navigation needs it. Keep quest prose, logs, and full inventory off the playfield by default.
- **Journal:** Story (current beat and completed recap), Activities (optional tasks/clues), People (known facts and relationship state), Cultivation (known techniques/practice and capability changes), Inventory, Map, and Story Archive.
- **Pause:** Resume, safe Save, Settings, Return to Title. Unsaved/unsafe state is communicated before leaving.
- **Story performance:** composed frame/scene, character reaction, motion/audio, synchronized readable captions, Pause/Skip/Continue, and a clear return-to-play transition. Accessibility settings include caption size/contrast, text speed, audio levels and reduced motion.

## 5. System contracts and authority

```mermaid
flowchart LR
  UI[HUD / Journal / Performance] -->|read projection| HOST[Game Host: canonical state + permissions]
  INPUT[Player actions] -->|validated requests| HOST
  WORLD[Explore / Combat / Practice / Dialogue] -->|observations + action results| HOST
  HOST -->|committed state| SAVE[Versioned Save snapshot]
  HOST -->|authored beat cues| NPS[NPS Stage / Conductor]
  NPS -->|performed story, no authority| UI
  AI[Optional Character AI] -->|bounded proposal / in-character dialogue| HOST
  HOST -->|validated outcome or refusal| AI
```

- **Host is the only writer of canonical facts.** A scene, animation, UI widget, save adapter, model, or replay cannot independently grant items, complete a quest, alter age/timepoint, or move the story phase.
- **Canon** is the authored source-verified sequence and its allowed outcomes. **Explore** is the player’s local action space within current permissions. Explore can produce Host-validated state changes, but cannot rewrite authored history.
- **Challenge/Practice** report attempts and observations to Host. Host validates costs, capability gates, results and unique reward receipts. Retries cannot mint duplicate rewards.
- **Dialogue/AI** uses a per-character identity, knowledge and current-state view. AI output can be displayed as dialogue or a proposed legal action; it cannot mutate Canon or hidden world truth directly. If unavailable or declined, authored alternatives preserve the loop.
- **NPS** stages presentation from Host-issued beat cues. Pause, skip, replay and animation completion change presentation state only unless Host separately commits an authored transition.
- **Save** serializes one coherent Host snapshot with version/migration rules. UI reads a projection; it does not carry a second quest/inventory authority.

These are behavioral contracts, not a request to rebuild architecture. First compare existing implementations and only adapt the smallest proven path.

## 6. Failure, interruption, persistence, and replay

- **Combat/challenge failure:** explain the immediate cause and cost (for example, lost time or a consumable only if the design explicitly specifies it). Offer retreat, inspect/prep/practice, or retry from a safe boundary. Do not silently lock the chapter or roll back unrelated earned progress.
- **Practice failure:** communicate the failed condition and next useful attempt. No concealed permanent stat loss in the first prototype.
- **Story refusal/timeout/model failure:** fall back to authored dialogue or a clear unavailable response; required progression remains possible offline.
- **Save/exit:** save only at defined safe boundaries or through an explicit atomic checkpoint. Warn if an encounter/performance has unresolved transient input. A fresh process Continue restores map, objective, legal progression, resources, people state, and unique reward receipts consistently.
- **Corrupt/incompatible save:** retain the original file, report the issue, and offer a known-good backup or New Journey; never overwrite the only recoverable slot on failed migration.
- **Story replay:** completed performances can be replayed from the archive. Replay is read-only and cannot grant rewards, mutate people state, advance the chapter or open a one-time route. Return to the current live state, not the archived scene state.
- **Skip/pause:** skip fast-forwards presentation to its legal Host checkpoint; it does not skip unmet gameplay conditions or create a duplicate transition.

## 7. Content and production contract

Each playable chapter beat is authored as a small content card before scene work:

`Source span + source evidence | age/timepoint | Canon facts | player promise | starting state | controllable space | player verbs | success/failure/retreat | Host changes and unique receipts | character knowledge/reaction | performance beats | pause/skip/return | Save boundary | acceptance sequence | provenance/rights status`.

Rules:

1. Audit the source span and cross-check chronology, age, location, knowledge, relationships, abilities and cause/effect. Keep original text in the authorized source repository; the game repo stores only necessary evidence pointers and adapted authored content.
2. Every objective names a player action and observable feedback. Any optional action must either alter a visible state or be clearly framed as flavor; avoid filler interaction.
3. Each important story beat states why it is performed, what the player should understand/feel, and how image, character pose, camera, motion, sound and captions work together. Use a complete composed target image and a separated/cut asset plan when art production starts; record source, SHA, intended use, age/timepoint, crop/layer/animation needs, and rights status.
4. Prototype visuals and generated candidates are `INTERNAL_DEBUG_ONLY` until their source and permission are confirmed. Do not replace the live game with a candidate merely because it renders.
5. Prefer an existing scene, resource, animation track, dialogue, and NPS cue only after checking its actual behavior and fit. Build one reusable combination from successful work; do not pre-build a universal editor or framework.
6. Human-authored story and legal source review precede runtime adaptation. No chapter beyond CH0099 enters gameplay under this scope.

## 8. Staged production scope

| Stage | Deliverable | Gate to next stage |
|---|---|---|
| D0 — Product baseline | This proposal, first-loop contract below, system/production rules | Product target is explicit; Owner only resolves reserved major decisions, not routine interaction details |
| D1 — Abstract interaction prototype | One complete `PROTO_NON_CANON` chapter cycle; graybox screen and state model | Blind player can understand goal, act, recover, see consequence, close beat, Save/Continue and replay safely |
| D2 — Source-audited playable arc | One contiguous, source-verified arc no later than CH0099, including beat cards and timeline/age/knowledge review | Every Canon beat and allowed choice has evidence; no unsupported plot or character-state interpolation |
| D3 — Visual target and cut plan | Approved target composition for a scene, UI hierarchy, and technically consumable asset plan | Owner resolves final visual direction where required; provenance and internal/release use are explicit |
| D4 — Game implementation | Godot spaces, actions, Host state, Save boundaries, characters, and NPS performance wired to the approved beat cards | Focused source tests plus actual packaged-play evidence for changed paths; no duplicated state authority |
| D5 — Experience iteration | Windows play sessions, measured interruption/recovery, quality review, prioritized fixes, next arc reuse | Product value observed in player behavior; independent review and Owner gates remain distinct |

Implementation, focused verification, and independent review should roll forward in parallel where paths do not conflict. A Review does not freeze safe unrelated work. High-risk Host/Save/Canon/age/rights changes remain locally gated. Never describe headless or source checks as GUI/player acceptance.

## 9. First prototype: complete cycle, not a legacy location

Use a compact abstract map with generic labels and a made-up fixture explicitly marked `PROTO_NON_CANON`; do not use FRM plot, names, character ages, copyrighted text, or candidate final art. The prototype validates pacing, clarity and recovery, not canon or final combat balance.

**State flow:** `TITLE → OPENING_BEAT → FREE_PLAY → CHALLENGE → RESOLUTION → FREE_PLAY / CHAPTER_CLOSED → SAFE_SAVE → PROCESS_EXIT → CONTINUE → READ_ONLY_REPLAY → LIVE_FIELD`.

**Player verbs:** move, inspect, talk, practice, observe a challenge, prepare, take direct action, retreat, return to a progression point, confirm/cancel beat advance, safe-save, quit, continue, replay, leave replay.

**Fixture state owned by Host:** `chapter_phase` (author-locked), `goal_id`, `route_flag`, `practice_rank`, `encounter_result`, `npc_memory_delta`, `reward_receipt_id`, `save_revision`. Only the authored fixture may set `beat_due`/`beat_resolved`; all fixture records and UI must visibly identify `PROTO_NON_CANON` during development.

**Feedback and outcomes:** show one immediate objective and the conditions needed for the challenge. Inspection/dialogue reveals one actionable fact. Preparation/practice changes a visible readiness signal. Success produces one Host-committed result and unique reward receipt, changes a visible capability or route, and allows the player to decide when to continue. Failure states what happened, returns control, and leaves a costed retreat/practice/retry route. Reaching the progression point without requirements explains the unmet condition. No permanent lock from a first failure.

**Prototype acceptance sequence:** start a new fixture; understand the opening goal without documentation; take at least two different preparatory actions; attempt the challenge successfully or recover from failure; observe a changed capability/people response/route; close the authored fixture; safe-save; exit the process; continue and confirm the same state/receipt; replay the completed performance; return to the current live field; verify no second reward or state mutation. A new player can explain the immediate goal, one action consequence, and how to recover. Record GUI and automated status separately.

## 10. Comparison and reserved decisions

The proposal recommends the already-established chapter-led narrative action RPG (A). A relationship-first visual novel (B) is excluded as the main loop because it makes protagonist-controlled routine/action secondary. An open cultivation sandbox (C) is excluded as the first target because its systemic breadth and content cost dilute authored story/performance and source-verification. Elements of either may appear only when they support the selected loop; this is not an invitation to reopen genre selection.

Owner decisions are reserved for: final visual style and any material change to the established product promise; explicit release/commercial rights; new recurring spend or paid services; and any major content/age/scope change. Routine prototype details and low-risk implementation choices remain delegated to the team. This draft makes no such decision on the Owner’s behalf.
