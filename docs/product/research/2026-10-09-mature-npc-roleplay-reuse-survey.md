# C01 — 成熟 NPC 角色扮演/小说世界方案复用调研（2026-10-09）

**旧调查结论（已被 2026-10-09 Owner 更正）：不应默认以现成软件作为游戏运行时。** 对当前明确目标（原创小说世界、玩家身份、玩家只与所选 NPC Agent 自由交谈、独立记忆、无 NPC-NPC、不得改世界），先用 **SillyTavern release** 现成软件做角色体验验证，**RisuAI** 为对照。成熟游戏 SDK Convai/Inworld 只能在内容条款许可时单独研究，不是成人项目的默认基础。当前调研以一手仓库/官方文档为主，补少量社区负面反馈；**没有在本机实际安装或运行候选软件、没有真实模型角色体验通过**。

## 0. 最新 Owner 决策：成熟产品功能对标 + 自主实现（2026-10-09）

**本节是当前执行依据；其余“S0 在独立 SillyTavern 中完整试玩后再实现”等论述仅保留为历史调查建议，不是前置门禁。**

- **参考而非集成**：研究 SillyTavern / RisuAI 的角色卡、玩家 Persona、世界书、Prompt 组装、独立对话与记忆等**功能和公开格式**；项目自身采用 AI 辅助独立编写小型实现。**不复制 GPL/AGPL 项目的源码、受保护 UI/素材**，不以复刻整个大型软件为目标。
- **功能切片逐步开发**：当前 I03 具备原创世界、两名成年角色卡、玩家自由对话通道和独立会话；I04 从官方 World Info 思路借鉴**按关键词激活世界书、按角色隔离私人知识、限制注入预算**。先做可运行最小验证，别建立几十个 Agent 模块。
- **模型服务适配不是产品阻断项**：当前**没有生成成人内容**。模型适配保持可替换接口；实际角色质量测试需要可用的合法模型，但不能因此暂停世界/角色/上下文工程。未来真正生产/发行成人内容时，再核验模型合同、法律及发布条件。
- **第一阶段明确不做**：NPC↔NPC 自主交互、好感度刷分、脚本攻略任务、世界改写、成人媒体资产。研发重点是角色认识自己、拥有独立历史，并与玩家自然交谈。
- **功能复用与许可界限**：自主完成同类行为、公开接口和概念不等于复制原工程实现；若未来实际移植任何来源代码或带商标/素材，再单独逐项核实权限。此处没有法律意见或“所有实现永远不受限制”的承诺。

**工程结果状态**：I04 为新的独立迭代，纯 Python 标准库的世界书选择逻辑和可验证测试，不依赖 SillyTavern 安装或原始源代码；实际模型身份理解仍需后续模型测试（模拟返回不是智能证明）。

## 1. 需求与不要做的东西

- 固定原创世界的地点/身份/知识/社会设定；**世界真相权威仍由游戏侧提供**。
- 每个成年 NPC 独立 identity/values/goals/knowledge/boundaries、可建立**和玩家的私人记忆**；玩家的固定 Persona 进入指定 NPC 单聊。
- 本阶段不需要 NPC 间互动、Agent 自发生活模拟、行动工具、送礼/守约/好感值任务、世界剧情/资源写回。
- **真正调用适用模型**产生角色自由回复，而不是“静态选项 + Print”冒充 Agent。记忆、RAG、世界路由、Prompt 打包、Provider 兼容优先直接成熟复用。
- 目标最终是成人游戏。**作者工具/前端的功能**与**外部推理模型/API 的成人内容许可**是完全不同的限制；不得混淆。

## 2. 实际成熟方案

