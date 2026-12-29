# BOOK-FRM → Game Chapter Mapping (opening / Seven Xuan Gate)

Status: **initial D-lane mapping for A/B/C/E/F handoff**. The playable beat map below covers directly checked `CH0001`–`CH0010`; a focused direct audit of `CH0011`–`CH0030` adds the combat boundary below, not a full later-chapter scene map. Suggested game IDs below are provisional production IDs, not novel chapter IDs; Integrator should reserve them before source-backed assets or runtime content depend on them.

## Proposed playable boundary

| Proposed game ID | Source range | Canonical timepoint / stage | Exit state |
| --- | --- | --- | --- |
| `frm_game_chapter_01_village_to_qixuan` | `CH0001`–`CH0005` | Han Li is ten at the opening, leaves his poor rural home after his family agrees, travels through Qingniu Town to Caixia Mountain, fails to reach the admission cliff top before noon, is retained with Zhang Tie as a record/probationary pupil, and enters Shen Shou Valley under Mo Dafu. | Han and Zhang live in Shen Shou Valley; Han has not yet practiced the unnamed formula or learned any confirmed cultivation system. |
| `frm_game_chapter_02_shenshou_first_year` | `CH0006`–`CH0010` | Early instructor-led basics, formula practice, the half-year probation test and its recap, distinct outcomes for Han and Zhang, then the autumn bottle discovery. CH0008 narrates an earlier exam after CH0007 has already mentioned its result. | Han is Mo’s formal disciple, has reached the first level of an unnamed formula, is barred from armed lessons, has occasionally swung borrowed weapons privately, and has found a sealed bottle whose function is unknown. |

The game grouping is not a one-to-one chapter conversion. Preserve the source’s time jumps with chapter cards or authored transitions; do not make months of training appear to be one literal uninterrupted day. The admissions event result is fixed: Han does **not** summit by the cutoff. Player performance may affect pacing, feedback or optional exploration, but cannot silently replace that result.

## Beat, location and transformation map

Location and content IDs use the `frm_` namespace as proposals. Each source path is relative to `D:\Dev\Repos\book-dissect\books\BOOK-FRM`.

