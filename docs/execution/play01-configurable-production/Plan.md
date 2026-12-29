# PLAY-01 — Plan

Status: M0–M4程序实现/作者验证及交接完成，DELIVERED_FOR_REVIEW；独立审查、Owner合并决定与正式内容验收待办。复用#161 Scene/Resource、StageScore/Composition/TextBindings、presentation route、NPSConductor、旧home、Save与验证入口，不新建时间轴/DSL/调度平台。个人库执行模型及engineering-reuse适用，四文档职责沿用。

M0映射：Title目前直接到home，缺N0；home门E已存在且柴可选；家庭Stage硬编码11拍含跨月送行，与本轮O01六功能拍不等价；assessment/recovery已有可配置Stage消费者。
M1实现：局部开篇入口复用现有display-only Conductor，配置N0/P0 Stage及目的世界；O01用既有score+四角色composition Scene，单独技术edition/世界变体，旧消费者保留；不要新增Host事实。
M2真实消费：从Title新游戏正常/Skip进入同一世界，门E、暂停/恢复/结束/回放/世界移动与正常Save；兼容和异常定向复验。以隔离环境/profile执行，不在Owner main导入。
M3生产演练：仅复制改资源/场景/动画和受审路由，替换N0/家庭表现并完整验证，比较共享核心hash。报告当前配置边界/局部脚本/必须的首次K接线。
M4冻结相关回归、Windows技术包与自然输入，证据落外部隔离根，文档/PR交付。独立Review使用既有授权独立上下文时执行，否则明确待审，不自称独立。

性能沿用#161固定预算作为同负载参照；PLAY01新负载单列采样，不将不同内容假装同条件。不加依赖/费用，不生成正式美术。产品质量待正式资产/Owner。失败保留；每次行为修复仅重跑受影响检查，再冻结相关完整验收。

实施修订：首次运行实测要求目标场景作为显式PackedScene依赖；因此Title新增向后兼容可选start_scene（一次K），PLAY01入口与World采用Scene依赖C1。局部N0使用SceneManager既有start_scene生命周期钩子，避免在淡入完成前暂停；不用新loader API。原计划中的无共享Title改动判断被实际冷加载证据修订。

媒体接入修订：旧display-only调用没有Stage媒体通道，无法仅换Scene接入已有VideoStage。沿用同一Conductor增加可选逐Stage媒体数组（一次K），Host definition仍独占其媒体；入口与预检复用相同数量/类型合同。用已有合成视频夹具，实际序列化媒体Resource及入口Scene，再重新加载执行正常/暂停/低动态/Skip/世界返回，并纳入最终同源导出回归。该修订属于补齐获批N0消费接口，不是生产新电影。

同包实机修订：继承世界能正常Continue但Title丢失地图地点名，判定为元数据消费K缺口。Title改用既有SceneContractRead读取继承map_profile，并沿已有Scene继承链复用本地化地点键；不增加本次场景名分支。先定向验证继承地点与无关Scene负例，再冻结更新候选并复验同包GUI；保留已通过的package-03与其准确范围。
