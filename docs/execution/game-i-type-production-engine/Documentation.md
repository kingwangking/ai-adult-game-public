# RPG 类型级生产引擎完善 — Documentation / Evidence

- Status：`Complete`。文档包：`EXECUTED`。
- [Spec 0.3](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md)。
- 更新：2026-11-04；Owner已明确授权从M0持续实施、验证修复直到类型级能力验收。

## 1. Execution State

| 字段 | 实际状态 |
|---|---|
| 活动阶段 | M0–M7完成 / TYPE_PRODUCTION_READY；证据根 D:/Dev/Repos/_verification/type-production-20261104 |
| 上次通过的实施阶段 | M0–M7通过；D01–D06闭环 |
| 文档前置基线 | acf9f167ab0a23d4bfdd3f666c1ddf1b092bd48b |
| 程序基线 | e857744d6d0a741e88af11acbb3ff05afd5a8b69 |
| 分支/PR | codex/gv001-program-ready-20261103 / #161，编写时Open/Draft |
| 工作树 | D:/Dev/Repos/_campaign-worktrees/ai-game/gv001-program-ready |
| 当前实施阻断 | Owner已接受固定容量修订，重新核验PASS；独立交接、工具Review及最终文档收敛通过，无剩余实施阻断 |
| 保护范围 | 原脏scripts/r2r/capture-game-window.ps1不提交；Owner main/旧工作树/受保护进程不操作 |

个人库规范固定为Spec §0的 `d313f7825f2e785ed2fa33a9773ebe76e0ba39a8`。只加载execution-model、protocol、四模板、平台承载与相关环境索引，没有将整个知识库变成任务前置。

## 2. 历史：实施前文档准备事实（不代表当前状态）

- 已读取Plan/Implement/Documentation模板，按各自职责填写；未用空文件冒充完整执行包。
- 核对了现有作者工具、回归器/聚焦Case、完整出包入口参数，以及地图profile、练习消费者、两场score和Dialogue Manager现状。
- 只读环境检查：Godot console实际输出 `4.7.2.stable.official.ed1daf0bf`；Opening旧素材、legacy素材和导出模板根存在；ffmpeg/ffprobe定位于本机FFmpeg目录。未进行素材Hash全检、导入、运行回归或出包。
- 选定B1=A/B独立地图表现，B2=CH6–9原练习+隔离第二消费者，B3=assessment/first-layer演出组合及技术跨地图接入。均为计划，不新增正式剧情批准。
- 本次新增Plan、Implement、Documentation并更新Spec/导航的状态衔接；运行时代码未修改。

## 3. Milestone Evidence

| 阶段 | Changes / Verification / Result | 下一证据 |
|---|---|---|
| M0 | PASS：Opening 23/0、接入演练PASS、正常跨进程Save PASS，三轮headless+三轮Windows性能采样完成 | 源码/输入Hash、现有回归、旧档样本、3次性能原始数据及上界 |
| M1 | PASS：最终批次预检21/0，关联图/候选路由/聚合拒绝/合法环通过 | m6-package-06 |
| M2 | PASS：地图12/0；final-gui-b1双向Transfer及正常Save/fresh Continue通过 | 同源包与原生记录 |
| M3 | PASS：原练习与第二消费者，真实Host13/0、练习15/0通过 | 同源包与final-gui-b2 |
| M4 | PASS：Stage22/0、text8/0、原生声画/视频及输入暂停恢复通过 | final-native-media及final-gui-b2 |
| M5 | 实现/定向验证通过：upgrade26/0、六种独立进程变化、CLI/dock有限实操及流水线接入 | editor-error-final已补错误条目→资源跳转→修复重验 |
| M6 | PASS：cdf包/原生闭环、三批独立消费及Owner批准容量门槛通过 | 原M0与原FAIL历史保留 |
| M7 | PASS：独立终审无剩余阻断，四文档/代码/证据/生产入口收敛 | final-review-conclusion.md |

