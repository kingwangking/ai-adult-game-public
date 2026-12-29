# 韩立 CH0001 背向行走候选 A：Godot 30px 检查

状态：`ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL / NOT_OWNER_APPROVED`。这是研发期候选与孤立检查，不是正常关卡素材验收、发行授权或最终视觉选择。

## 来源与原图

- 来源：本会话内置 imagegen 输出；没有外部素材或商业游戏原图输入。
- 生成提示依据：仅生成同一位 CH0001 十岁韩立的背向 2×2 四帧行走循环候选；四帧保持同视角、大小和足底锚点，左右脚交替并轻微改变重心；不增添配饰或改变年龄；透明背景，无文字、边框和地面。此候选按 Owner 要求用于检查动画，不应推及其它章节年龄或方向。
- 原始输出：1024×1536 PNG，SHA-256 `289B5106C2C7F5B66ADDF21C6C00D03D17A5D081604F2CFE3DDEBCFB8811E574`。
- 仓库内源图：[原始候选 PNG](../../../../../apps/rpg-godot/local/art_trials/20261029-hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.png)，文件逐字节复制，未重绘、裁剪或修改；复制后 SHA-256 相同。Godot 导入配置为忽略文件，不属于图像像素编辑。

## AtlasTexture 资源

- Godot 资源：[SpriteFrames 候选](../../../../../apps/rpg-godot/resources/art_trials/hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.tres)，SHA-256 `97BCC931AADF77FCC23FDD2E04C7B22958BA00CD4D20BEE7BE2558DEDBF1FAE4`。
- 原图四格 512×768；共同逻辑帧画布为 318×699 像素。区域 bbox 依据每格 alpha≥128 像素，`margin.position` 对齐左右扩展并补足上下高度。图片源未修改。

| 帧 | Atlas 区域 `Rect2(x,y,w,h)` | Margin `Rect2(x,y,w,h)` |
|---|---|---|
| f0 | `(134,44,297,699)` | `(10,0,21,0)` |
| f1 | `(579,43,302,679)` | `(8,20,16,20)` |
| f2 | `(140,779,318,681)` | `(0,18,0,18)` |
| f3 | `(571,779,314,671)` | `(2,28,4,28)` |

足底统一锚点位于共同逻辑画布底边中点。预览缩放为 `30 / 699`，使可见高度约 30 个 Godot 逻辑像素。逐帧小幅位置差可由 Atlas margin 校正；身体轮廓、姿态和动作差异不应通过位置偏移掩盖。

## 可复现预览及检查结果

- 独立场景：[预览 scene](../../../../../apps/rpg-godot/tests/art_trials/hanli_age10_walk_back_30px_preview.tscn) 与 [脚本](../../../../../apps/rpg-godot/tests/art_trials/hanli_age10_walk_back_30px_preview.gd)。它展示四帧静态对照和原生 `AnimatedSprite2D` 循环，不写截图、不修改普通游戏关卡。用 Godot 4.7.2 打开项目 `apps/rpg-godot` 并运行该 scene 即可复现。
- 实际 Godot GUI 画面：[30px 预览截图](20261029-hanli-age10-walk-30px-godot-preview-ART-PROVISIONAL.png)，SHA-256 `4062EA147ED8B8470CA9D02856B9217E853190B65C267E71A933E2CCA4108396`。
- 实际循环帧接触表：[4 帧运行截图](20261029-hanli-age10-walk-30px-runtime-frame-contact-sheet-ART-PROVISIONAL.png)，SHA-256 `DECB7BE7858A1F24283532EB832CB325F0EC37EA6005FF46BEBFEC56747C2239`。Godot 运行日志观察到 f0、f1、f2、f3 循环三次，共 12 次帧变化，截图错误数 0，进程退出码 0。
- 透明边缘对照：[白/灰/绿底诊断图](20261029-hanli-age10-walk-alpha-background-check-ART-PROVISIONAL.png)，SHA-256 `0C861EAC464B3BBBA732EBDCAAA67C51C8A8EC6D9FDF89A7D6E77058B12EF793`。目视未见棕色矩形底色或明显光晕；此结果只针对该导出图及这些底色。

## 结论与限制

小尺寸检查中共同画布与足底线可用，30px 显示未见明显拉伸；三色底合成未发现显著棕色污染。帧序的步态质量仍有限：f1 与 f3 接近重复的过渡姿态，f0 与 f2 更像两种相反步态姿势。6 FPS 循环可以播放，但不能据此称为自然、成熟或完整动画。它只有背向静态/行走候选，不含下、左、右方向，也没有在普通 Level、移动碰撞或真实玩家流程中验证。

保留内部候选以供集成者比对；正常运行时消费、最终艺术批准、素材发行权利和动画质量结论均未获批准。
