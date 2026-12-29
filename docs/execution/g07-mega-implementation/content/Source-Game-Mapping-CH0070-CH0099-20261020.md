# BOOK-FRM Source → Game Mapping：CH0070–CH0099（2026-10-20）

状态：**来源映射及 U4 集成范围记录**，对应 [Source Packet](Source-Packet-CH0070-CH0099-20261020.md)。Novel CHxxxx 是回查来源，不等于游戏章节 ID。`proposal_*` 仍是候选制作 ID；仅下方“U4 已集成路径”列出的 `u4_` GameChapter、Host event、地图和 Flag 已进入当前分支运行时代码。本映射不表示完整 30 章均已逐章制作为可玩内容，也不表示正式发行或改编权已获许可。

## 游戏章节分组

| 候选 GameChapterId | 原著范围 | 入口 → 固定出口 | 玩法改编范围 / 不可越过的结果 |
|---|---|---|---|
| proposal_frm_gc_li_poison_and_departure_setup | CH0070–CH0075 | 韩立以医者身份到李宅 → 李长老解毒；长时间跳跃后韩立十八岁、长春功第八层，准备离开 | 症状观察、医药操作、谷中移动与法术训练可互动；固定解毒成功、厉飞雨拒绝散功、韩立练成御风诀并准备离山。CH0070–0073 不启用成人关系。 |
| proposal_frm_gc_cai_xia_raid | CH0076–CH0080 | 谈判队伍离山 → 韩立与厉飞雨决定赴李宅，途中被断水门队伍截住 | 夜间警报、搜路、识别/绕行、树林遭遇和俘虏情报可玩；谈判队伍被伏击、七玄门遭夜袭、李长老与张袖儿已赴落日峰为固定事实。蓝衣执法情报经厉飞雨/俘虏而来。 |
| proposal_frm_gc_luori_peak_blood_contract | CH0081–CH0095 | 野狼帮联军围攻落日峰 → 死契血斗结束、韩立杀死金光上人和贾天龙并离场 | 阵营战场、机关威慑、临时死斗场与法武协同是可玩部分；血契、主线关键伤亡、夺下小剑符和胜负结果固定。不能把全峰坍塌威胁误做成已验证破坏。 |
| proposal_frm_gc_departure_and_homeward_look | CH0096–CH0099 | 韩立练习新得符箓并处理门派善后 → 返乡远望家人后离开村子 | 符箓试用、谨慎会面、旅途与远观婚礼可表现为小型交互/演出；韩立与家人没有相认，交易细节不补写，小妹婚事的同意状态不添加。 |

## 逐章 Beat 映射

互动可以改变操作、观察顺序、局部移动和个人感受；“固定出口”写明的原著结果仍由 Host Canon 保持。没有来源证据的经验值、掉落、数值战力与可重复刷取都属于另外的 GAMEPLAY_ADAPTATION。

