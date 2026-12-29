# GCH-OPEN-01 B3 韩立攀绳背向静态姿态候选 A

**状态：** `ART_PROVISIONAL` · `INTERNAL_DEBUG_TRIAL` · `NOT_OWNER_APPROVED` · `STATIC_SINGLE_POSE` · `NOT_ANIMATION` · `NOT_RELEASE_AUTHORIZED`

**用途：** 为七玄门炼骨崖场景提供一张单帧角色姿态候选，供隔离内部调试预览和角色姿态评估。图像未接入 Godot 正常运行时，未做现场比例/碰撞对照、Owner 风格验收或动画验证。它不是正式角色定稿、帧序列、完整可玩角色资源，也不授予公开改编或发行权。

## 原著依据与边界

仅查阅本机 `D:\Dev\Repos\book-dissect\books\BOOK-FRM\02_chapters\CH0004.txt` 与 `CH0005.txt`，未将原文复制到项目仓库。

| 来源 | SHA-256 | 与姿态相关的可核事实（转述） |
|---|---|---|
| `02_chapters/CH0004.txt`，第 5、10–20、25–36 行 | `A41546459ABD60F3EF34DC60CEAD0A234423DE6C7679B561C23ED40AF565AC16` | 韩立与同龄孩童参加登山入门测试；先沿竹坡行进，再攀岩壁，途中手肘和膝部受伤并有一次失手，稳住后继续前进；抵达悬崖下的麻绳后抓绳结上攀，最后精疲力竭，无法继续独自向上。 |
| `02_chapters/CH0005.txt`，第 2–10 行 | `76CE2E21838083E0DAA543577E3D2B9C286F512A5129C93596328AB957867B15` | 韩立未能在正午前独自登顶，由跟随保护的师兄带到崖顶；他与张铁因表现被留下继续打基础。 |

CH4–5 对此时间点没有给出韩立的具体数字年龄；来源称他属于孩童，并描述他与同龄人比较。视觉上不标年龄数字，不把 CH0001 的精确年龄绑定迁移到此处，也不延伸为 CH0006–CH0009 的造型事实。

## 视觉设计推论

- 以已有 CH2–4 早期韩立静态三视图候选统一发式、肤色倾向、朴素旅行衣、浅色袖口、深色裤装、腿部缠布及鞋履。该三视图本身也是未批准的内部候选，不是原著服饰定稿。
- 单帧采用背向略俯视姿态：躯干前倾，一臂上伸、一臂弯曲，膝腿错位，表达持续向上攀行。具体手臂姿势是表现性推论，并非源文规定的某一瞬间复刻。
- 不绘制绳体，使角色双手可与场景已有的麻绳视觉重合，避免把绳画两遍。手部实际握点与游戏绳锚的对齐仍须在真实场景内评估。
- 未绘制伤口、血迹、门派制服、兵器或徽记；衣料细节继承的是参考候选的艺术选择，并非 CH4–5 已核实的逐件服饰清单。

## 输入参考

1. 外观参考：`apps/rpg-godot/local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png` — 1536×1024 RGBA，SHA-256 `7E0D8B62B35AE2B4DF2F9F85FB9D83A476068BAD5DF8D8E53B12D27939E215C0`。仅作为角色候选外观参考；不是已批准设计。
2. 风格参考：`docs/product/game-design/art/candidates/20261029-GCH-OPEN-01-B3-qixuan-climb-background-candidate-C-ART-PROVISIONAL.png` — 1672×941 RGB，SHA-256 `F8EE1C9E1CDC9166AEF9C6B1813BD2F6B62C179465C03CE2080F043274FA50B2`。仅参考场景的手绘质感与暖色调；不表示背景与角色已完成视觉整合。

## 生成与输出记录

使用内置 Codex `image_gen.imagegen` 生成并以同一工具完成透明背景编辑；未使用 CLI/API、脚本、裁剪、补边或像素后处理。

### 初次生成（废弃源，仅供过程追溯）

- 原始图：`C:\Users\LOCAL_USER\.codex\generated_images\01a186dd-def1-71b2-a50a-12b8811fd49c\exec-fc5586f8-1963-405c-bf71-6a4a26706fc5.png`
- 1024×1536，24-bit RGB，SHA-256 `EE290144D8839DEF8F2B5FFA6F023F26214FB1EDACB6966C645A2B28F729F601`。
- 因其棋盘格为可见背景而弃用，未复制到项目候选目录。