执行后逐阶段补：确切源码/输入、改动消费者、运行命令、结果/退出码、证据目录、失败原因/修复、剩余缺口、下一阶段。命令或产物发生变化必须注明，不覆盖失败记录。

历史参考仅见[前包Documentation](../game-i-content-production/Documentation.md)：run08的15/0+reader3/0、identity27/0、exploration391/0等各自有范围，不自动继承成本包需求PASS。旧技术包更不包含本包尚未实现能力。

## 4. Material Decisions / Deviations

| 决策 | 原因/约束 | 状态 |
|---|---|---|
| 扩展既有工具与Godot原生承载，不引入新平台 | 个人库reuse/平台承载规范；原工程已有可用基础 | Implemented |
| 维持现有1024×576世界合同，先解耦表现/实体 | R03不要求无限地图；不擅改全局空间/视口 | Implemented |
| B2用已批准练习而非新增战斗/奖励 | 避免用生产工具建设改变少年篇产品规则 | Implemented |
| CI可选，本地重复自动化是默认交付承载 | Spec0.2纠偏；保留完整验证而不强制平台 | Implemented |
| 首轮只准备文档包 | 上一轮指令的历史状态；本轮已明确授权并开始实施 | Observed |

实施偏差及失败修复见本文件后续记录。后续必须在这里写明证据、选择、影响需求及重验范围；需求改变另改Spec，不在本表偷偷改目标。

## 5. Verification Summary

| 类别 | 本轮状态 | 证据边界 |
|---|---|---|
| Build / 导出 | PASS | cdf All88/0、正常Save、三批预检、生产profile排除、导出及包内27/0 |
| Tests / Runtime / GUI | 技术范围PASS | 同cdf包B1/B2原生输入/暂停/保存重启闭环；媒体原生用例通过，非人工听感验收 |
| Architecture / Dependency | REVIEWED | 独立cdf复核无新增源码问题；成熟参考复核记录在独立操作者报告 |
| Docs / Links | PASS（作者侧静态检查） | 四文件28个本地链接有效；9段PowerShell代码经AST解析无语法错误；5个现有脚本的引用参数与实际ParamBlock匹配；git diff --check通过 |
| Security / Secrets | 文档范围检查 | 只记录路径/版本，不读取凭据；未披露素材字节、未安装服务 |
| Reference Gate | REVIEWED | 独立源码/成熟参考复核无新增阻断；有限Godot组合，不声称通用DSL或AAA编辑器 |

最初的文档准备检查只证明语法与参数合同；后续C3新增Case、C4批次action、B1–B3清单和编辑dock已实施，实际运行结果以下方日期/源码记录为准。R01–R12、V01–V11及D01–D06均保留；尚未通过的最终验收项不由准备检查替代。

## 6. Convergence Result

| Spec Done | 当前结果 | 完成所需证据 |
|---|---|---|
| D01 R01–R12全部实现 | PASS | 下方追踪矩阵及Spec0.3明确容量修订；有限类型范围 |
| D02 三批次与零核心重复接入 | PASS（技术批次） | cdf独立制作19份内容文件，143核心脚本Hash全部相同；数据登记及测试适配单列 |
| D03 故障及兼容矩阵 | PASS（已定义技术范围） | 下方V01–V11追踪；原始旧档/失败记录保留；性能预算另列D05 |
| D04 独立制作/可复现交付 | AGENT_HANDOFF_VERIFIED | cdf独立三批消费、同源出包、editor-final及editor-error-final；人类效率/异机未测 |
| D05 实机/性能/回归 | PASS（Spec0.3批准预算） | owner-approved-capacity-result.json；原M0门槛超标记录保留 |
| D06 独立Review/文档一致 | PASS | 独立终审无剩余阻断；工具P2复验关闭，四文档同步Spec0.3与实际证据 |

**D01–D06闭环：TYPE_PRODUCTION_READY（本Spec定义的有限类型生产能力）。** Owner已明确批准固定容量增量；不是将原始超标记录改为通过。独立交接仅AGENT_HANDOFF_VERIFIED，不代表人类制作效率或正式艺术验收。