| 原著章 | 候选 GameBeatId | 玩家可参与的表现 | 固定结果 / 来源边界 |
|---|---|---|---|
| CH0070 | proposal_frm_beat_0070_li_house_arrival | 入宅、观察派系对话、检查李长老症状 | 马门主挑拨与赵长老不信任并存；韩立不站队，进入诊疗。 |
| CH0071 | proposal_frm_beat_0071_risk_and_consent | 查看病状、整理医具、观察家属反应 | 李氏同意尝试；清灵散先减轻而未根除毒性。递药顺序仍按原著，不让互动改变风险或成功结果。 |
| CH0072 | proposal_frm_beat_0072_final_detox | 观看金针步骤与逼毒配合，完成安静诊疗 | 马门主、钱长老协助；李长老余毒清除、需休息至次日。 |
| CH0073 | proposal_frm_beat_0073_friend_conversation | 在宅外/小路旁与厉飞雨短谈 | 厉飞雨的寿命抉择属于个人决定；不提供强迫散功或强制关系分支。 |
| CH0074 | proposal_frm_beat_0074_age_transition_wind | 用季节/镜头转场后测试御风诀的移动感 | 时间跳跃之后韩立十八岁；不把多年修炼压成一场战斗；御风诀是自身移动辅助法术。 |
| CH0075 | proposal_frm_beat_0075_spell_and_martial_practice | 控制路线切换、协调御风诀与罗烟步、练习火弹术 | 韩立发现两种未掌握术法受材料/目标限制；长春功第八层。武法组合是主角自创运用，标 GAMEPLAY_ADAPTATION。 |
| CH0076 | proposal_frm_beat_0076_alarm_and_ambush_report | 日常采集/整备被警报打断；切至夜战声场 | 和谈地点约在落沙坡但未抵达；队伍第四日遇袭消息由厉飞雨带回。 |
| CH0077 | proposal_frm_beat_0077_li_testimony | 追问厉飞雨、整理已知敌情、选定会合路线 | 连珠弩伏击和蓝衣执法口供是角色转述；不能把叙事全知的每项敌情都写进韩立已知日志。 |
| CH0078 | proposal_frm_beat_0078_forest_capture | 林间侦察、听脚步、用曲魂处置包围者 | 韩立命曲魂活捉蓝衣执法、杀死其余来敌；不提供曲魂失控/被说服的 Canon 分支。 |
| CH0079 | proposal_frm_beat_0079_prisoner_intelligence | 厉飞雨审问俘虏，玩家只记录问答结果 | 厉取得联军信息后杀死俘虏；口供是信息来源，不是全知叙事。审问不制作成可重复刷情报循环。 |
| CH0080 | proposal_frm_beat_0080_road_encounter | 沿隐蔽路线穿过山坳、辨认服饰/战力、操作第一轮交锋 | 李长老与张袖儿已上落日峰；韩立和厉飞雨遇断水门队伍。此处不让玩家预先救出尚未会合的人物。 |
| CH0081 | proposal_frm_beat_0081_enemy_camp_cutaway | 可用短暂观众视角展示山腰联军与哨卡压力 | 贾天龙的人质控制、利益许诺、军用弩来源属于敌方叙事信息，除非另有可见情报，不写成韩立亲知。 |
| CH0082 | proposal_frm_beat_0082_goldlight_hire | 石殿外围、敌方部署的镜头或图像叙述 | 金光上人受雇对付三位师叔；贾天龙支付/许诺黄金是对手侧信息。不能将叶家弟子提前确认为事实。 |
| CH0083 | proposal_frm_beat_0083_hollow_peak_claim | 听王绝楚提出机关威慑，观察联军反应 | “整峰可坍塌”是王的说法；不作为客观地质事实。 |
| CH0084 | proposal_frm_beat_0084_second_mechanism_demo | 以震动、尘土、石块与声场呈现二号机关 | 只摧毁一座小石殿并造成震动/深坑；不让玩家亲历整峰毁灭。韩立和厉飞雨易装混入，曲魂留在山下。 |
| CH0085 | proposal_frm_beat_0085_fifty_person_death_pact | 签约 UI、临时场地边界、队列和观众视线 | 死契为双方各 50 人混战，一方全灭才可离场。使用直接章文，不使用 MSP 的各 20 人。 |
| CH0086 | proposal_frm_beat_0086_roster_reveal | 观察入列名单与厉飞雨的决定 | 李长老、张袖儿参战；韩立关于强迫带走/非自愿性关系的建议不可变为操作项或奖励，厉飞雨明确拒绝。 |
| CH0087 | proposal_frm_beat_0087_han_enters | 由玩家触发韩立展示身法并签死契 | 厉飞雨与韩立都加入，韩立展示身法令王绝楚接受；死斗开启。不要让低输入强度使人物缺席既定阵列。 |
| CH0088 | proposal_frm_beat_0088_golden_shield | 首轮试探、观看金色护罩 | 黄色符纸形成护罩；韩立暗中观察。不得让普通近战攻击直接破罩。 |
| CH0089 | proposal_frm_beat_0089_shield_pressure | 操作短时进攻/观察攻击回弹 | 魁梧师叔能使护罩变形但不能击破；金光上人开始准备黑匣。 |
| CH0090 | proposal_frm_beat_0090_gray_ray_kill | 通过旁观位置识别灰芒轨迹与回转 | 灰芒击杀一名师叔；韩立此刻尚未行动，只观察并想夺取。 |
| CH0091 | proposal_frm_beat_0091_two_masters_fall | 视线切换/回避银针、暗器和剑芒表现 | 儒生师叔死亡，灰衣剑客重伤；韩立用驱物术夺取灰芒。不能在 CH0090 之前给玩家此物。 |
| CH0092 | proposal_frm_beat_0092_talisman_bluff | 检视小剑符的外观，进行对话节奏选择 | 这是符箓而非已验证法宝；韩立借家族说辞压住对方。对方的家族自述不能变成韩立真实出身。 |
| CH0093 | proposal_frm_beat_0093_goldlight_defeat | 通过注意力/时机控制制造短暂破绽 | 韩立以火弹术击杀金光上人；取得金罩符、升仙令、秦氏族谱。三件物品的来历/用途不得凭空补齐。 |
| CH0094 | proposal_frm_beat_0094_battle_end | 近身移动、火弹术接触表现与战斗收束 | 韩立杀死贾天龙及死斗场内剩余敌人；这是原著固定结果。非主线旁观者只按来源记录撤退，不扩展成全山所有人被杀。 |
| CH0095 | proposal_frm_beat_0095_fear_rumor_and_return | 听到互相矛盾的坊间传闻，再回神手谷 | 韩立存活并于第五天回谷；“被天雷杀死”等讲述是谣言。战后受敌方叙述妖魔化可做媒体表现，不改写成 Canon。 |
| CH0096 | proposal_frm_beat_0096_talisman_limits | 试验驱物术距离、耗能和符箓衰减；轻量状态反馈 | 约一刻钟/二十丈/三十丈是韩立对该小剑符的试验所得，不应泛化到所有符箓；金罩符限制尚为推断。 |
| CH0097 | proposal_frm_beat_0097_dawn_negotiation | 进入清晨短场景，观察王绝楚反应并选择表达方式 | 韩立提前会面后离山；只确认他提出交易并避免门派留人，不写出本章没有交代的交易具体条款。 |
| CH0098 | proposal_frm_beat_0098_leaving_gift | 留下药物与简短原创便笺；车马起行 | 韩立留给厉飞雨一瓶据称可延寿的药。王绝楚、厉飞雨后续故事为叙事跳视角/未来时间，不赋予韩立此刻知识。 |
| CH0099 | proposal_frm_beat_0099_distant_homecoming | 远处看村中婚礼与年迈父母；玩家可停留片刻后离开 | 韩立未相认，继续离乡；小妹约十六七岁，婚姻意愿未明。不能增设对话、重逢、成人内容或默认同意。 |

