# BOOK-FRM U3 Source-to-Game Mapping — 2026-10-20

Status: **integrated technical-candidate mapping, pinned to runtime code `c560d5a2dc1a2acaf7f6a0027ca8d943fbf624eb`.** Source facts and extraction limits are in [U3 Source Packet](U3-Source-Packet-20261020.md). This is an internal adaptation worksheet, not a production script or Owner canon approval. The IDs below are active in this candidate. The source stays local at `D:\Dev\Repos\book-dissect\books\BOOK-FRM` and every production asset must retain `book_id=BOOK-FRM`, source chapters, canonical timepoint, age certainty, knowledge scope and `asset_rights=local_internal_unlicensed`.

## Candidate game grouping

One game chapter need not equal one novel chapter. The following grouping preserves the main cause-and-effect sequence while allowing the four-year and half-year transitions to be authored as explicit time passages.

| Integrated candidate GameChapterId | Source span | Entry and exit state | Classification / hard boundary |
|---|---|---|---|
| `u3_frm_gc_bottle_anomaly` | CH0011–CH0014 | Han is still a child in Shen Shou Valley; exits after bottle opening and the four-year narration at formula level three. | `SOURCE_FAITHFUL` bottle and time jump; `GAMEPLAY_ADAPTATION` for inspection. Do not let player smash/open the bottle early or identify its later purpose. |
| `u3_frm_gc_four_year_return` | CH0015–CH0027 | Enters at age fourteen, returning to the wider gate; exits after Han has tested the liquid and made early medicine batches. | Keep Han a spectator in the gate contests; the Li aid and knife threat are fixed events. Animal and plant tests are not combat rewards. |
| `u3_frm_gc_hidden_preparation` | CH0028–CH0043 | Mo returns; Han conceals his fourth-level progress, becomes coerced, learns from Li, then returns from a four-month hideout with level six and limited self-defense techniques. | `SOURCE_FAITHFUL` for the coerced bargain, absence and return. The spy capture belongs to Li; Han is away and cannot be credited as the on-scene captor. |
| `u3_frm_gc_mo_confrontation` | CH0044–CH0061 | Han enters the return meeting under threat; exits alive after Mo's failed possession and Yu's later death. | The fixed outcome is Han survives, Mo dies and Yu is destroyed. Player actions may pace evasion/defense, but cannot grant Han a canon-changing early win or make the ritual optional. |
| `u3_frm_gc_valley_physician` | CH0062–CH0069 | Han discovers the latent poison/family bargain, binds Quhun and returns to a private Shen Shou Valley routine as its physician. | First stable return state is CH0065–0066. The audited source does not show Han returning to his birth family by CH0069. Keep the CH0069 girl, age 15–16, nonsexual and outside romance mechanics. |

## Source-backed locations and traversal limits

| Integrated candidate MapId | Source anchors | Grounded place facts | Traversal boundary |
|---|---|---|---|
| `u3_frm_map_shenshou_valley` | CH0011–CH0014, CH0023–CH0032, CH0044–CH0068 | Mo/Han residence, stone practice room, medicine garden, hidden ritual room, valley entrance and access to outside food/visitors. | Treat as an isolated valley. The text does not map every path, gate, interior or connection. Later Han controls entry by bell; do not grant open access to other sect areas from this map. |
| `u3_frm_map_caixia_gate_cliff` | CH0015–CH0019 | Cliff/slope vicinity, pine-covered route and a concealed gathering site where disciples watch informal matches. | It is an observed contest location, not a sanctioned arena. No source-backed direct route from the valley is given. |
| `u3_frm_map_hidden_pool` | CH0033–CH0035 | Small concealed basin surrounded by steep sides; access is through a narrow crawlspace whose exit is hidden in an old locust tree. | A secret meeting location, not a general exploration hub. Keep the access concealed and source-bounded. |
| `u3_frm_map_hidden_ravine` | CH0042–CH0043 | Narrow ravine between steep hills, thick thorns and overhead vines. CH0042 describes a single concealed rope lowered from the shorter summit as its only entrance/exit; the cave/tree-hollow crawlspace belongs to the separate CH0033 hidden pool. | It has no ordinary through-route. Han's concealed retreat is not a public fast-travel connector. The in-game route is an explicitly labeled gameplay adaptation; no cave/tree-hollow route is attributed to this ravine. |
| `u3_frm_map_mo_ritual_room` | CH0055–CH0064 | Sealed, windowless stone chamber with a floor diagram, jade inserts, lamps and candles; later destroyed by Han and Quhun. | It is a purpose-built private ritual space, not a reusable dungeon. It is removed from the exit state. |
| `u3_frm_map_li_chang_courtyard` | CH0068–CH0069 | Modest residence with a high, thick earth wall and a busy courtyard during the senior's illness. | One patient-visit destination. No road network or district connections are stated. |