## 7. Independent Review

- Reviewer/context：已有独立verification_pipeline上下文；历轮审查至cdf22425及5d31a18c测试门禁，新增P2已修复复验；最终文档复核单列。
- Findings/repairs/re-verification：首轮2P1/4P2及修复详见下文；review-fixes-03与后续定向回归通过，Reviewer已复核修复，代码及测试门禁无剩余阻断。
- Final result：CODE_REVIEW_NO_NEW_FINDINGS_cdf22425；最终包/原生流程/已批准性能预算已通过，终审结论见本节收尾记录。独立操作者同时按冻结模板/文档尝试制作；不以作者自查代替独立Review，不把Agent实操当成人类易用性验收。

## 8. Unknowns / Handoff

1. M0重新确认main/PR/输入，冻结旧档、性能实测上界与当前环境。路径存在不保证成员完整；已定上界计算规则见Plan，不允许实现后调宽掩盖退化。
2. 编辑器有限工作台已验证；没有增加新依赖。人工制作易用性、异机操作和正式新艺术批次仍是独立产品出口。
3. 独立Review与制作移交已覆盖cdf运行源码及测试门禁；三批143核心Hash相同。Agent验证不能冒充人类制作易用性。
4. 不可比较的历史耗时不能计算效率提升；三批次覆盖不是三组可比性能/人工成本对照。
5. 若#161已合并，按main包含关系建立后续独立分支承接；不重开历史PR、不动Owner main。
6. 本轮实施/审查完成；通过Draft PR交付，未合并/发布。下一实际消费是接入上游批准的编排/艺术并验证受影响内容。cdf全套包/原生/18轮性能已完成，不无故重复。保护既有脏捕图脚本和旧进程；证据与包留在隔离目录。

## 2026-11-04 M0启动

已核对#161 Open/Draft、main 31c3b130为HEAD祖先，工作树540274db仅原捕图脚本脏。两工具SelfTest PASS；Opening、rehearsal、正常跨进程Save在独立证据子目录运行。未操作旧进程。此前NOT_STARTED表格为启动前状态，结果完成后逐项更新。

## M0完成与M1首轮证据（2026-11-04）

- 源码540274db；origin/main 31c3b130是当前HEAD祖先；#161仍Open/Draft。证据根下各回执保存输入/退出码。
- `m0-opening/summary.txt`：23/0；`m0-rehearsal`：完整接入PASS且核心修改0；`m0-normal-save`：正常写入/新进程读取PASS。
- `m0-saves/writer.tres`为中断cue旧档，SHA256 926EA2E59B74FA294515F628F6E95191456C222A9B633F49F47B67DB6A47BC6C；reader.tres为完成后只读回放旧档，SHA256 E53B7F16CFCBF681C8685717EE753D8DE8DE19CD5FD477AD24085952D00E8880。世界存档保存在m0-normal-save独立profile。
- 性能复用现有bound soak，唯一基线补丁为可选原始数组输出；metrics.json记录补丁Hash。每轮20循环、64帧采样，nearest-rank ceil(.95*N)。headless三轮最大frame P95=134328us、process P95=164600us、峰值52963216bytes；Windows三轮最大frame P95=135987us、process P95=208433us、峰值58782837bytes。分别比较，不把headless当GPU性能。每轮生命周期断言通过，精确已有退出诊断单列。
- `m1-preflight-01`：隔离冷导入及新增runner PASS，14/0；覆盖合法地图环、聚合缺依赖/重复ID/arrival、跨图事件拒绝、修复收敛及只读Hash。尚未代表M1全部完成。
- 发现run-normal-save-process会导入传入工程。本轮产生的project.godot/三份translation自动变化已存source-import-side-effects并恢复；以后传入隔离工程。原脏捕图脚本与旧进程未操作。
## M1–M5候选实现与已运行验证