## 场景 / 地点映射

| 候选 MapId | 原著定位 | 可复用事实 | 制作边界 |
|---|---|---|---|
| u3_frm_map_shenshou_valley | CH0074–CH0078、CH0095–CH0097；沿用 U3 映射 | 韩立住所、谷口、药材与修炼日常；谷口大钟传达外界召唤/警报 | 本包不提供整谷尺度、完整路径、独立房间图；地图连通和采集物均为玩法改编。 |
| u3_frm_map_li_chang_courtyard | CH0070–CH0073、CH0080 | 李长老卧房、李氏家属、院内/附近弟子聚集 | 延续 U3 候选地图；诊疗结果固定；家属可见信息按所在时间/人物知识拆开。 |
| proposal_frm_map_cai_xia_mountain_approach | CH0076–CH0080、CH0084 | 山道、树林、岗哨和被围困的门内据点 | 不把落沙坡建成实际发生的谈判；路线、距离、支路由玩法层明确标为改编。 |
| proposal_frm_map_luori_peak | CH0081–CH0095 | 山腰哨卡、七玄殿/数座石殿及外围战场 | 王绝楚的山腹机关只能按实际展示一座小殿坍塌；不制作已证实的全峰坍塌路线。 |
| proposal_frm_map_death_pact_ring | CH0085–CH0094 | 木桩绳索围出的临时斗场 | 双方各 50 人、死契约束与固定战果必须一致；战场摆位属改编。 |
| proposal_frm_map_han_family_village | CH0098–CH0099 | 土院瓦房、村口、婚庆人群、树后远望位置 | 远观不相认是固定；不要添加和家人正式团聚的可选支线。 |