| Proposed beat / source | Source-grounded places and facts | Player-facing transformation | Class / constraints |
| --- | --- | --- | --- |
| `frm_beat_home_and_departure` — `CH0001`; `02_chapters/CH0001.txt` | Unnamed mountain-side village; Han’s family home; Han’s uncle proposes the Seven Xuan Gate intake. Han is ten and wants to improve his family’s circumstances. | Walk a small village, interact with family, prepare for departure and leave after the authored agreement. Use household details as observation/interactables, not invented family branches. | `SOURCE_FAITHFUL` for departure and motive; `GAMEPLAY_ADAPTATION` for navigable chores/inspection. Nonsexual. |
| `frm_beat_qingniu_handoff` — `CH0002`; `02_chapters/CH0002.txt` | Qingniu Town, Spring Fragrance tavern, its courtyard/inn waiting space. Han waits while his uncle meets the escort. Seven Xuan Gate and Wild Wolf Gang are described as local powers. | A compact town route and recruitment handoff; let Han observe the escort and environment. Put faction exposition into Han’s knowledge only when a character tells him or he witnesses it. | `SOURCE_FAITHFUL` events; `GAMEPLAY_ADAPTATION` for walking/inspection. No invented faction combat. |
| `frm_beat_candidate_road` — `CH0003`; `02_chapters/CH0003.txt` | Qingniu Town departure, multi-stop road, Caixia Mountain at sunset; a mixed group of child candidates. Wuyan is thirteen and has an exception tied to a powerful relative. | A travel passage with a few authored observations/dialogue points. Candidate social differences can be shown without granting Han omniscient history. | `SOURCE_FAITHFUL` for travel/candidate facts; `GAMEPLAY_ADAPTATION` for compact transitions. Wuyan is a minor; nonsexual. |
| `frm_beat_admission_climb` — `CH0004`; `02_chapters/CH0004.txt` | Bamboo slope → layered rock face → cliff ropes; senior disciples supervise and protect candidates. Han becomes exhausted and injured and misses the cutoff. | A traversal challenge using movement, stamina, grip/route choice and a supervised recovery. End with the fixed source outcome even if a player reaches the last rope. | `SOURCE_FAITHFUL` test and outcome; `GAMEPLAY_ADAPTATION` to make traversal controllable. Not a battle or lethal fall. |
| `frm_beat_record_pupil_selection` — `CH0005`; `02_chapters/CH0005.txt` | Caixia Mountain summit and supervised path toward Shen Shou Valley. Seven formal qualifiers are reported; six enter Baiduan Hall, Wuyan receives the special Seven Jue Hall placement. Han and Zhang are separately retained as record pupils for effort. Mo selects them for herb/medicine work. | Present the separate formal qualifier and record-pupil outcomes; let the player see the gate’s placement decision, then travel with Mo to the secluded valley. | `SOURCE_FAITHFUL`. Do not collapse the placement categories or invent a pass result for Han. |
| `frm_beat_first_instructions` — `CH0006`; `02_chapters/CH0006.txt` | Shen Shou Valley, Mo’s residence and shared study space. Mo will not personally teach martial arts but permits study with other instructors. Early group lessons include basic martial knowledge, horse stance and straw-figure practice alongside literacy/meridian basics; formula study begins about a month later. | Let the player try stance/strike inputs on the straw figure. This interactive control lesson is a `GAMEPLAY_ADAPTATION` grounded in canon practice; it exposes basic controls without granting mastery, combat experience or later weapon entitlement. Keep the formula unnamed and its purpose unconfirmed. | `SOURCE_FAITHFUL` lesson facts; `GAMEPLAY_ADAPTATION` for the interactive control tutorial. |
| `frm_beat_probation_state` — `CH0007`; `02_chapters/CH0007.txt` | Shen Shou Valley; more than half a year after joining. Chapter opening is after the probation exam (which ended two months earlier). Han has a slight bodily sensation and interprets it as familiar internal energy. | Show a post-exam status beat, slow practice and uncertainty. Represent Han’s interpretation as subjective dialogue/thought, never as Host-confirmed system fact. | `SOURCE_FAITHFUL`; knowledge-layer distinction required. |
| `frm_beat_probation_exam_recap` — `CH0008`; `02_chapters/CH0008.txt` | Mo’s residence. Han demonstrates a small response and passes into formal discipleship; Zhang has no response to this formula and is offered another method. Mo’s hidden reason is not disclosed to Han. | Put the exam before the post-exam state in the playable chronology, or present CH0008 once as a clearly marked recollection. Do not show duplicate exams or disclose Mo’s reason. | `SOURCE_FAITHFUL` result. Avoid omniscient secret exposition in the player’s current chapter. |
| `frm_beat_distinct_training_paths` — `CH0009`; `02_chapters/CH0009.txt` | Shen Shou Valley; Han’s stone practice room; Zhang practices at Red Water Peak’s waterfall. Han has reached the first level with medical support. Mo directs Han to continue the formula rather than teaching him further techniques. | Give Han and Zhang visibly different training activities and grounded status updates. Their techniques/resources remain distinct. | `SOURCE_FAITHFUL` milestones; `GAMEPLAY_ADAPTATION` for repeatable practice. Do not grant Han Zhang’s technique. The explicit armed-lesson restriction is reported in `CH0010`. |
| `frm_beat_unknown_bottle_found` — `CH0010`; `02_chapters/CH0010.txt` | Autumn path from Shen Shou Valley toward Red Water Peak; leaf-covered trail. Han finds a sealed green metal bottle. Mo forbids armed lessons and other instructors, but Han sometimes privately borrows weapons from peers and swings them for the feel. | Preserve the prohibition and limited unsanctioned weapon handling as separate facts. A brief input interaction may use the source-grounded swinging without awarding proficiency or implying permission. Keep the bottle’s source, contents and function unresolved. | `SOURCE_FAITHFUL` discovery and reported handling; `GAMEPLAY_ADAPTATION` for inspection/control input. |

## Source-backed maps and content identifiers

| Proposed ID | Source anchor | Production note |
| --- | --- | --- |
| `frm_map_rural_village` | `CH0001` | Source gives a mountain-side village but no proper village name. Keep the map unnamed unless a source-backed name is found. |
| `frm_map_qingniu_town` | `CH0002` | Includes the tavern/courtyard arrival. Avoid fabricating town districts as source canon. |
| `frm_map_caixia_intake_route` | `CH0003`–`CH0005` | Caixia Mountain / Seven Xuan Gate admission route; bamboo, rock, cliff ropes and supervised approach. |
| `frm_map_shenshou_valley` | `CH0005`–`CH0010` | Mo’s secluded residence, herb garden and practice spaces. Do not infer unrestricted exits from this period. |
| `frm_map_red_water_peak` | `CH0009`–`CH0010` | Referenced as Zhang’s waterfall practice location and Han’s walk destination. The source does not establish every traversable connection. |
| `frm_char_han_li` | `CH0001`–`CH0010` | Protagonist; ten at opening, child throughout this packet. |
| `frm_char_zhang_tie` | `CH0005`–`CH0009` | Peer record pupil; exact numeric age is unstated. |
| `frm_char_han_third_uncle` | `CH0001`–`CH0002` | Han’s third uncle; townspeople use “韩胖子” as an appellation, not a confirmed personal name. |
| `frm_char_mo_dafu` | `CH0005`–`CH0010` | Physician/teacher at this timepoint; hidden motivation must remain hidden from Han. |
| `frm_char_wu_yan` | `CH0003`–`CH0005` | Thirteen-year-old candidate; minor, nonsexual content only. |
| `frm_char_wang_hufa` | `CH0002`–`CH0003` | Gate escort, described as in his forties. |
| `frm_char_yue_tangzhu` | `CH0003`–`CH0005` | Intake overseer; exact age unstated. |
| `frm_char_zhang_jun` / `frm_char_wu_mingrui` | `CH0005` | Named senior disciples; exact age unstated. Their statements remain attributed testimony. |

