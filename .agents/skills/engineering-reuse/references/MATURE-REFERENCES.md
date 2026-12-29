# Engineering Reuse — 经验证的成熟方案与参考来源

> 以下用于针对性的成熟同构检查，不是要求一个小任务读完全部文档，也不是授权自动复制第三方代码。先独立判断本项目真实缺口，再对照合适的参考；核实来源许可证/版本/硬件/消费者，维护成本大于收益时不用。

| 主题/复用资产 | 成熟实践的核心启示 | 原始权威来源 |
| --- | --- | --- |
| **Agent Skills 正式格式** | SKILL.md必须有 YAML frontmatter、name/description，引用脚本/参考按需加载；格式使工程操作复用具有可移植入口 | https://github.com/agentskills/agentskills/blob/main/docs/specification.mdx |
| **Godot Scene 复用** | 独立 Scene/子 Scene 不应依赖隐含的外围 NodePath；实例化可复用且父层负责连接 | https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html |
| **Godot 资源与 Git 工程** | 不要把引擎导入缓存与应被追踪的源资产/导入参数混为一谈；构建可重建与源权威不同 | https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html |
| **Unreal Asset Manager** | 源资源与消费者依赖、资源身份、装载和审计是可管理的生产系统；本项目借鉴父源/消费追踪，不硬搬整个 Asset Manager | https://dev.epicgames.com/documentation/unreal-engine/asset-management-in-unreal-engine |
| **Unreal BuildGraph/Horde** | 把构建拆成有依赖的输入/输出节点，在多 Agent 间复用中间产物，缓存与日志准确对应来源 | https://dev.epicgames.com/documentation/en-us/unreal-engine/buildgraph ; https://dev.epicgames.com/documentation/unreal-engine/horde-build-automation-for-unreal-engine |
| **Bazel remote build caching** | 可重用输出的前提是 action 的输入、命令、环境清楚，缓存命中不能绕过依赖或安全性 | https://bazel.build/remote/caching |
| **GitHub Reusable Workflows** | 把重复且已验证的 CI 工作流以明确调用接口复用，减少复制维护成本 | https://docs.github.com/en/actions/concepts/workflows-and-actions/reusing-workflow-configurations |
| **SRE 消除重复劳动** | 先找到可重复、低认知、可预测的 toil，再做自动化；工程效率按真正减少劳动和事故衡量 | https://sre.google/workbook/eliminating-toil/ |
| **团队结构 Team Topologies** | stream-aligned 负责产品流，enabling/平台能力减少产品团队负担；平台有真实内部消费者才值得存在 | https://teamtopologies.com/key-concepts/ |
| **Diátaxis 文档用途** | tutorial、how-to、reference、explanation 各服务不同阅读目标；好导航比更多文档重要 | https://www.diataxis.fr/start-here/ |
| **ADR 经验复用** | 记录决策原因、取舍与后果，日后无需重新争论已作出的边界判断；过时决定以新决策替代 | https://martinfowler.com/bliki/ArchitectureDecisionRecord.html |
| **微软 Agent 可复用资产/Golden Paths** | 模板、模式库、已审核连接器、Prompt、评测集和执行路径都可成为他人的现成工程能力 | https://learn.microsoft.com/en-us/agents/center-of-excellence/reusable-assets |

## 使用方法（只在有重大工程决策时）

1. **声明两个最贴近问题的成熟参考**（例如需要地图组合→Godot Scenes；要复用构建中间物→BuildGraph/Bazel；Docs混乱→Diátaxis）。
2. **看当前工程事实**：是否已有类似场景/脚本/实际中间物/成功操作？若有，先直接复用或小幅适配。
3. **借鉴责任和约束，不照抄技术栈**：Unreal Horde 不代表 Godot 项目该部署 Horde；Bazel Cache 原理也不要求现在加入 Bazel。
4. **对照结果**：Matched / Intentional Deviation / Unexplained Deviation / Missing Fundamental；只有重要结构性结果才走个人资产库现有 Reference Gate。
5. **合法性单独确认**：外部源码的许可证、纹理/原著/视频/模型的权利和源用途分别核实。组件能运行不代表能公开发行。

## 防止「研究代替交付」

每一次研究结束必须指出 **现有项目要直接消费哪个成熟实体**，或 **哪个真实重复动作应该被提取**，还要列出对应的实际消费者。如果研究找不到有意义的工程动作，记录 `REFERENCE_NOT_APPLICABLE` 并回到当前可交付功能，不持续创建无消费者架构文档。