- 实现候选：批次Resource与有界依赖/反向引用图；只读静态Scene检查；地图可选表现Scene；有限练习参数/会话及第二技术消费者；局部SubViewport演出构图/角色/Camera/动画绑定；稳定文本ID及源摘要约束的翻译/配音；内容快照比较和显式地图迁移副本；复用CLI的EditorPlugin入口；既有program-ready的三批次回执归档。
- `m2-map-01`：冷导入、原内容地图identity、批次预检及两种地图表达4项PASS。`m3-opening-01`：完整Opening加新用例26/0，原CH6–9练习仍通过。
- `m4-stage-01`：新增构图/文本及路由、binding通过；旧score测试仍假设视觉受旧枚举限制，1项失败。修复测试后保留“无composition时拒绝未知枚举”的断言，并增加“有composition时接受独立表达”断言。
- `m5-upgrade-01`：5项PASS；score、stage10/0、text6/0、upgrade21/0。真实M0旧cue恢复、已完成只读回放、地图迁移副本/原档Hash/拒绝覆盖有证据。差异比较的cue/Stage/edition样本为合同级，不把它们写成全部跨进程实机通过。
- `m5-cli-b1`：现有Invoke-ContentAuthor的validate-batch通过，聚合/依赖回执保存在result.json。
- 原normal-save导入另外生成68个.uid；按04:12–04:13时间与原clean清单核对后移动到source-import-side-effects/uids留档，不提交工具副作用。
- 当前尚需：最终源码冻结后的三批次制作/独立操作、插件实机、完整All与包内回归、性能非退化复核、独立Review。不得据上述候选宣称D01–D06已全部通过。
## 独立Review与M6修复（首轮候选a9b078f）

独立Reviewer仅审查源码与四文档，不运行Godot。发现：P1候选路由表未被预检采用、P1同ID Stage内容变化误报兼容；P2迁移未同步last_map_id、构图绑定静默失效、插件卸载不收尾预览、文档状态互相矛盾。现已逐项修复：批次显式候选合同（不安装Host）、Stage/脚本指纹、保存身份更新、静态角色/镜头/动画检查、取消文件驱动的子进程树收尾、四文档状态重整。需最终HEAD再复核，不自称Review关闭。

- review-fixes-01：类型推断编译失败；显式标注NPSPresentationRoute修复。
- review-fixes-02：SceneState的`./Node`与NodePath比较差异导致有效角色误拒绝；规范化前缀修复。
- review-fixes-03：六项全部PASS，含候选路由不登记Host、重复路由、Stage内容改变、地图身份和无效构图绑定；原失败目录保留。
- m6-package-01：冻结a9b078f，原相关回归通过，但新type-production writer/reader发生类型推断错误。核对本轮子进程路径/启动时间后停止两个无进展进程，使失败回执落盘；未动旧受保护进程。该包流程FAIL，不是交付包。
- m6-editor：computer-use捕获连续超时，使用既有捕图逻辑的任务目录副本和严格PID/窗口身份核验留证。发现PowerShell -File数组传参失败；包装脚本增加Action/Source后，真实面板校验生成exit=0/ok=true回执，并启动独立Save的地图预览。GUI还暴露背景替换后交互标记消失，已将标记挂到通用地图消费者，待最终实机复验。
- process-capture原自检4/0；preview-cancel-test验证取消会停止本轮子进程树且不会记为PASS/timeout。
- m6-metrics-headless-01与native-01用于初步性能对比。候选P95低于M0上界；headless峰值约53.79MB高于原52.96MB。原内存门禁尚未通过；继续成对复测、归因，不以节点回收通过替代容量预算判定。

## 后续补证：6edf6eac → 5ba86eb

