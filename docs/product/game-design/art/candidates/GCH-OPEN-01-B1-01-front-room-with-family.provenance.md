# GCH-OPEN-01 B1-01 前屋人物在场整屏候选 — 来源记录

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL_CANDIDATE` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_GODOT_CONSUMED` · `NOT_RELEASE_AUTHORIZED` · **不是游戏截图**。

这是前屋完整画面的人物调度候选。它基于已保存的 B1-01 环境母图编辑生成，仍是一张完整整屏图；没有拆成角色图集或运行时部件。四个角色均只作当前设计 beat 的视觉占位与美术方向验证。不要将此图当成最终角色设定、确切原著服饰/外貌、授权结论或已完成演出。

## 文件、输入与工具

- 候选文件：`GCH-OPEN-01-B1-01-front-room-with-family-ART-PROVISIONAL.png`
- 生成原件：`C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-38a845d7-5b8b-49c7-9d9d-32d4b2be5ebd.png`
- 输入图：`GCH-OPEN-01-B1-01-front-room-ART-PROVISIONAL.png`，SHA-256 `48F3A38E15AA598E231A0BFC84FB9EEC40331467D1A81FE790A55E107A939ADA`。这是本分支先前生成并记录的完整前屋环境候选。
- 工具：Codex 内置 `image_gen`，以本地输入图作图像编辑；未调用付费 CLI/API。
- 模型标识及费用：工具未公开模型标识；费用未观测。
- 尺寸：1672 × 941 px；字节数：2,766,805。
- SHA-256：`17A5EF99716957AECD6962D736427E06503485C30E0E7F1D154CA66576939974`。
- 生成日期：2026-10-29（本机任务日期）。

## 来源事实和视觉推论

- 设计依据：`GCH-OPEN-01-BEAT-CARDS.md`，设计工作树提交 `b4e70cdd2881e71345c22873be4cf6bcdf699507`；布局参考 `GCH-OPEN-01-B1-01-first-visit-front-room.svg`。原著依据仅限 BOOK-FRM CH0001 已核对事实：韩立十岁，采集归来后进入前屋，听父母与三叔谈话；三叔当日离开；此初访与约一月后的接人离别分开。
- 四人同处、韩立在门内听谈话符合当前 beat。桌边就坐、具体位置、垫席分配、手势、姿态、服饰、头发、配色、外观、成年人的体格比例、画面光线均为美术推论。
- 韩立被表现为明显的十岁前青春期儿童；相对成年角色约 0.72–0.78 的人物高度只是一项视觉布局估计，不是原著身高资料。父亲、母亲、三叔只按已知关系呈现为成年人；没有推定具体成人年龄。没有兄弟姐妹、额外人物、武器、身份徽章或独特道具。
- 角色为从上方观察的通用手绘人物，风格试图与前屋母图统一。不得外推成其他章节/年龄的韩立资产，不得替代原角色时间点审查。

## 视觉检查

已目视检查整屏输出：画面保留原母图的房间、桌席、门口、近正俯视和暖色手绘纹理；两名家长与三叔围桌，韩立位于门内。四人全身可辨，儿童明显小于成人。细部服饰和成人身份特征仍属模型推演，不能作为定稿依据。

父子/母亲/三叔在原型截图中的实际可用区域仍受 UI 阻挡：`b1-03.png` 的状态头部约占 0–165 px，对话面板约从 y=277 覆盖至画面底部；若把本整屏图直接压在该 UI 后，门边的韩立会被对话面板挡住。需通过原型导演模式调整/暂时淡出 UI 后再审角色构图。本候选本身未集成或测试该 UI 方案。

## 完整 imagegen 提示词

```text
Use case: compositing
Asset type: One complete full-screen 16:9 internal art-direction candidate for the opening CH0001 B1-01 scene. Preserve as one image; do not split into sprites or panels. Private design review only, not final product art.
Input image: Image 1 is the exact provisional hand-painted overhead front-room environment plate. Keep its camera, floor plan, table, three straw mats, doorway, short exterior path, lighting, materials, palette, and composition consistent. Do not replace or substantially redesign the room.
Primary request: Add exactly four quiet, natural, fully clothed figures into this existing environment as a single cohesive full-screen composition. This is the first family visit scene: a ten-year-old boy has just returned from gathering and pauses just inside the doorway, listening; his two parents and adult third uncle are seated in conversation around the table. Keep the three adults at the three existing straw mats (father at left mat, mother at right mat, uncle at the mat below the table); place the boy in the open floor just inside the bottom entrance, oriented toward the conversation. No other people or siblings.
Scale and camera: Strictly match the image's near-direct overhead 2D camera and readable ground-plane scale; do not switch to isometric or eye-level perspective. The adults are visibly adult, similar scale to one another. The boy is clearly preadolescent, approximately 0.72–0.78 of adult figure height as an art-layout estimate only; the novel does not specify this measurement. All four silhouettes must be legible against the floor while remaining secondary to the room.
Character design: Invent only generic provisional visual shapes needed to distinguish the roles at this scale. Modest, plain rural clothing in restrained natural colors; no decorative status symbols, fantasy armor, weapons, distinctive signature accessories, or detailed facial identities. Adult exact ages, facial traits, hair, and clothing are not established and must remain generic design inference. Han is a non-sexualized ten-year-old child with age-appropriate child proportions and fully covering clothes. Use one consistent painted rendering style and light direction matching the environment. Calm family conversation, not a dramatic pose.
Composition constraints: Keep all four figures clearly on the room floor, do not cover the table, preserve the bottom threshold and outside path, and leave enough negative space for later UI composition. No character labels, text, subtitles, UI, HUD, interface frames, logos, watermarks, calligraphy, or borders. No extra props, no fire, no new objects in hands. No additional narrative event. No source-novel prose or copied commercial art.
```

## 使用边界

仅限项目内部候选评审/Debug 原型探索。未获 Owner 艺术选择；未进入 Godot；未获公开发行授权；没有声称原著改编、角色设计或第三方素材权利已解决。未经进一步审查，不要把整屏候选直接裁成正式角色资产或复用到别的时间点。
