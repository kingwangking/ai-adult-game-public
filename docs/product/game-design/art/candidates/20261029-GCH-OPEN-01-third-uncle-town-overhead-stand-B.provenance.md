# GCH-OPEN-01 青牛镇三叔俯视站姿候选 B

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `NOT_FINAL_ART` · `NOT_RUNTIME_CONSUMED` · `NOT_RELEASE_AUTHORIZED`。

## 范围与判断

这是 CH0002 青牛镇角色的一张单帧、全身、俯视三分之四站姿候选，作为原正面立绘 A 的视角修订实验。它不是行走动画、完整方向集、Canon 人物设定或正式美术。图像尚未接入 Godot 场景，也没有真实地图上的尺度、排序、可读性或消费者验收结果；不得据此称角色美术已通过。

原始 PNG 可见头顶、肩部上表面和双脚。俯视角比 A 更接近地图视角，但面部仍清晰可见、衣褶细节较丰富，最终是否与真实青牛镇地图匹配仍待集成消费者审查。脚底上下位置有透视差，角色 pivot 和地图深度排序尚未测试。原始文件的上下透明边距不足 12%；应由 Godot 资源的 `offset`/缩放设置角色脚底锚点，不应改写 PNG 像素。

## 原著依据与设计推论

- 私有来源：`D:/Dev/Repos/book-dissect/books/BOOK-FRM/02_chapters/CH0002.txt`，SHA-256 `3CC18B72B26143B32FF082A529D62C8C73875CEDCD01461019C84E627807268F`。
- CH0002 L9–11 仅支持此时点的本家三叔身份、绰号“韩胖子”以及进镇后带韩立进入酒楼后院的情节。绰号仅作为敦实轮廓的保守推论，不代表精确体型或尺寸。
- 面容、年龄、发型、胡须、棕色外袍、浅色内衣、深色腰带、站姿及画风皆为候选设计推论；原文没有给出这些具体外观资料。候选不添加门派标记、武器、行李或额外剧情事实。

## 参照与来源

已用图像查看以下本地参照，并作为内置 `image_gen` 的图像输入：

1. 原三叔正面立绘 A：`apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-idle-down-A-ART-PROVISIONAL.png`，SHA-256 `FEE5209C02A15198704A20F610DDBFB84B435AD03900A17AC249C0B87C2B10B6`。用于保留角色候选的体格、衣着和发式连续性；A 本身仍保留为立绘备选。
2. 青牛镇地图 B：`docs/product/game-design/art/candidates/20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png`，SHA-256 `6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90`。仅作为环境色彩和手绘笔触参照。
3. B1 前屋人物画面：`docs/product/game-design/art/candidates/GCH-OPEN-01-B1-01-front-room-with-family-ART-PROVISIONAL.png`，SHA-256 `17A5EF99716957AECD6962D736427E06503485C30E0E7F1D154CA66576939974`。仅作为人物从上方观看的视角参照，不复制其人物身份或场景内容。

生成工具：Codex 内置 `image_gen`，使用上述三张本地参照编辑生成，无 CLI/API 回退。实际发起三次图像生成调用：第一张仍接近平视，第二张带有背景暗晕；均未作为交付。下列第三张为选定底稿。模型标识与费用未由工具报告（未观测）。原始输出保留于 `C:/Users/LOCAL_USER/.codex/generated_images/01a186de-ff0d-7fc1-850a-a9abf6b5bb9a/exec-64a5e6d2-d9a4-40f5-9400-325b30532637.png`，原始尺寸 1266×1242，SHA-256 `8437B221DDD7842B19D5A1A29989863A70055F2DCC0542154B13723807A1F116`。

原始输出 alpha≥128 可见框为 `(314,83)–(969,1183)`，尺寸 656×1101 px；四角 alpha 均为 0。按画布尺寸计，左、右、上、下透明边距分别为 24.8%、23.4%、6.7%、4.7%。此前提交 `763e03e3` 曾包含一份仅增加透明上下画布的中间版本：1266×1504、SHA-256 `C6E77853A2927F70F5361DD264555B6DF479C130C3714ED3DE42096784E21177`。该 padding 版本已从交付路径撤下并被原始 imagegen PNG 按原字节替换；**不要消费该历史 padding 版本**。当前 PNG 与工具输出原文件 SHA 相同。白底和亮绿底复合图仅曾作诊断，不纳入交付。

## 完整生成提示词

```text
Edit the first image into a single full-body overhead-map character sprite candidate of the SAME fictional third-uncle character. Preserve the stocky adult silhouette, brown outer robe, cream inner clothing, dark navy belt, tied dark hair, short beard and calm expression from reference 1; change camera/composition only. Reorient from frontal eye-level to a readable 35–45 degree top-down three-quarter view matching the overhead painted town map in reference 2 and overhead-view people in reference 3. Show crown and shoulder tops, complete robe and both feet from above, feet visibly grounded on one plane with natural standing weight, not floating or seated. Match muted earthy hand-painted rendering of map reference. Single centered character with generous true transparent margin (12% or more each side). No environment, floor, cast shadow outside silhouette, halo, text, UI, frame, badge, weapon, extra people, props, logos or new story details. Not frontal portrait or pixel art. Art provisional internal-debug candidate only; unstated appearance remains design inference.
```

## 文件与限制

- 图像：`apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png`
- 当前交付 PNG：1266×1242，RGBA，992,218 bytes，SHA-256 `8437B221DDD7842B19D5A1A29989863A70055F2DCC0542154B13723807A1F116`，与 imagegen 原始输出字节完全一致。
- `Sprite2D.centered=true` 时，alpha≥128 框相对画布中心的可见底边约为 `+562 px`；可先用 `offset.y=-562` 将最下方可见脚底对齐节点原点。若可见角色高度目标为 34 WU，初估 `scale≈34/1101=0.03088`。该映射仅为接线起点，需由真实地图消费者核验两脚接地点、可读性和深度排序；未做 Godot 验证。
- 未创建 SpriteFrames、未声明 idle/walk 动画质量达标、未修改场景或游戏代码、未接入运行时。
- 发行授权、最终艺术选择、角色正式外观及 CH0002–CH0009 的跨时点适用范围均未获批准。王护法没有在本批次生成或改动。