- m6-journey-02：真实B1移动/E/Transfer/Save writer 6/0，新进程reader 5/0；只读Canon断言通过。
- final-contracts-01：冷导入及预检、构图、文本、升级5项PASS。production-gaps-02再补普通Scene冒充Stage拒绝和嵌入练习profile校验；真实第二练习通过Host 11/0。
- authored-consumer-01：声明式practice-world的world_path绑定、旧档和Stage重排4项PASS；practice-input-01验证练习输入接管/恢复，3项PASS。
- upgrade-variants-01：六个分别启动的进程使用M0旧档副本验证material/cue/stage/edition/unknown/missing。后续将Stage样本改成真正增加前置Stage并使用新edition_id，authored-consumer-01通过；旧档原始Hash不变，完成回放不改副本字节。
- production-profile-01：Windows Production Review导出ZIP 873成员，技术样本/工具/tests/编辑插件匹配数0，正常主场景启动exit0且无异常诊断。来源为upgrade-variants-01隔离副本加新export_presets；不是最终发布包。导出配置和可重复验证脚本在5ba86eb。
- m6-package-02冻结6edf6eac；m6-package-03冻结5ba86eb。当前均在运行，不能提前记PASS。第二轮全包的理由是期间补入声明式消费者、输入生命周期与六个升级用例；同源最终结果以03为准。

## M6 导出包、独立制作与实机修复

- `m6-package-02`（6edf）与`m6-package-03`（5ba）：All分别82/0、88/0，normal Save及导出通过，但包内CH6–9失败。根因是Godot导出的AnimationMixer将library保存为`libraries/<name>`而非源码SceneState的`libraries`字典；c7静态读取兼容两者，不削弱动画检查。
- `m6-package-04`冻结c7cbd23998a7a397ff44941d56b1971720bfd551：完整流水线返回`TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED`，包含All、normal Save、三批次预检、生产profile排除、Windows Debug导出及包内回归。GUI修复尚未包含，不能作为最终源码验收。
- 独立操作者在5ba归档副本完成B1 writer6/reader5、B2真实Host13/0；B3原路由被正确拒绝，内容修正后journey15/reader3、跨图writer6/reader5。143个核心GDScript Hash无变化。完整来源、成本和修复记录见证据根`independent-operator-01/operator-summary.md`。c7只读Review无新P1，指出clone缺路由参数；本轮新增成对route_scene/route_marker及整批预检，待最终演练关闭。
- 实机发现：旧Sprite图集裁剪尺寸错误、角色被局部视口下边缘裁掉、练习结束按钮超出窗口；已按现有图集帧尺寸修正。Enter被Stage与焦点按钮双重消费导致跳句，结束Stage的同一次按键可能再次请求演出；修复按钮输入归属及松键后重启保护。练习开始后释放本地按钮焦点，让Space进入练习。
- `keyboard-final-source-01`首次Space测试复用同一缓冲InputEvent，触发Godot警告并失败；独立press/release事件并flush后`keyboard-final-source-02`通过（练习15/0）。Stage按下/松开一次只推进一句的包内测试`keyboard-scene-repair-02`20/0且stderr为空。此处定向验证不是最终整包GUI证据。
- 初步性能仍有固定内存增量，D05尚未通过；需空闲条件下成对复测并归因，不将旧门槛调宽后冒称通过。
- `final-rehearsal-01`冻结5a0fbc07：10个制作/预检步骤、journey和fresh reader通过，143核心脚本Hash零变化，路由制作P2关闭。独立5a Review无新增P1/P2；GUI焦点恢复松键的实测需单列。
- `gui-final-source`的5a运行代码导出ZIP实机：Space两次合拍2/2；Enter一次从“张铁的结果”到“韩立再试”；暂停/恢复后逐句结束返回练习World，没有同键自动重播；Right/Down后角色实际移动；设置高对比/减少镜头运动；正常Save、进程退出与新进程Continue恢复位置及设置。初次复制profile嵌套导致无存档标题，修正隔离输入后重启，未改Owner存档。复查stderr发现镜头完成后resume调用失效Tween，不能把该次GUI认定完全PASS。新增Tween.is_valid检查与等待镜头完成后暂停/恢复用例，`settled-camera-01`22/0通过；仍待最终包原生复验。