These IDs are candidates for lane coordination only. Character/location assets must include `book_id=BOOK-FRM`, source IDs/path, timepoint, age certainty, knowledge scope and `asset_rights=local_internal_unlicensed` (or the project’s equivalent rights state). They are not runtime IDs until Integrator reserves them.

## Character knowledge projection for C/E

Knowledge must be timepoint-scoped. The narrator’s account of gate history, faction rivalry or a character’s hidden motive is not automatically available to Han or another NPC. Keep **observed fact**, **someone’s testimony**, **Han’s inference**, and **unrevealed/unknown** separate.

| Projection timepoint | Character | May be projected from this source range | Must remain unknown/attributed |
| --- | --- | --- | --- |
| `frm_t0_village` | Han Li | His household circumstances, his own age/motive, his uncle’s offer and the family’s agreement. | Seven Xuan details beyond what his uncle tells him; future cultivation, item, character or plot facts. |
| `frm_t1_admission` | Han Li | His own journey, observed candidates, route and physical challenge, his result, selection and valley move. He learns Wuyan’s family connection only after hearing the seniors’ conversation. | Full gate history and faction politics unless spoken to him; the uncle’s private intent behind the payment; any ability he has not learned. |
| `frm_t1_admission` | Wuyan | Age thirteen, candidate status and own observed performance/placement. | Source does not establish that Han or other candidates know his private thoughts. Keep the stated family exception as hearsay unless the scene grounds it. |
| `frm_t1_admission` | Wang Hufa | Escort duties and his own actions. | Han’s knowledge of the concealed payment or its intent is not confirmed by the narrative; do not leak it into Han’s memory by default. |
| `frm_t1_admission` | Yue Tangzhu | The test and stated placements he administers. | Unstated private evaluation criteria beyond the words/actions shown. |
| `frm_t2_shenshou_training` | Han Li | The lessons Mo gives, his own slow progress, the exam result, Mo’s unusual visible reaction, and the bottle as he finds it. | The true meaning of the formula, Mo’s hidden purpose, or the bottle’s later function before disclosed in source. His “ordinary internal energy” reading is a hypothesis. |
| `frm_t2_shenshou_training` | Zhang Tie | His own study and practice, his own result, and the method Mo offers him. Han only knows what Zhang shows/tells him. | Exact age, an unstated reason for later events, or Mo’s undisclosed plans. |
| `frm_t2_shenshou_training` | Mo Dafu | Public role and curriculum shown in these chapters; his age is described as over sixty. | The packet does not authorize exposing his undisclosed motivation to Han. Do not add later revelations to this timepoint’s dialogue or memory. |
| `frm_t1_admission` | Zhang Jun / Wu Mingrui | Their visible escort roles, names spoken in scene and statements actually heard. | Their claim about Wuyan is a character statement, not automatically objective truth or a shared cast memory. Exact ages are unstated. |

## Focused training and combat evidence (`CH0006`–`CH0030`)

`CH0006` and `CH0010` are direct opening-chapter evidence; `CH0011`–`CH0030` were directly read for the focused combat audit. The chronology of the `CH0012` remembered brawl is not stated relative to the restriction in `CH0010`; source provenance limits remain as recorded in [Source-Packet.md](Source-Packet.md).

