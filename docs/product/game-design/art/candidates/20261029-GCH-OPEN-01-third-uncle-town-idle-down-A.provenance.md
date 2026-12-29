# GCH-OPEN-01 青牛镇三叔单帧候选 A — 来源与切图记录

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_RUNTIME_CONSUMED` · `NOT_RELEASE_AUTHORIZED`。

## 范围

CH0002 青牛镇客栈后院时点的一张正面、面向下方的静态全身候选。此图可由 `AnimatedSprite2D` 通过一帧 `idle-down` 消费；它**不是走路动画、完整角色模型、Canonical 角色资料或正式美术**。衣着、面容、发式和体格比例均不得外推至其他章节时点。

## 原文依据

- 私有原文：`D:/Dev/Repos/book-dissect/books/BOOK-FRM/02_chapters/CH0002.txt`，SHA-256 `3CC18B72B26143B32FF082A529D62C8C73875CEDCD01461019C84E627807268F`。
- CH0002 L9–11：韩立称呼的三叔是本家亲属，绰号“韩胖子”；三天行程后入镇并将韩立带入酒楼后的小院。L17–23 记录他短暂离开并于当晚回到住处。这里仅为对应角色/时点，不复述原文对白。
- 原文未给出此时点的三叔精确年龄、脸型、发式、胡须、衣着、身高或游戏尺度。绰号只支持把“敦实/偏胖”作为保守视觉解释，不构成人物尺寸数据。

## 视觉推论

宽肩和圆腹、成人感面容、发髻和胡须、棕色外袍、浅内襟、深色腰带与裤装都是候选设计推论。它们不是原著设定；最终角色外观仍待 Owner 集中审美审查。没有武器、门派标记、行李或金钱袋。

## 参照及生成记录

- 人工查看了青牛镇环境候选 B（[文件](20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png)，SHA-256 `6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90`）和早期韩立静态三视图（integration worktree 文件，SHA-256 `7E0D8B62B35AE2B4DF2F9F85FB9D83A476068BAD5DF8D8E53B12D27939E215C0`），用于评估场景色值、角色画法和屏幕尺度。图片文件未作为 imagegen 输入；提示词以文字描述风格。
- 使用 Codex 内置 `image_gen` 生成一次；没有调用 CLI/API。工具未报告模型标识或费用（未观测）。生成原件保留于 `C:/Users/LOCAL_USER/.codex/generated_images/01a186de-ff0d-7fc1-850a-a9abf6b5bb9a/exec-1ef37276-e597-4df3-a540-ea367cf95750.png`。
- 提示词（原文）：

```text
Use case: stylized-concept
Asset type: one isolated 2D NPC sprite candidate for a private Godot RPG debug scene
Primary request: Create one full-body, front-facing idle portrait of Han Li's third uncle as a broad, noticeably plump adult-presenting rural traveler. The only source-grounded visual cue used here is the nickname "Han Pangzi" and the story relationship as Han's uncle; exact age, face, hair, and clothing are not specified, so keep those details generic and do not imply a precise age.
Scene/backdrop: none; genuine transparent alpha background.
Subject: one stocky man standing upright, facing slightly downward toward an approaching player, neutral patient expression, hands relaxed at his sides, clear feet and readable silhouette.
Style/medium: polished hand-painted 2D Chinese fantasy RPG character illustration, restrained painterly texture and controlled dark linework, visually compatible with the reviewed game references: warm muted earth cloth, soft off-white collar, charcoal/indigo sash and trousers, natural skin tones. Keep the texture simple enough to read when the full figure is displayed at about 60 screen pixels tall over a detailed warm-earth and deep-green overhead town map.
Composition/framing: portrait canvas about 1:2; single character centered, full body visible with margin, feet aligned to a clear bottom anchor around 94% canvas height. Broad torso about 1.35x Han's narrow torso, but only modestly taller than the existing early-youth Han candidate; practical NPC silhouette for a 2D overhead exploration game.
Lighting/mood: soft even daylight, no cast shadow outside the character silhouette.
Constraints: transparent background, clean antialiased alpha edges, no checkerboard baked into pixels. This is ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL only. Generic visual inference for clothing and face; no exact age, canon biography, or new story facts.
Avoid: childlike proportions, sexualization, real-person resemblance, elaborate costume, sect robe, insignia, weapon, bag, money pouch, jewelry, hat, extra people, environment, floor, ground shadow, text, labels, UI, border, watermark, animation sheet, multiple views, cropped feet, transparent gray pattern, large halo.
```

## 输出与小尺寸建议

- Godot 文件：`apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-idle-down-A-ART-PROVISIONAL.png`，887×1774 px，RGBA，1,958,511 bytes，SHA-256 `FEE5209C02A15198704A20F610DDBFB84B435AD03900A17AC249C0B87C2B10B6`。
- Godot 资源：`apps/rpg-godot/resources/art_trials/third-uncle-town-idle-down-A-ART-PROVISIONAL.tres`。仅有一帧 `idle-down`，不会自动提供其他朝向或移动。
- PowerShell/.NET 只读像素扫描：`Format32bppArgb`；四角 alpha 均为 0；中心透明边距 sample alpha 0；衣身 sample alpha 253。alpha≥128 的可见框 `(11,18)–(875,1752)`，865×1735 px；脚底基线 `y=1752`，全透明画布 887×1774。低 alpha 边缘延伸到 x=0，边缘留白很窄，应在实际角色尺寸再核查，当前不视为最终 cutout 通过。
- 以青牛镇现有相机 zoom=1.0、1024/640=1.6 拉伸，建议显示**可见高度 54 屏幕像素**：`Sprite2D.scale ≈ 0.019452`；可见宽约 26.9 屏幕像素，完整画布约 55.25×27.6 屏幕像素。居中绘制时脚底锚点偏移建议 `offset.y ≈ -16.83 WU`。这是从实测 alpha 框计算的消费建议，尚未在 Godot NPC 或实际场景验证。
- 白/绿背景诊断复合图只用于检查 alpha，不是交付素材或游戏截图；未执行运行时消费、角色排序/碰撞审查或 Owner 视觉审批。

## 提示词来源和权限

这是以本地已授权内部研发任务为依据的候选角色设计。原著全文及其 IP 权利不随本文件或图像生成授权公开改编、发行。不要将本候选放入公开发行包。