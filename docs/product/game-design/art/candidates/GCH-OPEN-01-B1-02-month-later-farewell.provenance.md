# GCH-OPEN-01 B1-02 月后门前送行整屏候选 — 来源记录

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL_CANDIDATE` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_GODOT_CONSUMED` · `NOT_RELEASE_AUTHORIZED` · **不是游戏截图**。

这是 B1-02 独立时间片的完整送行画面候选，不是初访日的延续镜头。它是全屏候选图，不是可用角色图集或已集成场景。仅限内部美术/构图迭代，不能代替 Owner 最终选择或权利审核。

## 文件、输入与工具

- 候选文件：`GCH-OPEN-01-B1-02-month-later-farewell-ART-PROVISIONAL.png`
- 生成原件：`C:\Users\LOCAL_USER\.codex\generated_images\01a186de-ff0d-7fc1-850a-a9abf6b5bb9a\exec-b4d359c1-556d-4998-96f8-f57ef4f158ec.png`
- 工具：Codex 内置 `image_gen`，以本地候选图编辑合成；未调用付费 CLI/API。
- 输入图 1：B1-01 环境母图 `GCH-OPEN-01-B1-01-front-room-ART-PROVISIONAL.png`，SHA-256 `48F3A38E15AA598E231A0BFC84FB9EEC40331467D1A81FE790A55E107A939ADA`。
- 输入图 2：B1-01 四人整屏候选 `GCH-OPEN-01-B1-01-front-room-with-family-ART-PROVISIONAL.png`，SHA-256 `17A5EF99716957AECD6962D736427E06503485C30E0E7F1D154CA66576939974`。
- 模型标识及费用：工具未公开模型标识；费用未观测。
- 尺寸：1672 × 941 px；文件字节数：2,732,545。
- SHA-256：`DB0B91E9360DCFB13F12089617CDF7D73E8F51BBDDCB9EF6D689F796EF2E192F`.
- 生成日期：2026-10-29（本机任务日期）。

## 来源事实和视觉推论

- 时间及人物事实依据：BOOK-FRM CH0001 已核对内容及 `GCH-OPEN-01-BEAT-CARDS.md`，设计工作树提交 `b4e70cdd2881e71345c22873be4cf6bcdf699507`；构图参考 `GCH-OPEN-01-B1-02-month-later-farewell.svg`。
- 本 beat：初访约一月后，三叔返回接韩立，父母在门前送行；韩立仍是 CH0001 的十岁时点。不能把它与三叔初访合成同一天，也不能在画面里增加兄弟姐妹。
- 房屋外形、门槛内外关系、院落路径、离开方向、四人的确切站位和姿态均为构图推论。父母与三叔的成人外形、面容、发式、年龄及服装未由来源确定。
- 服装色系和简化轮廓沿用 B1-01 候选以建立视觉连续性；一个月内是否换衣没有来源说明，因此图中维持近似穿着只是一项连续性选择，不是原著事实。图像编辑并不保证人物细节与上一幅逐像素一致。
- 韩立明显小于成人；约 0.72–0.78 的相对高度是布局估计，不是原著身高数据。

## 视觉检查

已目视检查整屏图：同一近正俯视镜头和室内桌席/门口/短院路保持连续；父母立在门槛内侧，三叔和韩立位于门外路径，当前场景是送行而非围桌初访。画面只出现这四人，角色全身可辨，无字幕、标注或 HUD。人物外貌与衣着仍是候选推演，不作为角色定稿。

预览 UI 的对话面板会遮挡画面下方的出发行程。此候选按完整场景本身组织，未为了临时字幕覆盖而把离开人物虚移到屋内；如需审看门外两人，应在剧情呈现时安排场景净画面/淡出版，而不是据此认定当前候选已通过实际游戏视觉验收。

## 完整 imagegen 提示词

```text
Use case: compositing
Asset type: One complete 16:9 full-screen internal art-direction candidate for CH0001 B1-02, the farewell about one month after the first visit. Preserve it as one full image; do not make sprite sheets or panels. Private design review only, not final product art.
Input images: Image 1 is the environment-only B1-01 front-room plate and is the primary reference for the same household, architecture, overhead camera, palette, painted materials, doorway, and yard path. Image 2 is the B1-01 four-person scene and is only a continuity reference for the four provisional figure designs, clothing colors, relative scale, and rendering treatment; do not copy its seated positions or first-visit action.
Primary request: Compose the same modest rural home at its front threshold, viewed from the same near-direct overhead 2D camera, with the house interior above the doorway and the short yard path outside below it. Keep the same timber and earthen-wall construction, floor material, warm subdued light, rough ground, and woodwork language as Image 1. This is a later time beat, not the first visit.
Scene/action: Show exactly four people. The father and mother stand together at the doorway/threshold, facing outward and seeing Han Li off. The adult third uncle has returned about one month later and is now leaving with Han Li. Put the uncle and the ten-year-old Han just beyond the threshold on the yard path, oriented away from the home; they are beginning to depart together. Han remains clearly a ten-year-old child, approximately 0.72–0.78 of adult figure height as an art-layout estimate only. Keep all four bodies fully readable in the complete image. Do not show the earlier table conversation.
Continuity and scale: Keep the same clothing palette and simple garment silhouettes as Image 2 for all four; one-month elapsed time does not require invented costume changes. The two parents and uncle remain adult-looking with similar height; their exact ages, faces, hair, and clothing details are unknown and remain generic visual inference. Preserve Han's child proportions and same provisional appearance. The scale ratio is only a composition estimate, not a source measurement.
Composition: Doorway is the clear center of the farewell. Parents are on the home side, one to either side of the door. Uncle and Han are on the outer path, next to each other with a small natural gap from the parents. Leave a readable route out of frame and keep enough open yard around the four figures. Keep the same lighting direction and painterly line/texture style, no dramatic gestures or melodrama. The house footprint and yard are design inference but should look like the same home as Image 1.
Restrictions: Exactly the four named roles; no siblings or extra villagers. No props added to hands, no luggage, weapons, fantasy costume, emblems, labels, text, time cards, UI, HUD, subtitles, borders, watermarks, calligraphy, or logos. Do not imply a new plot event or show the one-month gap as same-day. No source-novel prose, no copied commercial art, no recognizable external characters.
```

## 使用边界

仅限项目内部候选审查与 Debug 原型探索。没有接入 Godot，未经过 Owner 艺术审批，也未获得公开发行或改编权；不会自动替换正式运行时素材。不得从全屏图直接切出正式图集、将其套用到其他年龄/时间点，或把生成外貌当作原著设定。