### 最终透明 PNG

- 原始生成输出：`C:\Users\LOCAL_USER\.codex\generated_images\01a186dd-def1-71b2-a50a-12b8811fd49c\exec-32c0b6bb-7351-4202-8904-52fe326d2a85.png`
- 项目副本：`20261029-GCH-OPEN-01-B3-hanli-climbing-rope-back-static-candidate-A-ART-PROVISIONAL.png`，1024×1536，PNG RGBA，1,455,911 bytes，SHA-256 `BB3C457C7CEE3CF5C78F7FA5DE2F9E7F8A0C062AC2D5BDADBE8DC7C110FAAB02`。项目副本与原始生成输出逐字节一致。
- 透明度检查：`Format32bppArgb`；1,244,675 像素 alpha=0；309,571 像素 alpha 为 128–254；其余为低 alpha 抗锯齿/边缘像素；无 alpha=255 像素。alpha≥128 的包围盒为 `(303,84)–(786,1422)`（含端点）。这是像素格式/采样证据，不等同于所有缩放倍率下的边缘质量验收。

### 最终编辑 prompt

> Use case: background-extraction. Asset type: transparent 2D game character sprite candidate. Edit image 1 only. Remove the visible gray-and-white checkerboard backdrop and replace it with a genuinely transparent alpha background. Preserve the single boy's exact climbing pose, silhouette, anatomy, clothing, hairstyle, colors, shading, linework, framing, scale, and full head-to-foot visibility. Change nothing on the character. Keep transparent space around the character. Do not add a rope, environment, floor, contact shadow, extra figures, labels, borders, or any new details. Output one isolated character on transparency.

### 初始构图 prompt

> Use case: stylized-concept. Asset type: one static top-down 2D game character sprite candidate for an internal debug prototype. Input image 1 is the appearance reference for the same early-youth Han Li design: preserve the dark tied-back hair, sun-browned skin, modest worn gray-brown travel clothes, light inner cuffs, dark trousers, ankle wraps, and simple shoes; do not copy its three-view sheet or dark background. Input image 2 is only a painterly lighting and texture reference for the environment; do not include or copy any scenery. Primary request: paint exactly one full-body back-facing child/young-adolescent boy in a believable climbing pose, consistent with the supplied Han Li candidate. Composition: isolated, centered, readable silhouette on a genuinely transparent background; slight high-angle / overhead three-quarter view suitable for placing over a top-down game map; torso leaning into the ascent, both arms raised and bent with hands close around an implied vertical rope just in front of the body, one knee lifted and the other foot braced lower, conveying effort and upward motion while remaining a single still pose. The rope itself must not appear, so it can align with an existing in-game rope without duplication. Style: refined hand-painted game illustration with restrained ink-edged contours and the same muted earth tones as image 1, simplified broad shapes that remain legible when displayed about 36–48 logical pixels tall. Keep modest non-sect travel clothing and the same stage appearance; no precise age label or age claim. Constraints: one character only, one pose only, complete head-to-foot figure with clean silhouette and natural hands/feet, alpha transparency, no cast shadow extending onto a floor. Avoid: background, checkerboard, ground, environment, rope, text, UI, watermark, insignia, sect uniform, weapon, blood, extra figures, multiple views, sprite sheet, frames, panel borders, photorealism, sexualization, adult body proportions.

The initial call's `transparent_background` option was left at its default (`false`); that checkerboard result was discarded. The edit call explicitly set `transparent_background: true`; the final PNG alpha channel was checked. No image-manipulation script was used.

## 未验证与许可

- 角色会否在 36–48 WU 的 Godot 场景尺寸下清晰辨认为抓绳攀爬，**尚未验证**；也没有验证贴图缩放后的轮廓、锚点、色彩与 Candidate C 背景的融合。
- 仅单帧；没有步行/攀爬循环、状态机或方向集，不可标记为动画完成。
- 仅供本项目私有内部调试候选，不进入默认运行时。Owner 美术批准、原著/改编权利及公开发布授权均未授予。
