# PLAY-01 — Documentation

Status: DELIVERED_FOR_REVIEW · 2026-11-05。本轮程序实现、作者验证与配置生产评估已交付[Draft PR #167](https://github.com/kingwangking/ai-adult-game/pull/167)，独立Review及Owner决定待办。冻结程序b45160d84928b58092436e00982782bce4232423的源码92/0、包内31/0及同包Windows Save重启通过。NPS与既有模板主要可配置；旧home美术来源仍有局部代码常量，不能宣称整个正式美术接入链近乎全配置。正式艺术/首次真人品质未验。

2026-11-04创建独立main-based工作树，基线dea9752a；Owner本轮授权程序旧资产并行实施及配置生产评估。未启动其他Agent或发送上游派工。WEB-DESIGN后续对齐已纳入[消费接口清单](../../architecture/narrative-performance-system/ProgramReadyIntegration.md#play-01-旧资产技术消费与上游输入清单)，不产生新Writer/Claim或DOT加工授权。

|阶段|现有承载|实际差距/生产分类|
|---|---|---|
|Title|start_screen.gd|直接swap home；N0入口首次K接线|
|N0/P0|NPSConductor display-only + StageScore/Composition|无实际内容消费者，需局部入口L与内容C1；不登记Host事件|
|W0/W1|frm_opening_home/map_space|真实移动、门E已有；可选柴不构成门禁；配置空间C0/1|
|O01|opening-family旧Stage；assessment/recovery scoreStage|旧11拍硬编码并跨月；本轮用六功能拍资源/四角色Scene技术消费C1/2|
|R0|Conductor/Bridge preserve_world|复用，验证输入与Host只提交一次|
|Save/Continue|SaveFileManager/Title|沿用，验证真实进程；旧档保护|

M0实施前评估：类型模块已具备多处可配置消费，但完整首次入场/旧家庭戏仍有脚本耦合，当时不能声明近乎全配置。实施后的判断见下文“配置式生产能力评估”。人工作业时间未测则UNKNOWN。

## M1实际接线与返工

发现现有Title已有start_level导出字段，因此撤掉初次添加的PLAY01代码分支，改用继承Title Scene配置start_level。新游戏入口不再需要共享Title修改；Continue仍读取原Save地点。N0新增局部入口脚本复用display-only Conductor，O01复用原scoreStage、四角色AnimationPlayer和受审World路由，原消费者保留。

flow-01被既有聚焦白名单阻断（未启动引擎）。新增三项有序用例，reader必须同调用包含skip writer；flow-02冷导入通过，normal超时。定位为N0在场景切换动画尚未完成时取得NPS暂停，导致加载淡入无法完成；局部入口等待既有加载完成交接（最终使用SceneManager的start_scene钩子）再开演，不修改SceneManager/Conductor。这是生命周期接线L，不是内容配置C。

## M2与诊断收敛

证据根 D:/Dev/Repos/_verification/play01-configurable-20261104。flow-02三个case超时保留。flow-03正常18/0但严格门禁拒绝3 ObjectDB/1 resource；skip18/0和reader4/0通过。后续最小诊断发现fresh skip同样3/1、旧Title→旧home的无N0路径也3/1（diagnostic-old-entry-clean）；额外对象为verbose RefCounted/refcount0，另两项为既有state.gd。仅0.2s drain、低动态、改按键、提前释放焦点均无效，未保留这些无效改动。diagnostic-preload-02在相同新目录、相同内容、真实输入下预加载入口/World资源后只有既有2/1。不能据此宣称已证明Godot底层具体bug。

采用显式依赖而非测试预热：Title新增可选PackedScene start_scene（旧start_level兼容），局部入口destination也为PackedScene；Scene显式引用让同一预检图/导出图能看到目标。flow-04冷导入+normal/skip/reader四项全通过，正常18/0、读档4/0。flow-05进一步加入入口缺序列/缺目的地/错Stage身份负例与真实批次预检、旧路由/score/binding/Stage回归，9项全部通过，严格门禁未放宽。

截至flow-05的引擎边界：Title可配置入口依赖需首次K（当时4行），批次预检需识别新入口的安全合同K；N0入口局部L；世界/Host/Save/Conductor当时未改。O01新人物、台词、六拍、动作/镜头、edition和世界路由全部C1/C2。程序默认入口改为继承Title Scene配置C0，旧Title/旧home仍可原路径消费。后续Title文案及Conductor媒体通道变更单列于下。

## M3资源替换与M4首次实屏

config-rehearsal从49259c20 Git归档创建独立副本，只改4份Resource/Scene：N0返回文案、家庭末拍按钮、technical edition的旧纸面媒体/edition ID、母亲节点及动画位置。155个scripts/scenes核心GDScript Hash无变化。validation首次因归档没有.git且未传SourceCommit失败；补明确SourceCommit后validation-02冷导入与normal/skip/reader四项全通过，生产代码未改。probe初次测试脚本变量推断失败；显式bool后probe-02实际Stage按钮=走回院落、media=paper-alternative、母亲x=380三项true。该额外probe是隔离测试，不是生产必改脚本。自动文件编辑耗时约0.30s，人工时间UNKNOWN，不宣称人类提效。

gui-source-01使用49259c20冻结源的已导入副本，真实新游戏→N0三段→W0通过，发现Title仍显示旧“采柴/红果”提示，与PLAY01不一致；新增向后兼容new_game_teaser导出字段、局部Title Scene配置文案并补实际控件消费断言。该修复属于首次K接口补齐，后续新文案C0即可。未视为美术通过。后台回归进程启动会抢焦点，有界键脚本主动拒绝/中止一次移动（760ms后释放），未绕过保护；关闭本轮GUI27736，等待最终包后补完整实机。

M4交接复核还发现预览工具只接受content/production路径，无法从同一dock预览本次正常Title/World/NPS场景。现扩大为这四个项目内Scene根，继续拒绝tests、绝对路径、路径穿越/反斜杠；用户目录隔离和取消所属进程树规则不变。不复制第二份预览程序，也不为每个新场景名加特例。此为工具适配，后续同范围内容不改工具。

config-rehearsal/lifecycle对两份新Stage做20次display-only播放/暂停恢复/正常结束或Skip，nodes基线/结束均9、活动音轨无残留、Host无激活，静态内存样本完整保留（约52.14–52.43MB）；这是有界Stage资源检查，不是20次完整自然游玩或正式帧率/无无限泄漏证明。

package-01（49259c20）完整源码All91项、正常跨进程Save、四批预检、生产profile排除及Windows导出通过；包内第一项PLAY01 normal流程行为通过但批次预检FAIL，故整体FAIL、后续包内用例未执行。用标准Godot编辑器直接读取同一EXE的embedded pack运行原author-content Scene，取得明确opening_identity_invalid。导出会省略与脚本默认值相同的Scene属性，而编译脚本的默认值静态读取与源码不等价；N0身份曾作为非空脚本默认，导致包内静态检查拿到空值。现将两个身份默认设空、显式Scene数据保持原值（非默认），同时移除局部入口恢复动作中PLAY01路径硬编码，改用项目main_scene。正常运行不放松校验；需新冻结包复验。

## M4媒体接入实测发现与补齐

2026-11-05进一步核对N0是否真能换成产品要求的视频：已有VideoStage要求prepare时接收NPSVideoStageMedia，display-only Conductor却没有媒体传入接口。仅能替换Scene不足以完成视频替换，判定为实际K缺口，不能用旧图文Stage通过替代。

在既有start_presentation上增加可选逐Stage Resource数组；默认空数组兼容全部旧调用，Host绑定演出继续只用原definition.media，拒绝外部数组覆盖。局部入口导出media，检查数量/有效资源/VideoStage媒体类型；批次预检复用同一合同。未新增播放器或Host事件。新增type-play01-video从已存在的哈希固定合成Theora夹具验证普通播放、真正解码进度、暂停恢复、低动态继续和Skip回到可移动World，均不登记O01。media-binding-02冷导入及视频/三条PLAY01/旧Conductor/binding共7项通过；后续增强为将媒体.tres和入口.tscn实际保存后重新加载再消费，验证的才是可交接配置文件。最终全流水线必须冻结包含此修复的新commit，不能沿用acd26a65包作为新媒体接口证据。

当前K清单更新为：Title显式PackedScene入口和提示文案、Conductor display-only可选媒体通道、批次入口合同；L为通用但局部的新游戏入口。Host/Save/World/SceneManager运行代码未改。工具适配为预览Scene根和既有验证入口登记。四份配置替换演练的155份核心Hash零变更只证明其所用机制；新媒体通道由独立序列化消费和最终包回归补充，不能倒写旧证据。

media-binding-03增强后的4项全部通过；视频用例25/0，实际.tres/.tscn往返序列化后在normal/reduced/skip三种模式消费。该次来自acd26a65后的未提交输入，准确文件在隔离副本，不把HEAD字段误称clean commit。随后提交9e6f2ff038578d65616739478c34a60aa3135c20并冻结package-03：source_tree_dirty=false，checkout树SHA6239ac568fe0cf8fb8992b56034729753c950e543bd89c48e186c19bdbb11e34，技术profile树SHA71d0398f0901b7846182e2f54a2e3f7c2ccaef74fef15f7d025580c45b5f54ae。

package-02（acd26a65）已通过源码91/0、正常Save writer/reader、四批预检、生产排除、Windows导出和包内30/0，状态TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED。它证明导出身份修复有效，不包含后来新增的媒体通道。package-03用于最终同源验证。

## 配置式生产能力评估

|内容生产动作|现在使用的入口|再次生产是否需要改核心|证据与剩余边界|
|---|---|---|---|
|标题目标/首次入口|继承Title Scene的start_scene/new_game_teaser|同合同内不需要|本轮首次增加K；旧Title正常消费者保留|
|N0图文/多角色组合|入口stages + score + composition/AnimationPlayer|同类内容不需要|正常/Skip真实回到World；片长、逐镜及正式声画仍由上游制作|
|N0已有视频播放器|入口media + NPSVideoStageMedia .tres|本次K补齐后，同合同内不需要|媒体哈希、解码、暂停/低动态/Skip与实际序列化已验证；不承诺新格式/新交互自动适配|
|O01台词、功能拍、角色动作、镜头/纸面媒体|family-score / composition / edition|同类内容不需要|4份资源替换实操、155核心Hash零修改；角色旧图仅技术槽位|
|同事件另一世界表现|presentation-routes世界变体|不需要，但登记必须审查|本轮PLAY01与旧home两个实际入口；不可由表现声明新Canon或奖励|
|旧home试验图/角色原图来源|frm_opening_home.gd的私有试验加载器 + map_space|仍需局部L适配文件/Hash及固定atlas规格；空间可配置不等于媒体来源全配置|现有YARD/PLAYER/PLAYER_WALK来源常量未迁成Resource；正式资产到位后不能承诺只换图文件便完成接入|
|同机制地图/练习/新事件|既有#161内容合同、复制工具、批次资源|在已限定地图身份/交互/结果合同内不需要|本轮复用home不重造地图；独立新地图/练习证据属于#161，不能冒充本轮新做|
|版本替换后的Host/Save/只读回放|原Conductor/Bridge/Save与edition合同|同合同内不需要|正常提交一次、回放文件Hash不变、新进程Continue；新增结算语义仍需获批Host实现|
|预检、预览、出包与回归|既有内容dock/CLI、依赖图、完整验证脚本|通常只登记批次/场景；新验证场景仍须维护测试表|本轮拓展允许的Scene根；没有另造编辑器、通用编排DSL或全自动派工系统|

判断：已实现的RPG内容模板与NPS演出链路具备主要由配置生产、程序按新机制扩展的工作方式。整个PLAY01正式美术接入尚不能宣称近乎全配置：旧home试验原图来源仍需局部L适配，且未实证消费正式批次。本轮证据支持有界生产能力，不能宣称任意新玩法均零代码、所有旧剧情已配置化、或完整商业引擎成熟。155份核心Hash零修改不能用来隐瞒局部资产适配仍需要代码的边界。

仍需持续治理的实际差距：FRMWorldLevel仍4966行，旧剧情专用流程未全部迁出；内容制作依赖Godot Inspector/AnimationPlayer与现有dock，不是非技术人员已实证独立完成的全流程可视编排器；异机/新成员/多批异构正式资产的接入成本和返工率UNKNOWN；现有20次Stage资源样本不等同整游戏长期性能；正式片长/大视频/大量角色负载须实测。后续优先按真实批次暴露的阻碍补齐，不能为追求全配置预造新平台。

异常合同保持明确：入口身份/目的地/序列/媒体无效时显示错误及返回标题按钮，保留旧Save和O01状态；预检提前拒绝问题批次。运行中Stage失败沿原Conductor清理后走同一入口恢复，不静默提交O01或自行发明剧情替代。当前技术N0未提供正式声画，正式媒体包仍需按实际时长/格式、字幕/声音与替代文字单独验收。

最终程序9e6f2ff0另做mixed-config-rehearsal：从package-03已导入工程隔离复制，新增media.tres、继承入口Scene、batch.tres三份内容配置，stages=[已有VideoStage, 原N0图文Stage]、media=[已有合成片的媒体Resource, null]。批次预检、实际解码、自然片尾推进到第二Stage、逐段媒体不串段、图文完成返回同一World、Host不激活与真正移动共8/0；真实exit0且共享严格诊断门禁通过，155份scripts/scenes核心Hash仍零变更。新增两个tests/prototypes probe文件只是隔离验证消费者，不属于内容制作步骤，也未进入最终包。recipe-result.json保留内容Hash/测试路径/操作者与UNKNOWN人工时间。这补充了最终媒体接口下的多段组合配置实证。

## 同包实机再发现的继承地点缺口

package-03（9e6f2ff0）完整源码92/0与包内31/0、正常跨进程Save、四批预检、生产排除和Windows导出全部通过。gui-package-final在同一包完成正常Title→三段N0、暂停恢复→真实Right1050ms/Up800ms/门E→六功能拍与暂停恢复→R0移动→正常暂停菜单Save→正常关闭PID21128→新PID14580 Continue并移动。手动Save与reader后Hash均9D7A58819A2FE59C0581E7751AB342EE46FAE61983E9886A8612F357A297D642。正常关闭记录exited=true；非子句柄的原生GUI ExitCode未捕获（null），不能记成exit0。自动化对应进程退出均有真实捕获。

continue-title.png确认新继承World的地图名称未识别，只显示合法通用“从上次离开的地方继续”，不阻断读档。这是第二内容消费者的元数据接线K缺口，不能在配置评估中漏掉。修复既有Title解析：复用SceneContractRead读取继承map_profile，再沿SceneState已有继承链查既有本地化地点键；不实例化玩法、不增加PLAY01路径/地图名字分支。原明确旧路径优先级保持，未知非地图Scene仍返回空。reader新增真实继承地点名和无关Scene负例；需定向验证后冻结更新候选，并用更新包补实机/140%设置。

title-inheritance-01冷导入+normal/skip/reader/独立地图5/0，含新增继承地点和无关Scene负例。提交b45160d84928b58092436e00982782bce4232423后冻结package-04，dirty=false；checkout树SHA5af3b75840361c854225189a2bc81aab046d725a9bd39387a1f1b26b3e70c878，技术profile树SHAcc3597705e8fdf45eb89fa7e4cefb2d63c89007d57ec393c90d445962514379c。packed-title-probe用标准Godot读取package-03真实embedded pack，确认继承路径play01_home→frm_opening_home→Level仍存在且exit0，不能只依赖编辑器内反射。

GUI追加检查：之前截图中的角色不明显，未据此认定角色可见性PASS。存档位置(541.55,224.66)在旧灰盒房屋墙/屋顶遮挡范围；visibility-probe及visibility-probe-native用该存档副本验证player/sprite visible=true、input_enabled=true、paused=false，在(600,300)原生渲染可见，向下实际移动至(600,413.77)仍可见（outside/walked.png）。这是诊断中的定位与逻辑输入，不是自然游玩。原GUI输入还受切换完成时机及该处碰撞影响；最终包实机须先观察切换完成，在门外热区触发并保存明确可见的移动前后图。不会把占位房屋的遮挡与接地视作正式艺术验收。

## 上游替换交接

WEB-DESIGN提供已批准的事件语义/稳定功能拍及交互结果，WEB-ART提供其获批媒介、角色、构图/动作/声画编排，DOT提供对应可消费媒体及来源/用途/版本/Hash/尺寸时长合同。GAME-I在同一score、composition/AnimationPlayer、入口media、edition和map-space里替换，沿已有批次差异/预检/预览/受影响回归及实际包验收。正式视频、配音、人物与完整空间连续性尚未消费，后续必须验证真实负载和品质。新Host语义、新交互或新格式行为单列程序工作，不能让美术Resource声明奖励或自动跳过玩法。既有#143候选或已撤回派工不因本轮程序技术PASS自动获批。

## 最终验收与交付

最终运行源码b45160d84928b58092436e00982782bce4232423；package-04/program-ready-result.json记录TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED（自动化工具刻意不代判GUI）。四批预检、Production Review排除检查、源码92/0、正常跨进程Save及Windows Debug导出、包内31/0全部通过，退出码无缺失。最终ZIP：package-04/windows-debug-candidate/GV001-Program-Ready-Internal-Candidate.zip，SHA256=8DD8ECA14BA0854C2496D8D1AB2879CC5F7BCFBE0AF51CA4D86DF8B13A0CFFB6。解压正常运行GV001-Program-Ready.exe；使用隔离APPDATA，不能覆盖真实玩家档。

同包gui-package-04/gui-result.json另记录PROGRAM_FLOW_GUI_VERIFIED，21张截图均列Hash/捕获时间。本轮PID47168→正常关闭/捕获exit0；新进程PID75568→正常关闭/捕获exit0。开启140%字体/高对比/静音后正常New Game，N0三段可读、Pause/Resume，家外范围外E不触发、Right1050ms/Up600ms走到可见门外热区再E，O01六功能拍/Pause/Resume，返回同一World后Down350ms角色可见且移动。此后Settings开启reduced_motion，正常Pause页Save，真实文件变化并显示“进度已保存”。保存位置(580.6665,369.50015)；新进程Title显示“韩家村”，Continue直接回原位置、不重播N0/O01；Down300ms角色可见且移动。存档读取前后SHA均12E2DF34E09237C76FFC657C958487D6CFB8AB9AFB9C9AEAAF14BFB9A836E77D，偏好实际持久化为music/sfx=0、text_scale=1.4、high_contrast/reduced_motion=true。作者脚本操作者不冒充首次真人或独立Reviewer。

native-video-final/result.json补充同一EXE的有窗口视频配置消费者：normal真实解码/暂停恢复、reduced文字继续、Skip及三次World返回/移动25/0，真实exit0、严格诊断PASS。它使用已有合成片及逻辑输入，不是正式电影视听质量或人工自然操作验收。所有type与实机退出诊断仍只允许既有精确2 ObjectDB/1resource配对，没有放宽新增错误/泄漏计数。

|Done项|结果与证据|
|---|---|
|D1映射/差距|完成；逐单元C/L/K、真实上游输入、旧home媒体常量等限制均列明|
|D2连续程序闭环|完成；源码/包内normal、skip、reader；同包GUI正常全流程，Host单次/只读Replay的自动化回归保持|
|D3配置生产实操|完成有界评估；4文件替换与3配置文件视频→图文组合均155核心Hash零变化；人工效率UNKNOWN，不宣称所有局部适配零代码|
|D4同源回归/Windows/Save|完成；package-04、gui-package-04、native-video-final；程序SHA/树/ZIP/文件/进程均可追溯|
|D5交付/审查|四文档、消费合同、作者代码与证据复核、Draft PR已交付；独立Review/Owner合并决定未执行，不据此宣称可合并|

|PLAY01-AT|本轮程序覆盖|尚未完成的产品/人工范围|
|---|---|---|
|01|正常Title→N0→P0→可移动W0的同包GUI与回归|正式世界叙事、玩家理解与主线悬念NOT_RUN|
|02|源码/包视频normal/reduced/skip、图文normal/skip均回合法世界，无Host激活；静音GUI可读|正式声画连续性、正式替代文案品质待验|
|03|门外真实移动、碰撞/热点消费与可见站位；保留曾进入旧灰盒遮挡区的诊断|正式道路/屋檐/接地/遮挡与首次自主辨认NOT_RUN|
|04|范围外拒绝、门E/重复E去重的自动化；GUI范围外及合法门E|首次真人无提示操作待验|
|05|四角色槽位、六功能cue与动画/镜头/文本配置实际消费，140%字幕GUI可读|真实年龄/人物动作/情绪可信度NOT_RUN；像素旧素材不是成片|
|06|normal/skip/只读Replay回归，GUI N0/O01 Pause/Resume；Replay Hash不变|最终素材的人工失焦/回放完整体验仍须补验|
|07|同一World返回，GUI可见角色及真实移动；包内输入恢复|正式声景与艺术空间一致性待验|
|08|同包正常Save→真实退出→新进程Continue→可见移动；地点/Hash/退出码有证据|Owner接受尚未作出|
|09|本轮140%/高对比/静音/低动态偏好持久化，入口错误恢复；沿用坏档/Save失败/AI-off回归|未把全部故障人工重走或所有正式内容品质记为PASS|
|10|NOT_RUN|首次真人无攻略自然游玩及Owner整段动态品质审查未执行|

本轮无剩余阻断上述程序闭环的作者已知问题；后续优先治理旧home私有试验媒体来源/固定atlas到Resource合同的迁移，再用获批正式批次验证。它是明确的程序生产债务，不隐藏为“美术还没做好”。FRMWorld历史耦合、新成员/异机制作成本、长期与大负载性能继续按真实消费推进，不以现有测试数宣称成熟商业引擎。

作者收尾：3个改动PowerShell入口AST解析、23个本地文档链接及git diff --check通过；b451之后apps/rpg-godot目录无差异，后续仅交接文档变化。Owner主工作树保持干净且未切换；原Mono旧任务及其子进程仍在，本轮原生游戏/诊断/回归进程已退出。未合并/发布、未启动第二Writer，未向Slack发送新派工。