proposal_* 地图连接、房屋内部、遭遇刷怪点和快速旅行均非 BOOK-FRM 已证事实。时间与信息载体可用过场表达，但需标明“叙事视角”与“韩立可知事实”的差别。

## 人物 / 事件 / 物品映射

| 候选 ID | 章源 / 类型 | 世界状态与知识来源 |
|---|---|---|
| u3_frm_char_han_li | CH0070–CH0099 / 玩家主角 | CH0074 明确十八岁；CH0075 第八层与三种已用能力；韩立本人只知道亲历的诊疗、战场、夺符、练习和会面。 |
| u3_frm_char_li_feiyu | CH0073–CH0098 / 友人、七玄门成员 | 抽髓丸使寿命受限；拒绝散功；战后获门中任命。年龄无准确数字。 |
| proposal_frm_char_zhang_xiu_er | CH0069、CH0070、CH0086–CH0087 / 参战角色 | 先前章约十五/十六岁；本范围无更新年龄。进入死斗是战斗身份事实，不是成人资格或亲密同意。 |
| proposal_frm_char_li_chang | CH0070–CH0072、CH0086 / 病患、参战者 | 中毒后获救；后来参加死契。具体年龄、伤后恢复时间不详。 |
| proposal_frm_char_wang_jue_chu | CH0083–CH0087、CH0097–CH0098 / 门主 | 展示机关，主持死契，战后谨慎处理韩立；具体交易条款未知。 |
| proposal_frm_char_jia_tian_long | CH0081–CH0082、CH0085–CH0094 / 野狼帮帮主 | 以家属控制/利益组织联军；在死斗末被韩立杀死。背景多为敌方视角。 |
| proposal_frm_char_goldlight_master | CH0082、CH0088–CH0093 / 受雇修仙者 | 使用金罩符和小剑符；自称叶家弟子但未证实；死于火弹术。 |
| u3_frm_char_quhun | CH0078、CH0098 / 已存在角色方向 | 由韩立控制的无魂尸人；本段作为同行/战斗单位，没有张铁原人格意识、说话、同意或独立情感。 |
| proposal_frm_evt_li_poison_resolved | CH0071–CH0072 / 固定 Canon 事件 | 清灵散先缓解，马门主/钱长老协助、金针放血后余毒清除。 |
| proposal_frm_evt_death_contract_won | CH0085–CH0094 / 固定 Canon 事件 | 双方各五十人；韩立加入后击杀金光上人和贾天龙并赢得战局。任何玩法奖励另标游戏规则。 |
| proposal_frm_evt_gray_sword_talisman_captured | CH0091–CH0096 / 物品状态 | 韩立先夺得小剑符，再在数日训练后摸清限制；物品耐久/次数不等同无限飞剑。 |
| proposal_frm_evt_han_leaves_seven_xuan | CH0097–CH0099 / 固定 Canon 事件 | 离开彩霞山，远望家人，未与家人相认后继续远行。 |

### 阶段能力和物品状态