| Canon evidence (source ID / path) | Timepoint and actors | Source-faithful playable transformation |
| --- | --- | --- |
| `CH0006` — `02_chapters/CH0006.txt` | Before formula instruction, Han and the other children attend basic lessons with other instructors: martial basics, horse stance and straw-figure practice. | A stance/strike interaction on the straw figure can expose the basic attack control. This is a `GAMEPLAY_ADAPTATION` of source-grounded practice, not combat mastery or combat against an opponent. |
| `CH0010` — `02_chapters/CH0010.txt` | After Mo prohibits armed lessons and other instructors, Han privately borrows weapons from acquaintances and swings them occasionally for the feel. No sparring or fight is described. | A short optional control interaction may adapt these unsanctioned swings. Do not depict Mo approving it, add a teacher/opponent, or grant proficiency or progression. |
| `CH0012` — `02_chapters/CH0012.txt` | Han recalls joining one childhood group fight between poor and wealthy disciples at an unstated time; he was badly beaten and needed several days to recover. This is the earliest fight evidence found, but the memory does not place the incident before or after the `CH0010` restriction. | A short, non-linear playable memory is faithful if clearly undated and the loss/recovery stay fixed. Do not let player choices avert the beating, assert chronology relative to `CH0010`, or grant combat progression. |
| `CH0015`–`CH0019` — `02_chapters/CH0015.txt`–`CH0019.txt` | Four years later Han is fourteen and watches other disciples’ informal unarmed and weapon bouts, arranged over a broken engagement. No official gate sanction is shown. Han does not enter and considers his skills insufficient to defeat an ordinary peer. | Observation, spectator dialogue and attributed gossip are available; Han must not be made a contestant or gain a combat result here. Preserve who witnessed or told each detail. |
| `CH0020`–`CH0021` — `02_chapters/CH0020.txt`–`CH0021.txt` | Li Feiyu threatens Han with a blade and causes a shallow neck wound; Han does not retaliate. | Play as a scripted threat/injury and power imbalance, not as a duel or a winning combat sequence. |
| `CH0023`–`CH0025` — `02_chapters/CH0023.txt`–`CH0025.txt` | Han buys rabbits to test medicine; the test animals are not hunted. Formula practice continues separately. | Use a medicine-testing interaction, not a hunting quest or combat skill milestone. |
| `CH0026`–`CH0028` — `02_chapters/CH0026.txt`–`CH0028.txt` | Han prepares medicines and considers possible future violence, without an enacted fight or permission to learn weapons. | A preparation/planning beat does not grant combat training. |
| `CH0029`–`CH0030` — `02_chapters/CH0029.txt`–`CH0030.txt` | Mo paralyzes and searches Han; Han cannot exchange blows. Mo’s former martial exploits are his own narrated history. | Preserve the scripted restraint and late revelation; do not turn it into Han’s sparring or an escape victory. |

**Finding:** `CH0006` establishes basic teacher-led stance/straw-figure practice before formula lessons; `CH0010` establishes Mo’s later restriction and Han’s occasional private weapon swings despite it. Those swings are not authorized lessons, sparring or evidence of mastery. The `CH0012` childhood brawl is a fixed-loss memory at an unstated date. No Mo-authorized Han sparring or hunting is established through `CH0030`.

All CH0001–CH0030 interactions remain nonsexual in this mapping. Han is ten at the opening and fourteen after the four-year interval; do not extend age-uncertain characters into sexual/romantic content.

## Combat, progression and adaptation limits

- `CH0001`–`CH0010` do not establish an actual fight by Han. The admission climb is an endurance/traversal test, not combat. `CH0006` supports basic dummy practice; `CH0010` describes limited private weapon handling after Mo’s prohibition.
- Use the `CH0006` straw-figure lesson to introduce attack controls as a `GAMEPLAY_ADAPTATION`. The `CH0012` memory may be playable out of chronological order if undated and its defeat remains fixed. Neither adaptation should grant a win, mastery or persistent combat progression. For additional source-faithful combat rewards/enemies, audit later chapters directly; macro summaries alone are not sufficient.
- The first formula is unnamed in this range. Do not label it with a later-revealed name or realm. Keep “small bodily energy” as Han’s observation and his interpretation separate.
- The bottle’s appearance is `CH0010`; it is sealed and unexplained at the end of this range. No resource, crafting, medicine-growth or supernatural effect is available to the early character projection.
- All source interactions in these chapters are nonsexual. Han is a child; Wuyan is explicitly thirteen; all other unstated ages remain uncertain and cannot be presumed adult.

## Validation and downstream use

- Cross-check chapter IDs, names and chapter spans against `Source-Packet.md` and local `BOOK-FRM/manifest.json` / `01_source/chapter_boundaries.json`.
- Use only the direct `02_chapters/CH0001.txt`–`CH0010.txt` reading for this mapping. Generated `MSP`/`MSM` notes are navigation only.
- `CH0011`–`CH0030` have been directly read only for the focused combat boundary above. Continue broader scene, character or system mapping from direct source chapters; do not treat a future-range summary as a reviewed fact.
- Internal development does not confer rights to distribute the adaptation. No novel text or media assets are bundled by this mapping.
