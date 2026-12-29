> **来源级产品历史/条件参考（H/L4，2026-10-31 文档整理）**：下文旧“Latest/Current/未合并 PR/下一步”等字样只属于该文的历史日期/决策提案；其真实产品决定有保留价值，但**不可覆盖** [现行 SRS](game-design/REQUIREMENTS.md)和 [CH0001–0010 获认可的特定设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)。整体 [GDD](game-design/GDD.md)仍 DRAFT，产品与艺术/程序 GO 均需逐项 Owner 确认。此注释不改变原文历史事实，也不授予新任务。

# C01 → C02 — Provisional Requirements Seed

> **历史需求假说档案（2026-10-08–09）。** 当时“核心循环尚未决定”的表述已经由 10/12–14 Owner 选择主角扮演、传统章节式 RPG、暂停探索战斗练级和 NPC 交互的后续决定覆盖。当前已定行为请见 [Game Direction](game-direction.md)；本表仍是功能候选/验收种子，不能误称已完成 PRD。

Status: **DRAFT / HYPOTHESIS**, 2026-10-08. **Not approved PRD or final feature scope**. These IDs exist for traceability, not as a preselected engine/gameplay design.

| ID | Candidate need (owner-level intent / design hypothesis) | Evidence or assumption | Proposed acceptance / C02 research gate |
|---|---|---|---|
| PROD-ROMANCE-01 | Most eligible **adult** NPCs should be individually approachable/pursuable; romanceability is not restricted to a handful of premium heroines | Owner 2026-10-09; inspired by broad-cast fantasy in `第二魔仙`, NOT commercial IP permission | Multiple distinct sample NPCs support visible personalized romance progress, preserving refusal/availability and accurate depth disclosures |
| NFR-ROMANCE-ISOLATION-01 | **V0 romance outcomes cause ZERO change to core game and main story state**, even if personal relationship data/events change | Explicit owner first-version choice | Given identical initial saves and identical core actions, runs with vs without romance have identical main quest, world progress, cultivation/resources, combat, economy, factions and main ending; per-NPC personal records may differ |
| FR-ROMANCE-OFF-01 | Core game is fully completable without any romance interaction or AI inference | Owner 2026-10-09, host-first product | Playable main loop and main state persistence pass with romance skipped, and all optional NPC AI disabled |
| NFR-ROMANCE-SCALE-01 | New eligible NPCs can gain a distinct, minimal romance experience without adding bespoke world branch logic | Broad-coverage goal; estimated authoring not yet tested | Measure per-NPC authoring/art/edit/test effort, separate generic interactions from special authored content, and assert no branch into core main-plot state |
| PROD-01 | Real **adult-oriented**, enjoyable, coherent game, not a chatbot or Runtime showcase | Owner product invariant | A player can describe game actions, goal, feedback, and adult content's actual role from a real 5–10-minute demo |
| FR-BASE-01 | One complete player activity produces a persistent consequence | Product hypothesis across A–D | Start → act → state changes → visible meaningful consequence → save/reopen reproduces fact, with no API key |
| FR-CHAR-01 | At least one recurring **adult** NPC has consistent identity, motivations, observable relationship state and authored reactions | Game host principles | Two distinct player paths cause intentionally different valid reactions or availability; no model response creates game facts |
| FR-ADULT-01 | Authored age-appropriate/consensual adult content is integrated with meaningful player progression or relationships | Owner intends adult genre; platform constraints pending | Product storyboarding links interactions/choices to authored adult-focused reward/episode under host state checks; actual representation/content scope awaits owner decision |
| FR-UX-01 | Early game communicates choices, consequences and next activity without excess explanation | Hypothesis | Cold player observes feedback and can complete mini-slice without hidden debug steps; usability criterion TBD from prototype |
| FR-SAVE-01 | Game state and player choices survive close/reopen, without incompatible AI memory changing them | Host owns facts | Restart test compares authoritative world/NPC/progression state before and after; invalid AI proposal cannot alter it |
| NFR-PROD-01 | Solo-development asset pipeline is low-cost, consistent and maintainable | User AI-assisted production strategy | A sample character and setting can be reused across required expressions/scene variants; track source/licensing, editing time, actual provenance, manual rework |
| NFR-POLICY-01 | Adult distribution, AI disclosures, consent, age and rights are addressed against selected region/channel | Official Steamworks / itch policies show restrictions | Record exact current channel/provider terms and enforce an allowed release scope before distribution; no BYOK evasion assumption |
| NFR-SCOPE-01 | First prototype is sufficiently narrow to prove fun before infrastructure | M0 concepts and solo limits | Tiny scene, few characters, one meaningful consequence; avoid full city, 3D cutscenes or persistent multi-agent loop before gameplay proof |
| FR-AI-01 | **Only if validated:** optional Agent improves real NPC experience | Hypothesis, no acceptance yet | With Agent off: baseline complete; when on: identity/context, bounded permitted actions, rejection/no mutation on invalid request and observable fallback on failure |
| NFR-AI-01 | **Only if validated:** player authorization/Key privacy/latency/spending strictly bounded and platform/provider-compliant | Official Steamworks, BYOK and inference economics risks | Secret never enters save/log, hard caps/timeouts, clear opt-in; compatible content/market distribution pathway verified; actual budget values TBD |