- 韩立在 CH0074–CH0075 的御风诀用于持续赶路；罗烟步适合短距离腾挪；他将两者协调运用是源章中的个人练法。火弹术近身应用也是主角改造的用法，不能推广成通用法术规则。
- 小剑符在 CH0092 被认成符箓；CH0096 的小剑符试验值是约一刻钟、二十丈内较稳、三十丈外坠落，且灵性随使用减弱。UI 可显示为该物品观察值，不设为所有法术的世界常数。
- 黄色护罩符的制法、咒语、持续时间、耐久没有在本范围内由韩立验证；CH0096“可能也受相似限制”属于推断。
- 升仙令和秦氏族谱被韩立收下，用途/两者关系未查明。金光上人自称叶家弟子，不能因此将族谱归为叶家或填写未证实的家系 Canon。
- BOOK-FRM 没给这些战斗发放 XP、任务金币、装备词条或刷怪表；Godot 的奖励只能另记为 GAMEPLAY_ADAPTATION，不能说是原著资料。

## 多媒介 Cue 候选

这些 Cue 是制作提案，不是已制作媒体。旁白、字幕、动画和音乐均须原创表达，并把来源、权利、角色年龄与时点放入素材 manifest。

| 候选 Cue ID | 章源 | 媒介提议 / 玩家输入 | 导演与 Canon 边界 |
|---|---|---|---|
| proposal_frm_cue_li_poison_triage | CH0070–CH0073 | 诊疗 UI、特写静帧/短动画、低音量室内声；玩家观察体征、递交器具 | 先缓解再拔毒，色变和等待制造节奏；结局固定获救。避免使用原文台词或过度展示病损。 |
| proposal_frm_cue_wind_and_fire_practice | CH0074–CH0075 | 山谷奔跑镜头、足音/风声、可重试身法练习 | 不表现为真正飞行；力量阶段为十八岁与第八层，保持与前段区分。 |
| proposal_frm_cue_cai_xia_warning | CH0076–CH0080 | 警哨、梆子、钟声、鼓点与火光远景；玩家切换整备/移动 | 先让声音传出战斗范围，再交代厉飞雨逃回；不得把传闻当亲历。 |
| proposal_frm_cue_enemy_intelligence_cutaway | CH0081–CH0082 | 纸卷/漫画式敌方部署短段 | 明确为敌方视角；若游戏选择不使用全知切景，就把事实留作之后可信报告。 |
| proposal_frm_cue_hollow_peak_demo | CH0083–CH0085 | 低频地动、尘雾、石殿坍塌与临时斗场绳桩 | 呈现一座小殿被毁，随后震动停止；不能暗示整峰已坍塌。签契数字为双方各 50 人。 |
| proposal_frm_cue_death_contract | CH0086–CH0094 | 角色就位、短句字幕、武技/护罩/飞芒/火术分段演出 | 伤亡为固定史实；允许调整输入与观察时机，不给拯救师叔或更改死斗结果的原著分支。减少血腥特写。 |
| proposal_frm_cue_demonized_rumor | CH0095 | 多人错述、空间化远近声、最终回到神手谷的静音落点 | 传闻与真实事件并列；错误的“韩立已死”不进入世界事实或存档 Canon。 |
| proposal_frm_cue_gray_talisman_test | CH0095–CH0096 | 灰色轨迹、距离/法力/衰减反馈 UI | 显示韩立针对该符箓的实际测试，不把推断写为全局法则。 |
| proposal_frm_cue_pre_dawn_departure | CH0097–CH0099 | 破晓光线、门声、车轮、村中婚庆乐器从远处传来；玩家短暂停留/离开 | 会面交易内容保持未明；婚礼只做远景与情绪，韩立不与家人相认。小妹成年资格/同意不明确，不添加亲密媒介。 |

## 成人、同意与来源权利 Gate

