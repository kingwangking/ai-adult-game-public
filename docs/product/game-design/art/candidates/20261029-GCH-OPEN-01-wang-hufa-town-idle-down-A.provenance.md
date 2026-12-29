# GCH-OPEN-01 青牛镇王护法单帧候选 A — 来源与切图记录

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_RUNTIME_CONSUMED` · `NOT_RELEASE_AUTHORIZED`。

## 范围

只覆盖 CH0002 青牛镇招募出发前的王护法单人静态正面像；Godot 资源仅有一帧 `idle-down`。不是走路动画、完整角色模型、Canonical 人物记录或正式美术，也不外推后续章中人物穿着/状态。

## 原文依据

- 私有原文：`D:/Dev/Repos/book-dissect/books/BOOK-FRM/02_chapters/CH0002.txt`，SHA-256 `3CC18B72B26143B32FF082A529D62C8C73875CEDCD01461019C84E627807268F`；`CH0003.txt`，SHA-256 `F0D19A212F76365368F3B4710FA98898676D7607DBEE8BE46AFEB6E638A7F999`。
- CH0002 L31–37 描述王护法约四十来岁、身形瘦削、行动敏捷、显得身手不弱；当日态度傲慢，负责领这批被举荐的孩子上路。CH0003 L9–22 延续其带队前往彩霞山并在路上领行的职责。
- 原文未说明此处的具体脸型、发式、胡须、衣料/颜色、装备或衣服徽记。本图不把马车或旗帜转移到角色身上。

## 视觉推论

瘦而结实的轮廓、深蓝灰外袍、浅灰内襟、布带、发髻和胡须、收紧的眉眼都是候选画法推论。具体服饰、面容、发式未获原文来源支持，不能称作角色 Canon。

## 参照及生成记录

- 人工查看了青牛镇环境候选 B（[文件](20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png)，SHA-256 `6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90`）和韩立 CH2–4 静态候选（SHA-256 `7E0D8B62B35AE2B4DF2F9F85FB9D83A476068BAD5DF8D8E53B12D27939E215C0`）；图片文件未作为 imagegen 输入，提示词文字描述了手绘纹理和低饱和服色。
- 使用 Codex 内置 `image_gen` 生成一次；无 CLI/API 调用。工具未报告模型标识或费用（未观测）。生成原件保留于 `C:/Users/LOCAL_USER/.codex/generated_images/01a186de-ff0d-7fc1-850a-a9abf6b5bb9a/exec-bd62621f-78f9-4a0f-93bd-d581265f1326.png`。
- 提示词（原文）：

```text
Use case: stylized-concept
Asset type: one isolated 2D NPC sprite candidate for a private Godot RPG debug scene
Primary request: Create one full-body, front-facing idle portrait of Wang Hufa at the Qingniu-town departure beat. Source-grounded cues for this timepoint: a lean man around forty, agile and capable, with a proud, impatient bearing; he is leading the child recruits onward. Keep his exact face and clothing generic because the source does not specify them.
Scene/backdrop: none; genuine transparent alpha background.
Subject: one slender but fit adult man, upright, facing slightly downward toward the arriving player, restrained haughty neutral expression, arms relaxed at his sides, full body and feet clearly visible.
Style/medium: polished hand-painted 2D Chinese fantasy RPG character illustration, restrained painterly texture and controlled dark linework. Match the existing Han candidate's carefully painted character rendering and muted earth/charcoal color treatment; remain readable over the existing detailed overhead Qingniu town map.
Clothing: simple, practical travel layers in dark slate-blue and charcoal with a small light-gray collar and muted cloth belt for silhouette separation. Clothing colors are visual inference, not source facts. No sect insignia or ornate official costume.
Composition/framing: portrait canvas about 1:2; one character centered with clear transparent margin; feet aligned to a bottom anchor around 94–98% canvas height. Lean silhouette clearly distinct from the broad third-uncle candidate; adult height comparable to the existing Han candidate at small game scale.
Lighting/mood: soft even daylight, no cast shadow outside the character silhouette.
Constraints: transparent background, clean antialiased alpha edges, no checkerboard baked into pixels. ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL only; no age beyond the source's approximate forties, no invented canon biography.
Avoid: childlike proportions, elderly face, sexualization, real-person resemblance, dramatic villain design, elaborate costume, sect robe, insignia, weapon, sword, flag, carriage, bag, jewelry, hat, extra people, environment, floor, ground shadow, text, labels, UI, border, watermark, animation sheet, multiple views, cropped feet, transparent gray pattern, large halo.
```

## 输出与小尺寸建议

- Godot 文件：`apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-idle-down-A-ART-PROVISIONAL.png`，887×1774 px，RGBA，1,357,237 bytes，SHA-256 `8D3205778F21ECB835FD4A4DEBC411E54C9893D7DF552AC93A18D281A79F2866`。
- Godot 资源：`apps/rpg-godot/resources/art_trials/wang-hufa-town-idle-down-A-ART-PROVISIONAL.tres`。仅一帧 `idle-down`。
- PowerShell/.NET 只读扫描：四角 alpha=0，抽取衣身 alpha=253；alpha≥128 可见框 `(166,37)–(730,1738)`，565×1702 px，脚底基线 y=1738。低 alpha 范围扩至 `(138,32)–(844,1742)`；在白/绿诊断复合图上边缘存在微弱色边，需小尺寸实际渲染再审，不把“透明通道存在”宣称为 cutout 完全通过。
- 在 zoom=1.0、1024/640 拉伸下建议可见高度54屏幕像素：`Sprite2D.scale ≈ 0.019830`；alpha≥128 框可见宽约17.9屏幕像素，完整画布约56.3×28.1屏幕像素。居中 Sprite2D 对齐脚底可试 `offset.y ≈ -16.88 WU`。仅为根据像素框计算的起始值，尚未做 Godot 实际消费或排序/碰撞验证。
- 白/绿复合图片仅为 alpha 诊断，不是生产素材/游戏截图。角色透明候选尚未经独立审美或 Owner 最终批准。

## 权限

项目授权仅覆盖私有内部研发试用，不授予原著改编或素材公开发行许可。此候选不得用于公开发行包。