## 最新 Owner 已决定的多模态演出需求增量（2026-10-17；不等于已实现）

| ID | 要求 | 后续可验证的验收方向 |
| --- | --- | --- |
| PROD-PERF-01 | **小说内容采用多种媒介、每种媒介可使用多种审美风格**；书法、诗词、音乐、绘画/人像、漫画、动画、抽象视觉/视频、配音与声景均是可选表达语言 | 同一原创世界有明确不同媒介主导的事件，且至少一个媒介呈现两种有叙事理由的风格，不仅仅换背景滤镜 |
| FR-PERF-02 | **玩家作为主角**在地图与演出之间连续切换，剧情可用主观/越肩/全景/图卷/音乐等合适形式表达，允许停顿、观察、回应、返回操作 | C1 进入多媒体段→互动检查点→恢复 RPG 操控与任务状态，参与不更改固定 Canon |
| NFR-PERF-03 | **断网/不使用运行时 AI 仍是成熟完整游戏**：地图/战斗/成长/章节/保存和作者已定稿、丰富的视听演出全部可用 | 无模型 Key 且离线实机完整体验，正常跳过/重启/字幕/音频和视频降级；不能只剩文字占位 |
| FR-AGI-04 | AI/AGI 同时作为**制作期多风格内容工具**和**可选运行时角色智能/局部内容扩展**，但两类能力严格分开 | 分别记录制作质量/工时/版权与 AI-on 主观体验/时延/费用/人物真实性；不把离线 CG 当成运行时推理 |
| NFR-PERF-05 | 多风格的人物/场景/声音识别锚点、书法中文校对、授权来源、无障碍/减少运动和失败回退 | 审核人物一致性、空间/时间连续、书法文字正确、来源清单与权利边界、实际观看的审美意见 |

完整产品约束见 [多模态演出方向](multimodal-performance-direction.md)、[演出矩阵](narrative-performance-matrix.md)、[Godot 最小职责边界](../architecture/multimodal-performance-boundary.md)。这里仅补充需求种子，不宣称已经完成正式 PRD 或 Function Complete。

## Explicit unknowns (not defects to paper over)

- User target region, language/market, distribution and payment strategy.
- **具体世界/故事 IP 和成人表现细节**仍开放；**核心循环不再开放**：主角亲历章节剧情 RPG，主线可暂停探索、战斗、练级和 NPC 交互，参见 [Game Direction](game-direction.md)。
- Art direction and animation depth/character standard.
- Allowed and practical providers, per-image/per-audio commercial licensing, actual hardware/production cost.
- NPC AI *on* benefit and feasibility: model cost, latency, content limits and acceptance. It may be skipped entirely.

## Traceability routing

`PROD-01` → `docs/product/concept-options.md` → future owner-selected PRD → future gameplay prototype/playtest; `FR-BASE-01/CHAR-01/SAVE-01` → game Host state/Action design only after engine choice → executable smoke; `NFR-PROD-01` → asset pipeline trial; `NFR-POLICY-01/AI-01` → official policy register, chosen provider/channel gate. Do not treat these as implemented.

C02 may split/rewrite IDs after an **explicit** owner concept decision; preserve mapping history and update status.