The source gives points and narrow passages, not a complete navigable map graph. Every connector, free-roam route and encounter space beyond these facts is `GAMEPLAY_ADAPTATION`; do not report it as source geography.

## Combat, techniques and progression constraints

| Source event | Source outcome and status | Permitted adaptation |
|---|---|---|
| CH0012 remembered group brawl | Han joined one childhood fight at an unspecified date and was badly beaten, then needed days to recover. Its position relative to CH0010 is unknown. | Optional, clearly undated memory with the fixed loss. No mastery, victory, XP or claim that it happened after the weapon restriction. |
| CH0016–CH0019 disciple contests | Han watches other disciples. Wang Dapang wins one unarmed bout; another weapon bout ends with an injured loser; Li Feiyu disarms Zhao Ziling and wins. The quarrel is informal, not a sect tournament. | A spectator scene, comic panels or motion study. Do not make Han a contestant or credit him with any result. Attribute background claims to Jin Dongbao/other speakers. |
| CH0020–CH0021 Li's crisis | Han uses needles to revive Li. After Li takes his dose, Li threatens Han with a blade and leaves a shallow neck wound. Han does not fight back. | A bounded medical interaction and fixed injury. Do not turn the threat into a duel, parry victory or combat XP. Han's choice is to aid Li, not to defeat him. |
| CH0033–CH0035 practice with Li | Li reports that Han repeatedly loses their private bouts within a few moves when Li uses internal energy. Han improves at a hand technique over roughly two months; this remains instruction/practice, not proven field combat. | A training interaction with visible, nonlethal fixed losses; no learned Li technique is automatically a mastered combat ability. The source does not specify an exact count of bouts. |
| CH0045–CH0050 Han vs Mo | Han is initially stunned, recovers, uses smoke/concealment and short weapons; one near-stab is evaded, a spike grazes Mo's neck and threatens a poison. Han tires and loses sensation in his left hand. No win is recorded. | Choreographed defensive encounter with source-fixed survival and pressure. Do not add a branch where Han kills, defeats or permanently poisons Mo here. |
| CH0051–CH0054 Iron Slave capture / ritual setup | Iron Slave overpowers Han; his wrist is dislocated, shoulders badly strained and knee injured. He is held while Mo prepares the transfer ritual and applies a binding talisman. This is a forced loss. | Fixed capture and injury state, not a QTE that lets Han overcome Iron Slave. Do not grant weapon, XP or reward for the capture. |
| CH0055–CH0057 inner struggle | The attempted transfer fails. Han defeats Mo's spirit and damages Yu Zitong's; Yu escapes partially weakened. Mo is dead; Han wakes in his own body. | Abstract motion, sound or authored text can convey the internal conflict. Keep memories and acquired techniques separate: Yu later says memories/experience cannot be safely absorbed. |
| CH0060–CH0061 Han vs Yu | Han first claims cooperation, sprays an improved poison and attacks with a flexible blade. The poison inhibits Yu; daylight extinguishes the last spirit remnant. | Fixed outcome: Yu does not survive. No source-backed XP/drop or new usable skill is awarded. The poison, not a conventional duel, enables the outcome. |

**Earliest fight distinction:** CH0012 is the earliest Han fight, but it is an undated remembered childhood loss. CH0033 gives retrospective evidence of private sparring with Li, not a staged scene. CH0045 is the first on-page consequential fight in which the present Han acts as a combatant. None supports a canon combat victory/reward for Han before CH0061.

### Techniques and item state