| 方案（原创源） | 已核对的现成能力 | 本项目价值 | 最主要风险/结论 |
|---|---|---|---|
| [SillyTavern](https://github.com/SillyTavern/SillyTavern) ([官方说明](https://docs.sillytavern.app/)) | 角色卡、人格/第一句话/示例对话、玩家 Persona、单人对话历史、World Info/Lorebooks（含全局、角色、玩家、对话层级）、RAG、总结/向量等扩展、多模型连接与自定义 OpenAI-compatible Chat Completions、表达立绘 | **最贴近**“世界 + 玩家 + 独立 NPC Agent 对话”；可不写代码直接试。可以只用一对一，**不要创建 group chat** | **AGPL-3.0**；是强大的角色聊天工作台，不是可闭源复制的“免费 SDK”或世界事实引擎。长期记忆不等于完美连贯。 |
| [RisuAI（维护者上游 kwaroran）](https://github.com/kwaroran/RisuAI) | 角色扮演、多模型、Lorebook、表情立绘、语音、条件 Prompt、[HypaMemory/SupaMemory](https://github.com/kwaroran/RisuAI)、Tauri 客户端及插件 | 主要**第二对照工具**，可测试长聊和更适合后来角色演出的方案 | **GPL-3.0**；全套应用不等于适合直接植入闭源游戏。不同复杂插件与存档生态可能锁定自定义格式。 |
| [Agnai / Agnaistic](https://github.com/agnaistic/agnai) ([Memory Books](https://github.com/agnaistic/agnai/blob/dev/instructions/memory.md)) | AI 角色卡、多 Provider、Memory Books、可选长期记忆、多人和多 Bot | **第三备选**，若前二者不合适再试；有关 World Info / 模型路由机制有参考价值 | **AGPL-3.0**，包含多用户平台设施，当前只做单机单人剧情不需要其庞大功能。 |
| [Convai](https://docs.convai.com/api-docs) ([Unity SDK](https://github.com/Conv-AI/Convai-Documentation/blob/main/plugins-and-integrations/convai-unity-sdk/README.md)) | NPC 人设、知识库、跨会话长期记忆、Unity/Unreal 集成、语音/表情/动作/叙事模块 | 如果以后正式 3D/实时角色演出，可研究**游戏引擎接入机制** | 第三方商业云服务、审核/许可与运行成本；官方资料显示关闭 moderation 会导致一些模型/功能不可用。**未取得允许项目成人内容的明确许可**，不得默认可作为发布运行时。 |
| [Inworld AI Runtime](https://docs.inworld.ai/character-studio-deprecation) | Unreal/Unity/Node.js 角色模板、知识、记忆、声音、演出；旧 Character Studio 已弃用，迁往 Runtime | 游戏产品技术参考，尤其后续声音与动画 | [官方 AUP](https://inworld.ai/aup) 明确禁止“面向可能不适合未成年人的工具，包括 sexually explicit or suggestive content”等；**对目标成人游戏不适合作为默认 Provider/Runtime**。 |
| [OpenNPC / LISK819129](https://github.com/LISK819129/OpenNPC) | 独立角色 Persona、Python 小后端、Unity 示例、模型角色响应、局部记忆 | 可参考**最薄的游戏端 HTTP 输入/输出契约**，而不是重新造整个大框架 | 项目自述 “working, measured, early”；**不是同等级成熟度的完整商用基础**，其自报模型质量/延迟不可直接当作我们目标设备指标。 |

**维护与许可证证据**：SillyTavern 主仓标记 AGPL-3.0；kwaroran/RisuAI 上游主仓 GPL-3.0；Agnai AGPL-3.0；Inworld AUP 2025-06-11 官方文本明确涉及成熟内容。这些不是正式法律意见；具体代码链接/插件/网络提供与商业发行义务应在复制代码前单独审查。**单独在本机把 SillyTavern 当研发实验工具使用，不等于把其代码直接复制打包到闭源游戏。**

## 2.1 运行模型 Provider 也必须核验成人内容条款（重要新增）

**不能把“聊天协议接通”当作“可供成人游戏使用”。**

- [DeepSeek 官方 Terms of Use，2026-03-27](https://cdn.deepseek.com/policies/en-US/deepseek-terms-of-use.html) 在 3.4(5) 明确禁止色情、淫秽、露骨性内容及性聊天机器人。另见 [DeepSeek Open Platform Terms，2026-04-29](https://cdn.deepseek.com/policies/en-US/deepseek-open-platform-terms-of-service.html)。**官方 DeepSeek API 不应被选为要生成露骨成人内容的 NPC 的正式后端**，即使已有开发者 CLI 账号、DeepSeek Chat Completions 兼容接口。使用者要按最新全部条款判断允许哪些非露骨对话；不要尝试绕过官方限制。
- [Inworld 官方 AUP](https://inworld.ai/aup) 也明确排除开发可能不适合未成年人的工具，包括性暗示/露骨成人内容，不能因为其游戏 SDK 出色而忽略。
- 推理基础设施备选是官方已有的 [LM Studio 本地 OpenAI-compatible server](https://lmstudio.ai/docs/developer/core/server)、[llama.cpp / MIT 工程和 OpenAI-compatible server](https://github.com/ggml-org/llama.cpp)。这是**软件协议与技术能力**，不是具体模型已被授权生成成人内容。须分别核查选用模型权重许可证、部署用途、当地法律、年龄/同意、内容规则及机器可承载性能。
- SillyTavern 官方 [Custom OpenAI-compatible endpoint](https://github.com/SillyTavern/SillyTavern-Docs/blob/main/Usage/API_Connections/openai.md) 能连接这些标准聊天接口；**连接成熟聊天软件不改变外部 Provider 的许可**。

**额外成本边界**：本机已有 Claude Code/DeepSeek **编码 Agent harness** 与通用角色对话服务不是同一产品，先前 I03 中真实调用出现 DSML/Bash 标记是协议不匹配；即使换直接 API 能产生正常文字，也不意味着成人内容合规、人格质量合格或可发布。首轮可以仅使用非露骨原创角色身份问答，完全不需要成人场景生成。

## 3. 已经有可移植的「内容规范」，无需发明角色格式

角色卡直接研究 [Character Card V2 Specification](https://github.com/malfoyslastname/character-card-spec-v2)、[V2/V3 解析器](https://github.com/roleplay-studio/character-card)（其仓库标称 MIT）：
- `description` 身份/可靠事实；
- `personality` 核心人格与价值；
- `scenario` 当前处境；
- `first_mes` 第一条 NPC 对玩家的开场；
- `mes_example` 说话方式样例；
- `character_book` 私人/世界 Lorebook（不要泄露未知 NPC 的私有知识）。
- `Persona` 玩家是成年见习修士，社会身份与知识边界独立于 NPC。

小说世界长篇设定不应全部复制进每轮 Prompt。SillyTavern 的 World Info 按触发词、作用域和预算选择相关信息。**注意：相关条目未触发/模型未照做时仍会错**，不能把 Lorebook 当作模型数据库权限安全屏障或事实绝对保证。

**与现有 I03 试验数据对应**：`apps/character-agents/world.json` → 共享世界书；`player.json` → 玩家 Persona；`characters/lin.json` / `shen.json` → 两张不同角色卡；其私人独立 `npc_conversations[characterId]` → 各自单聊历史。**这是简单研究映射，不是要求立刻写两套格式同步引擎。**

## 4. 具体复用顺序（不要继续自造记忆框架）

### S0 — 先在独立 SillyTavern release 里建立相同测试场景（首推）

[官方 Windows 安装说明](https://docs.sillytavern.app/installation/windows/) 直接提供 release 分支和 `Start.bat` 方式。**当前仅计划，未执行安装、模型充值或授权**。

1. 使用官方 release，独立于本项目源码，先只启用**必要的基础功能**；不开群聊、外部动作/脚本与未经审查的第三方扩展。
2. 录入原创世界书「青岚纪」和「玩家成年见习修士 Persona」，再录入 **林岚、沈游**两张角色卡，各有职业、独立目标、有限知识、价值观/自愿界限。
3. **直连合法授权、可用于目标测试的纯聊天模型 API**。SillyTavern 官方提供 [Custom OpenAI-compatible Chat Completions](https://github.com/SillyTavern/SillyTavern-Docs/blob/main/Usage/API_Connections/openai.md)。不要把本机为编码助手设置的 `claude-deepseek` **工具调用包装器**误认为角色聊天协议（I03 真实调用已出现 DSML/Bash 标记）。
4. 每位角色只创建一对一对话，保存私人历史，不开 NPC-to-NPC。先做 **5–10轮**身份、知识、立场、拒绝/独立思考测试；再做 **20–30轮**连续性、重开、跨角色隐私和 Token/延迟/成本观察。每项记录实际结果，不仅记录“模型回答了一句话”。
5. 模型对话文本**不准直接变更世界存档**；仅由已有游戏 Host 决定真实世界变化（本轮为零）。

### S1 — 将 RisuAI 作为同条件 A/B 对照

使用同一模型、近似 Token/采样配置和相同原创世界/角色/提问，尤其比较：人物立场/行为差异、长期记忆恢复、输入自由度、角色演出可移植性、Token/延迟；不靠两个不同模型产生的输出比较前端优劣。

### S2 — 只有体验验证后再研究实际产品集成

保留“正式游戏 Host 权威世界事实”。决定集成形式之前必须回答：
- 是否用现成软件作为**独立制作/验证工具**就已满足首轮，还是必须作为商用游戏中嵌入的软件？
- 需要复用的数据格式：**Character Card V2 / World Info** 足够吗？优先把游戏的原创角色数据导出为这类标准资产，避免写新 Agent 胶水生态。
- 真正需要复制成熟源码时，对涉及的 AGPL/GPL/第三方插件/商用许可进行法律核查，别把实验性质的源码一起粘入闭源产品。
- 模型服务须明确允许项目所在司法辖区的成人内容，并解决实际价格、隐私、数据保留及断连体验（**通道支持**不等于 **Provider 允许所有内容**）。

**拒绝的默认路线**：再做自定义 RoleAgent、MemoryStore、RAG Router、LLM 工具协议适配层来“验证自家理论”——在成熟角色软件已实现相同功能前提下是重复造轮子。

## 5. 来自社区的实际限制与反例

- [r/SillyTavernAI 2026-03 长期记忆讨论](https://www.reddit.com/r/SillyTavernAI/comments/1rw66jv/management_of_longterm_memories/)：历史摘要/Memory Books 可能保留事件而遗失人物情绪细节；是**非代表性的真实问题**。
- [2026-02 长期角色扮演连续性讨论](https://www.reddit.com/r/SillyTavernAI/comments/1rdeo0l/ai_for_roleplay_longterm/)：随着对话变长，世界设定与人物事实可能出错；模型长上下文不是保证。
- [2025-03 长期记忆具体策略讨论](https://www.reddit.com/r/SillyTavernAI/comments/1j5bntb/)：Lorebook 关键词触发、摘要、向量各有权衡；摘要可能漏细节、检索有误命中、缓存可能受动态提示词影响。不要先加所有扩展。
- [官方 Chat Vectorization 文档](https://docs.sillytavern.app/extensions/chat-vectorization/) 说明向量上下文的变化有时会影响 Prompt Cache 命中；复杂记忆不一定无成本。

**归纳**：工具解决“角色系统的工业化功能”，**质量仍取决于模型、人物卡、世界书、上下文预算、历史摘要和测试**。不能把“安装 SillyTavern”直接当“NPC 真正理解身份 PASS”。

## 6. 本轮决策建议

**历史调查时优先验证工具曾推荐 SillyTavern，但现在 Owner 选择“参考其成熟功能并自主实现”，并未批准将其作为必须安装的前置步骤。** 第二对照：RisuAI；**实际游戏产物还未选定引擎、Provider、角色数据标准实施策略及代码许可证路线**。I03 现有 Python 自实现只保留为历史试验与世界素材，不应在尚未试跑成熟方案前继续增长其 Agent 层。无需立即合并/废弃已记录的 PR 历史，但应在 I03 PR 上把“复用调查优先，暂停新手写 Agent 基建”的边界记录清楚。

**下一次可以直接执行的工作**（需用户指令）：在独立目录部署官方 release；把 I03 世界/两 NPC/玩家迁入 ST Character Card 和 World Info，配置现有允许使用的模型，交付真实多轮对话与角色质量回归报告。这个包属于**验证成熟方案，不是设计一个全新的 Agent 引擎**。

研究完成范围：*选项对比与来源核验*；**未完成**实际安装、真实对话、质量基准、商用授权审查。C01 仍在迭代中。