## 最终冻结 cdf22425 的收敛记录（仍在验收）

- 程序源码：cdf22425b863e6ffa13c43df2b48a138db93d25c，已推送Draft #161；后续文档变化不改变运行源码。最新独立源码Review无新增P1/P2；成熟参考取舍已复核，不把有限机制误称任意DSL或完整通用编辑器。
- `m6-package-06/regressions/summary.txt`：All 88项PASS/0FAIL（含冷导入）。新增预检21/0、升级26/0、Stage22/0、练习15/0、文本8/0、真实Host13/0、地图12/0；六种升级变化的独立进程用例通过。最终包/性能/GUI结果仍以相应完成回执为准。
- `editor-final`：使用与cdf相同运行/插件源码的隔离导入工程，实际点击Validate显示PASS/0 errors/0 warnings，Open resource在Inspector展示b1资源，Preview打开独立地图，Stop preview回执Cancelled=true/TimedOut=false且预览PID退出。关闭本轮编辑器；仅出现精确既有2 ObjectDB/1 resource退出诊断。该证据证明有限工作台操作；错误列表激活跳转及修复重验后由editor-error-final补证。未验证自动滚到嵌套字段或人类制作易用性。
- `gui-final-source`来自5a运行代码，前述闭环保留但不能掩盖已发现的Tween错误；不得移用为cdf的最终GUI PASS。`settled-camera-01`是cdf修复的工作树快照定向测试，整套cdf结果见m6-package-06。

### 最终包与原生验证

`m6-package-06`：cdf22425技术流水线PASS；All 88/0、normal Save、三批次预检、生产profile排除、Windows导出、包内27项复验通过。ZIP SHA256为`64EDA0241A6A6C95980A6B23789499DEC03D36CE5149143D6D29128417F0D67F`，66,114,063 bytes。包的自动回执仍正确保留GUI_NOT_VERIFIED；以下实机证据另行关联，不篡改原回执。

- `final-gui-b1`：同一解压EXE、隔离技术Save；Continue→实际移动/E消息→B到A→A回B→正常Save→真实进程退出→fresh Continue，位置/地图恢复；存档前后SHA均为`6E9EA29148030F111BD9FEA9779F64DF3E7209FEF993C69AE447518D9C6FDE29`。两个进程stderr为空。
- `final-gui-b2`：同包练习世界；Space合拍、一次Enter一句、镜头停止后暂停/恢复、末句Enter按住1.2s后返回且不重播、移动、设置高对比/减少运动、Save→退出→fresh Continue。存档前后SHA均为`0EF61245FED4D5E9E525177F8177651336D538E5A606B9DFD8677F60AAFBCE23`；位置/设置保留，两个进程stderr为空。技术前置Save来自已记录的测试，不是无seed主线试玩。
- `final-native-media`：同包以Windows原生显示运行type-stage22/0、旧开篇声画77/0、video26/0；前两项stderr为空。video日志仅含与包内同用例相同的两条故意损坏`gv001-corrupt-*.ogv`“has no video stream”和相应codec EOF，不能把这种负例应用为其他case的错误豁免。此处验证程序播放/暂停/清理及窗口渲染，不声称人工听感或最终艺术质量验收。
- 窗口操作复用现有有界按键/捕图流程，均核对本轮PID/路径/启动时间/HWND；本轮GUI进程已正常关闭，旧受保护进程未动。

### 成对性能与原预算超标记录（Owner决定前）

`final-pair03-{headless,native}-{baseline,candidate,ablation}`每组3次、每次20循环、64样本，nearest-rank P95；同机/同引擎/同旧资产。静态内存是Godot MEMORY_STATIC，不能当作进程RSS或显存。