- Early practice remains separate from combat mastery: teacher-led stance and straw-figure practice comes from CH0006 in the opening packet; CH0010 has occasional private weapon swings after Mo forbids armed lessons; neither yields a fight victory.
- The bottle is closed until CH0014, later produces repeatable green drops after suitable nights, and cannot store removed liquid for long. Its later use in maturing herbs remains hidden from Mo and other gate members.
- Medicine sequence: Han uses prior medical knowledge to identify Li's capsule; creates a pain-reducing dose for Li; tests the green liquid dangerously; then prepares medicine batches. Yellow Dragon Pill and Golden Marrow Pill help Han reach level four; Clear Spirit Powder does not neutralize the later capsule; Yangjing Pill supports wound recovery during thorn training.
- Instruction sequence: Li teaches a forceful method Han rejects as a poor fit, then helps him access the unusual manual collection. Han learns a hand technique, studies the visual/environmental sword method, and later selects a few fast techniques for survival. Do not grant the full manual collection as a combat move list.
- By the return, Han has hidden weapons, custom short blades, bells and several concealment/movement techniques; Luoyan Step is completed at the last day of his retreat. His Changchun Gong energy is not ordinary martial inner force and is not a general combat damage upgrade.
- CH0065–CH0069 add a bell-call physician routine and limited spell practice. Han has partly learned Fireball and Eye-Seeing; other introductory spells are still unsuccessful. Treat the medicines, techniques and spell limits as timepoint-specific.
- No source chapter in this packet grants a numeric experience award or loot table. Do not invent one as canon.

## Character knowledge and age projection

| Integrated candidate CharacterId | Timepoint / age certainty | What the character can know | Keep out of earlier knowledge |
|---|---|---|---|
| `u3_frm_char_han_li` | A child during CH0011–CH0014; CH0013 describes him as around ten but does not restate an exact age. The UI uses `10–13` as a conservative chronological bound before the CH0014–15 four-year jump, not as an exact source-stated age. Four-year jump: fourteen at CH0015; sixteen at CH0061; described as 16–17 at CH0065. | Own bottle observations, medical acts, training, threats and disclosures only as they occur. His belief that energy is ineffective for ordinary fighting persists until later source explanations. | Do not carry CH0001's exact age forward as a newly stated age at CH0011–CH0014. Do not reveal the bottle's later mechanics, Mo/Yu's real plan, Zhang's fate, possession rules or later spells before disclosure. His relative's letters are not a home visit. |
| `u3_frm_char_mo_dafu` | Says he is 37 at CH0030; exact stated age, not independently verified. | Public teacher/physician behavior plus his own private plans and lies. The source distinguishes his public explanation from his body-transfer aim. | Don't give early Han or Mo-dialogue scenes narrator-only revelations from CH0055 onward. |
| `u3_frm_char_li_feiyu` | Exact age unstated. | His own pill use, martial ambitions, training knowledge and dealings with Han. Sect history he shares must remain attributed as his report or Jin's report. | No knowledge of the bottle, later ritual plan or Han's secret items is established. Do not presume adulthood. |
| `u3_frm_char_zhang_tie` | Exact age unstated. | Before disappearance: his own Xiangjia Gong practice and ordinary shared time with Han. | Han does not know his fate until CH0063–CH0064; Quhun is an unthinking body, not Zhang as a speaking NPC. |
| `u3_frm_char_jin_dongbao` | Exact age unstated. | His own observations and gate gossip at the contest. | His account does not grant Han firsthand knowledge of every historical or private claim. |
| `u3_frm_char_yu_zitong` | Says he is a cultivator/former family member; exact human age at these scenes is not established. | Claims and disclosures begin in the ritual chamber/afterward; his testimony is self-interested and partly corroborated by Mo's account. | No early NPC receives his identity, plan, or possession rules before the source discloses them. |
| `u3_frm_char_quhun` | No age/personhood; it is a corpse body described as lacking its original soul. | Follows Han only after bell/blood control in CH0063. | Do not give it Zhang's memories, personality, dialogue, consent or independent goals. |