- 此 30 章没有成人或性场景。韩立 CH0070–CH0073 年龄不精确且处于“十几岁”描述；CH0074 才明确十八岁。张袖儿在 CH0069 的约十五/十六岁记录未被后续本范围重新核定；其参战不证明成年或亲密同意。小妹 CH0099 约十六/十七岁。
- CH0086 的强迫性建议不转化成玩家行为或关系奖励，且不能用厉飞雨对婚姻的意向替代张袖儿个人同意。小妹的出嫁也不构成叙述已知的自愿证明。该范围只适合非性化剧情/关系事实。
- asset_rights=local_internal_unlicensed：Owner 允许本机内部研发，不代表改编权、公开发行、销售或第三方素材再授权。生成图片、音乐、配音/声音、字体和外部模型也需独立来源与权利核验；未授权源衍生资产不得进入公开发行包。
- 本映射不修改 Host/NPS/Save/Agent 运行时契约，不创建新引擎、知识库、依赖或成人内容生产素材。

## U4 已集成路径（当前候选）

U4 把 CH0070–CH0099 收束为四段相连的可玩摘要：治疗、时间跳转后的术法训练、七玄门夜袭/死斗结果、返乡离门。章内若干具体事件以 NPS 多媒介演出或 Host 事件摘要表达；候选表里的敌方视角切景、落日峰独立地图、逐回合死斗和开放式支线仍未逐项实现。

| 原著范围 | 已注册 GameChapter / Host Event | 场景和地图 | 玩家动作 / 固定结局 |
|---|---|---|---|
| CH0070–0073 | `u4_frm_gc_li_chang_treatment` / `frm_event_li_chang_treatment` → `frm.story.li_chang_treatment.completed` | `frm_li_chang_treatment.tscn`；既有 `u3_frm_map_li_chang_courtyard`，返 `frm_map_shenshou_valley` | 观察诊疗、递交步骤、听取厉飞雨决定；治愈结果固定，无 XP/物品奖励 |
| CH0074–0075 | `u4_frm_gc_li_chang_treatment` 中的时间跳跃状态；`frm_event_wind_art_training` → `frm.story.wind_art_training.completed` | `frm_wind_art_training.tscn`；既有 `frm_map_shenshou_valley` | 满足十八岁/长春功第八层上下文后练习御风诀、罗烟步、近身火弹术；Mana/Stamina 消耗和移动由 Host 校验 |
| CH0076–0095 | `u4_frm_gc_caixia_conflict` / `frm_event_caixia_raid` → `frm.story.caixia_raid.completed` | `frm_caixia_raid.tscn`；既有 `u3_frm_map_caixia_gate_cliff` | 夜间警报、情报与机关/死斗多媒介摘要；胜负及关键伤亡固定，NPS 不能改写 Canon |
| CH0096–0099 | `u4_frm_gc_return_home` / `frm_event_frm_return_home` → `frm.story.frm_return_home.completed` | `frm_return_home.tscn`；既有 `frm_map_rural_village` | 小剑符与返乡用摘要/环境 Cue；远望而不相认，之后离村，避免补写交易/同意事实 |

正式接入的 Stage 都走既有 `NPSStage`、Conductor 与 `FRMCampaignHostBridge`。Stage 只发 Cue、检查点和完成状态；Host 的已批准事件目录负责固定结果及幂等存档，不授予原著没有记载的成长/掉落。术法的玩法成本和训练反馈是本地游戏平衡值，不代表原著数值。

### 当前实现缺口

- `proposal_frm_gc_*`、`proposal_frm_map_*`、`proposal_frm_evt_*`、`proposal_frm_cue_*` 除上表明确复用/注册的外，仍只是映射或制作提议。敌方营地单独地图、独立死斗竞技场、完整的 CH0086–0094 逐阶段战斗及小剑符耐久交互没有在当前 U4 完成。
- 本次 GUI 移动结果用户未观察；当前全流程 GUI、真实战斗、Stage 演出操作、跨进程 Continue 和只读重播未验证。33/33 自动化进程通过不替代 Windows GUI 验收。
- Source Packet 对 30 章做了本地章节级检查，但原始 corpus SHA 差异仍开放；作品改编权和外部资源发行权未获确认。