| 模式/源码 | frame P95最大us | process P95最大us | 静态内存峰值bytes |
|---|---:|---:|---:|
| headless 基线 | 98,234 | 131,142 | 52,965,712 |
| headless cdf候选 | 108,858 | 141,214 | 53,809,736 |
| headless 去组合Scene诊断 | 91,239 | 121,556 | 53,138,904 |
| Windows 基线 | 103,624 | 122,091 | 58,783,821 |
| Windows cdf候选 | 101,224 | 114,836 | 59,037,149 |
| Windows 去组合Scene诊断 | 96,869 | 117,208 | 58,949,413 |

所有18轮20循环成功，最终nodes=9/audio=0。候选峰值在同模式三轮相同；未观察到未返回节点/音轨，不能外推无限运行无泄漏。候选时间指标在原M0上界内，但静态内存比同仪器基线增加844,024bytes（headless）/253,328bytes（Windows）。只移除两个composition Scene引用、保留候选程序与文本绑定的隔离诊断分别减少670,832/87,736bytes；这支持新增Scene/旧纹理容量解释，剩余量未逐对象分配归因，不伪称完整归因。

首次两次成对尝试在**旧基线**退出偶发4 ObjectDB/1resource，循环本身20/0；失败保留在final-pair-headless-baseline及final-pair02-headless-baseline。verbose复查3次只有已知state.gd相关2/1。最终对三份隔离副本统一在所有采样/结果打印后等待0.2s才退出，不改采样窗口、阈值或错误过滤；共享runner SHA为`326BD4A9243930AB2F41F01781E686D052FE44DA092692BDEBCAB8B13D1554DD`，原M0采样Hash与上界保留。原始源码树在measurement-drain之前未修改。该等待仅用于sample_metrics=true，不改变游戏或普通All行为。

**原M0内存门槛FAIL，历史事实保留。** 当时提出原上界headless +1MiB、Windows +0.5MiB，时间/生命周期不变；等待期间未修改门槛。Owner随后明确同意，见下方决策，不以较高测量覆盖原基线。

### 验证入口错误门禁加固

最终日志检查发现旧通用runner主要拦parser错误；本轮type-*新增严格运行时ERROR检查，共用content-process-evidence。只接受精确已有2 ObjectDB/1resource配对，成功marker不能盖过Tween等ERROR。两入口SelfTest覆盖成功marker+ERROR拒绝、裸resource ERROR拒绝、基线+额外ERROR拒绝；`strict-runtime-recheck.json`对cdf不可变源/包22份type日志重判全通过，并实际拒绝旧GUI Tween错误。`strict-runtime-final-01`重新冷导入及Stage/练习3项通过。

旧Retained负例策略没有被泛化修改。`legacy-host-diagnostic-baseline`单独在540旧程序复现frm-story-host退出22 ObjectDB/19resources，与cdf该旧用例一致；只作为该用例的既有技术债，不扩展为新类型用例或生命周期采样的豁免。

### 最终需求与故障矩阵追踪

以下证据目录相对本轮证据根，最终门禁程序来源为cdf22425。历史失败保留，不代替最终成功。

| 需求/矩阵 | 实际证据 | 状态/边界 |
|---|---|---|
| R01–R02、R09 / V01、V08 | m6-package-06：preflight21/0，author/rehearsal拒绝覆盖和故障回执 | PASS：候选不安装Host，聚合依赖/路由/类型错误 |
| R03 / V02 | 同包map12/0、final-gui-b1，独立B1 writer/reader | PASS：声明空间及双向Transfer/保存 |
| R04 / V03 | 同包真实Host13/0、练习15/0、final-gui-b2 | PASS：有限机制，Host拥有前置/结算 |
| R05 / V04 | 同包Stage22/0及既有生命周期回归、final-native-media | PASS：暂停/恢复/取消/清理；损坏视频按用例留证 |
| R06 / V05–V08 | 同包upgrade26/0及material/cue/stage/edition/unknown/missing独立进程 | PASS：旧档副本与原Hash保留，未知映射拒绝 |
| R08 / V09 | 同包text8/0及Stage，两语言/有无配音/过期摘要 | PASS：字幕语言与voice_locale分别处理 |
| R07、R10、R12 / V10 | final-rehearsal-01、independent-operator-final、editor-final、m6-package-06 | AGENT_HANDOFF_VERIFIED；编辑器已实测校验/打开/预览/取消及错误跳转修复 |
| R11 / V11 | final-gui-b1/b2、final-pair03-summary.json、严格运行错误门禁 | 输入/清理/时间PASS；原内存上界超标，Spec0.3批准容量上界PASS |