Wuyan in the prior packet is thirteen; the unnamed girl at CH0069 is about fifteen or sixteen. Both remain nonsexual minors. Other ages not stated here remain uncertain and are not eligible for adult relationship content by assumption.

## Media and playable-beat candidates

All player actions in this table are `GAMEPLAY_ADAPTATION`; source facts and fixed outcomes stay separate from adaptation.

| Source span | Suitable authored stage | Interactive possibility | Canon / production constraint |
|---|---|---|---|
| CH0011–CH0014 | Close-up stills or restrained motion for the bottle, night light and opening cycle; music/sound can carry the repeated-night passage. | Inspect the object, protect it and wait through authored cycles. | Do not reveal future item identity or let input bypass the source timing. Keep the injury mundane. |
| CH0014–CH0015 | Seasonal music-led transition or illustrated time passage. | Minimal status review at age fourteen after the transition. | Keep the exact four-year jump visible; don't present four years as one day. |
| CH0016–CH0019 | Comic/motion panels for spectator bouts, crowd divisions and Li's public reputation. | Observe positions, hear attributed testimony and inspect the social setting. | Han watches; he does not enter or win. Avoid turning the private challenge into a formal event. |
| CH0020–CH0022 | Tense interactive triage followed by a short, fixed threat scene; letters can carry the family distance. | Choose medical tools/sequence within a successful source-faithful treatment. | The blade wound and rescue are fixed; no duel. Letter content must be newly written and must not copy novel prose. |
| CH0023–CH0027 | Abstract or controlled motion for the heart disturbance, bottle cycle and plant changes; keep animal harm brief and non-gratuitous. | Run bounded medicine observations with recorded danger and fixed outcomes. | Do not convert rabbit tests to hunting or a repeatable reward farm; the source's two test rabbits die. |
| CH0028–CH0032 | Dialogue tableau or comic panels for Mo's return, coercion and conflicting explanations. | Inspect Han's constrained options and private plan. | Mo's story is incomplete; hide the actual transfer motive until its reveal. Preserve the family threat. |
| CH0033–CH0043 | Sparring demonstrations, manual-reading montage and a stealth/motion passage through the hideout. | Practice selected hand/sword techniques, commission gear, use cover and navigate the described ravine. | Li remains the source of instruction; Han's sparring losses remain. Spy capture and promotion belong to Li. Never claim the hideout is an open map connection. |
| CH0044–CH0057 | Multi-phase authored action/motion with controlled defensive inputs and an abstract ritual presentation. | Evade, use the already sourced gear and survive phases. | Source outcome is fixed: capture, injuries, failed transfer, Mo dead and Han alive. No alternate canonical win or imported combat reward. |
| CH0058–CH0061 | Dialogue and abstract visual metaphor for Yu's account and the spirit struggle. | Decide what to ask, then execute the source-fixed poison/daylight resolution. | Attribute metaphysical rules to testimony unless separately verified; don't convert memories into skills. |
| CH0062–CH0066 | Quiet letter-reading, object inspection and a return-to-valley transition. | Search Mo's belongings, test the bell at distance and accept/decline future tasks. | The latent poison remains unresolved. The family visit is an obligation proposed for later, not an event in this arc. |
| CH0067–CH0069 | Short spell study and a physician call into the courtyard; music or small character panels can introduce the new routine. | Practice limited spells and respond to the gate-bell request. | Show current spell limits. The unnamed 15–16-year-old girl is a minor; this is not an adult-romance unlock. |

## Adaptation and rights controls

- Use `SOURCE_FAITHFUL` for the recorded ages, time jumps, secrets, injuries, fixed results and disclosures. Use `GAMEPLAY_ADAPTATION` for traversal, inspection, training input, media timing and medical interaction that preserves those facts.
- Any version where Han defeats Li in the CH0016–CH0019 bouts, averts the CH0012 loss, defeats Mo before the possession scene, escapes Iron Slave's capture, retains Yu's memories or visits Mo's family before the letter is disclosed is a `CANON_DIVERGENCE_REQUEST`; do not present it as source-faithful.
- Every source-backed content asset must identify its chapter/timepoint, age certainty, who knows it, and local-only unlicensed status. The source audit does not establish a release license. Do not package novel text or recognizable source-derived media for public distribution.
