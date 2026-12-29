# GCH-OPEN-01 青牛镇王护法俯视站姿候选 B

**状态：** ART_PROVISIONAL · INTERNAL_DEBUG_TRIAL · NOT_OWNER_APPROVED · NOT_FINAL_ART · NOT_RUNTIME_CONSUMED · NOT_RELEASE_AUTHORIZED。

## 范围

CH0002 青牛镇招募出发前的王护法单张全身地图视角候选，用来修订候选 A 的平视正面画法。它不是走路动画、完整方向集、Canon 人物设定、正式美术或已通过消费检查的角色资源。候选中身体明显瘦于三叔 B；姿态有前倾和前后错步，作为站立 idle 是否合适仍待 GAME-I 实际消费者审查。

## 来源事实与视觉推论

- 私有原文：D:/Dev/Repos/book-dissect/books/BOOK-FRM/02_chapters/CH0002.txt，SHA-256 3CC18B72B26143B32FF082A529D62C8C73875CEDCD01461019C84E627807268F；相关时点描述王护法约四十来岁、身形瘦削、行动敏捷、显得身手不弱，并负责领被举荐的孩子上路。
- 原文未描述具体脸型、发式、胡须、衣料或颜色、装备、站姿。深蓝灰外袍、浅色领口/内层、腰带、发髻、胡须、面容、眉眼、衣褶、鞋靴与姿势均属美术设计推论，不能当成角色 Canon。

## 输入参考及生成记录

已先查看全部本地图像参考。使用 Codex 内置 image_gen 的图像编辑模式，无 CLI/API 回退：

1. 编辑目标：王护法正面候选 A，apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-idle-down-A-ART-PROVISIONAL.png，SHA-256 8D3205778F21ECB835FD4A4DEBC411E54C9893D7DF552AC93A18D281A79F2866。仅作为既有服色、轮廓和人物候选连续性来源；原 A 保留，不替换。
2. 视角/比例参考：已由消费者选择的三叔俯视站姿候选 B，apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png，SHA-256 8437B221DDD7842B19D5A1A29989863A70055F2DCC0542154B13723807A1F116。
3. 色调/地图视角参考：青牛镇地图候选 B，docs/product/game-design/art/candidates/20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png，SHA-256 6D9E428E9C368B29921E4515C33B3D7F71E59ADDDCA48685A6036BEF2C123C90。

工具没有提供模型标识、费用或独立权利结论（未观测）。生成原始文件：C:/Users/LOCAL_USER/.codex/generated_images/01a186de-ff0d-7fc1-850a-a9abf6b5bb9a/exec-92a2bdd1-ad3b-417b-9fdd-5f328465f05e.png。通过文件字节复制到工作树，未进行脚本裁切、缩放、补边、重绘或 alpha 修改；复制前后 SHA 相同。

## 实际生成提示词

Use case: stylized-concept
Asset type: one isolated full-body 2D town-map NPC sprite candidate for a private Godot debug scene.
Intent: edit reference image 1, preserving the same fictional Wang Hufa candidate and his restrained clothing palette while changing the camera and pose for actual overhead-map use. Reference 2 is only the successful overhead character-view and body-scale guide. Reference 3 is only the town map's camera, palette, and painted rendering guide.
Source-grounded character cues for CH0002: a lean adult man around forty, agile, capable, and proud/impatient in bearing. Do not add unsupported biography or precise appearance facts.
Camera and body: clearly elevated 35–45 degree top-down three-quarter map view like reference 2, with the crown and shoulder tops visible and the whole body and both grounded feet seen from above. The face may be small and understated at this map angle. The figure must read as standing on a ground plane, not a frontal eye-level portrait, not a camera looking upward, and not a floating paper doll.
Silhouette: slim, fit adult proportions, distinctly narrower than the stocky uncle in reference 2; composed, upright travel stance, weight naturally on both feet. Match reference 2's overhead silhouette proportions and map-readability at small scale, while keeping a comparable full-body canvas framing and ample transparent margins.
Clothing: preserve the original candidate's muted dark slate-blue and charcoal outer travel robe, light-gray inner collar/layer, and muted cloth belt. These colors and garment details are design inference, not novel facts. Keep restrained and practical. No insignia, weapons, ornaments, or extra objects.
Style: cohesive hand-painted Chinese fantasy RPG map character, soft painterly materials and controlled outlines matching the town map and the uncle's overhead render. Avoid photorealistic portrait detail; readable painted game sprite.
Composition: one centered full-body character, feet clearly visible from above and aligned to a natural grounded baseline. Similar near-square overall framing to reference 2 rather than a tall portrait crop; generous clean transparent margin all around. Genuine transparent alpha background.
Avoid: frontal eye-level portrait, looking upward, side-view/isometric bridge pose, duplicated body, multiple views, animation sheet, cropped feet, childlike or elderly proportions, broad stocky body, facial over-detail, strong halo, checkerboard baked in, background, floor, cast shadow, text, labels, UI, frame, watermark, logo, sect insignia, weapon, sword, flag, carriage, bag, jewelry, hat, extra people.
Status: one ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL candidate only; NOT_OWNER_APPROVED, NOT_FINAL_ART, NOT_RUNTIME_CONSUMED, NOT_RELEASE_AUTHORIZED.

## 输出检查

- 文件：apps/rpg-godot/local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-overhead-stand-B-ART-PROVISIONAL.png
- SHA-256：97558EC937EE2F54481F8CD1CDDEA99313D6D763E508524EEA29D639EA873428；原始和工作树文件相同。
- 像素：1266×1243，32-bit RGBA；alpha 四角均为 0。只读扫描得到 alpha≥128 可见框 (425,85)–(918,1180)，可见尺寸约 494×1096 px。画布边距仍需按目标显示尺寸审视。
- 目视：相机已由平视改为明显高位三分之四视角；深蓝灰服装延续 A，轮廓相较三叔 B 更瘦。当前身体前倾、双脚前后错开，姿态可能读作行进/警戒，而非中性站立。此项不标通过，交由消费者判断是否可用于本地图交互静帧。
- 未创建 SpriteFrames 或 Godot 资源，未接入运行时，未验证地图小尺寸可读性、脚底 pivot、遮挡/排序或动画。
- 王护法候选 A 仍保留为未消费的平视立绘；本文件不自动替代 A。

## 权限与用途

仅供私有 INTERNAL_DEBUG_TRIAL 候选评估；不构成原著改编/公开发行许可、正式角色外观批准、角色时点外推或发行授权。