runtime-error-injection/regressions在隔离runner成功marker后故意push_error，Godot仍exit0。实际回归入口将该case判FAIL，外层记录EXPECTED_REJECTION；未将故障注入加入源码或最终包。此证据补足错误门禁的真实负例，不仅是字符串自测。

### 最终独立交接及编辑器补证

独立操作者在cdf归档副本制作19份Scene/Resource，B1/B2/B3批次预检全部通过。B1 writer6/reader5；B2真实Host13/0；B3显式technical和replacement分别writer17/reader3，验证选中edition、实际Stage纹理/字幕、Journal/保存。143个核心脚本Hash全部保持。报告：independent-operator-final/operator-summary.md；所有失败/Hash/工具等待见同目录回执。

三次制作脚本失败分别为CRLF匹配、误认模板地图ID、报告辅助函数缺失；保留失败树。B2首次11/2是隔离测试错误替换整个route registry，恢复原表后用已有route-add加入候选，复验13/0。B2仅为验证复制runner改World路径，B3验证fixture改ID/路径并增加edition断言；这些是测试适配，不是内容制作必须修改核心。自动文件处理0.674s、shell1.9s不是人工制作时间；人工操作时间UNKNOWN。结果仅AGENT_HANDOFF_VERIFIED，不声称异机或人类易用性验证。

editor-error-final在隔离工程故意将map-a目的marker改为不存在：真实面板Validate显示arrival_marker_mismatch/FAILED；选中错误条目并Enter后Inspector显示map-a.tscn。恢复原Resource后同面板重验PASS/0 errors/0 warnings，前后JSON回执和截图留存；操作只改变验证副本，原生产代码无变化。本轮编辑器70080已核对路径/开始时间并正常关闭。跳转对象是报错Scene资源，字段来自诊断；不声称自动滚动到Inspector嵌套字段。

独立复核发现新增门禁仍会放过额外ObjectDB泄漏WARNING（P2）。现type-*只允许无退出警告或严格单条既有2 ObjectDB/1resource配对；额外/独立警告拒绝，两个入口SelfTest通过，Reviewer复验关闭P2。strict-runtime-shutdown-recheck.json记录对22份最终cdf不可变日志重新校验Hash并按新规则全通过。此改动仅测试门禁，未改变最终包运行程序。

### Owner容量决定与重新核验

2026-11-04 Owner明确回复“接受这项明确的固定容量预算（推荐）”。Spec0.3与Plan0.2记录仅本轮headless +1MiB、Windows +0.5MiB，原M0上界/样本与超标事实保留。owner-approved-capacity-result.json以原始候选数据核验：headless 53,809,736 ≤ 54,011,792 bytes；Windows 59,037,149 ≤ 59,307,125 bytes。frame/process P95仍在原上界内；18轮最终nodes9/audio0，无额外运行错误。D05按明确批准的预算PASS。未改变运行源码/输入，无需为了预算记录重复完整测量。

### 最终收敛结论

独立Reviewer核对cdf运行源码、5d31a18c测试门禁、三批独立消费者、包/GUI与Owner容量决定，确认无剩余实质阻断。终审报告：independent-operator-final/final-review-conclusion.md。D06状态同步后四文档闭环。5d31a18c相对cdf仅修改测试采样/错误门禁4个文件；其后为文档变化，运行脚本/Scene/Resource/插件均与cdf包一致。新增门禁通过SelfTest、真实故障注入与22份不可变日志重判；未用文档提交冒称重新出包。28本地链接、9段PowerShell示例和3个改动脚本AST及diff检查通过。
