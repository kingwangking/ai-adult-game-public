---
name: engineering-reuse
description: "Engineering reuse-first workflow for new or existing software/engineering projects. Before implementing, refactoring, debugging, testing, packaging, building UI, working with media assets, or changing project processes, find and reuse mature solutions and existing project assets: code, components, scripts, templates, build intermediates, tests, workflows, documentation, decisions and proven operating procedures. Extract repeatable operations into discoverable assets, verify independent real consumers, and route them into the project without inventing parallel platforms. Required project-local skill for managed engineering projects."
metadata:
  author: kingwangking
  version: "1.0.0"
  asset_id: engineering-reuse.core
---

# Engineering Reuse — 工程成果复用的核心 Agent Skill

**目的**：像成熟工程团队一样，把已经付过成本的知识、操作与成果转成可重复使用的生产能力。复用对象**远不限于源码**：组件、实例化场景、脚本、命令、构建中间物、资产及其派生、测试和验收、配置、环境、决策、文档导航、诊断流程、人员/Agent 分工、失败记录都可能复用。

**本 Skill 的硬约束适用于所有受管理的软件/工程项目**，但由项目/任务路由**按需激活**，不是在每次聊天中强制展开所有参考资料。工程项目应在本地 `.agents/skills/engineering-reuse/` 或当前 Agent 真正支持的等价项目级 Skills 路径安装**版本固定的副本**，并在 `AGENTS.md` 和 `docs/agent/skills.md` 提供适用入口。参见 [项目接入](references/PROJECT-ADOPTION.md)。尚未安装/未合并，必须明确标 `NOT_INSTALLED`，不可把远程文档可读误报为已启用。

## 根原则：Reuse is an engineering loop, not a slogan

```text
当前真实需求 / 玩家或用户可观察结果
  ↓
复用探测：本工程 → 相邻项目/个人资产 → 成熟同构技术/源码 → 外部许可
  ↓
可用？── 直接消费 / 配置 / 组合 / 变体 / 复现已知方法
  │否
  ↓
已有两处真实重复？── 抽小组件 / 工具脚本 / 配方 / 样板 / 导航
  │否
  ↓
局部实现，记录再利用候选（不抢先造抽象）
  ↓
目标消费者实际接入 + 正向/失败/回退测试 + 权限/许可核查
  ↓
登记稳定入口与第二独立消费者，下一次任务优先再用
  ↓
回到实际产品交付（复用节时须真实测量，UNKNOWN 不猜）
```

**一开始先问：哪些东西以前已经做过？哪一种人类复用方式能让我今天少做一步？**

## 触发与边界

- **项目阶段**：软件/工程项目创建、既有工程接手、架构重构、功能开发、UI/资产流水线、测试构建、Agent协作、发布内测、异常诊断与文档导航，都要有至少一次**有界复用检查**；无具体重复点，不必做全仓检索。
- **实物复用/维护**：发现已有成熟能力时优先调用，而不是重写。复用是**工程资产的消费者行为**，不是“代码看起来相似”。
- **重大结构性改变**：适用时配合个人库 `agent-reference-gate`：先声明成熟参考对象，自主实施，在持久基线之前核对偏差；不是所有小Bug或创作过程的全局审批。
- **不适用于**纯闲聊、开放式文艺创作等没有工程交付的任务。游戏美术的工程加工和生产工具仍适用，但不规定角色/剧情的艺术创作方向。
- **项目真相和写权优先**：当前用户、平台、具体项目规则与 Owner/单写区始终高于共享 Skill。发现跨 Agent 资产只能读允许读的部分，必须在实际 Owner 下接入，不通过复用推导未获授权的媒体发行、数据或版权许可。

## 每次工程任务的轻量复用预检（R0，默认必须做，通常几十行读/搜索以内）

1. **确定真实交付**：功能/性能/玩家体验/缺陷的 Done 是什么？当前 HEAD、环境、写权、真实失败或已有 PASS 是什么？
2. **按任务类型找已有实物**：优先查现成函数/组件/类库/scene/SDK/原工具及命令、已产出中间文件、已验收测试/脚本、构建包、过去的工作流程和明确失败经验；使用项目 `AGENTS.md`、`docs/README.md`、代码引用和精确 SHA 定向路由。**检索不到≠不存在；检查真实索引/所有权/当前分支。**
3. **成熟方案对照**：项目内没有合格资产时，才按适用范围去个人资产库和官方/成熟同构开源项目；审查版本、维护、许可证和真实可用接口。不要复刻别的技术栈的整个框架。
4. **做最低成本适配选择**，顺序默认是：
   `DIRECT_USE → CONFIGURE → COMPOSE → VARIANT → REPLAY_RECIPE → EXTRACT_MINIMAL → BUILD_NEW`。
   不适用时写一句原因（接口/版本/安全/版权/身份/性能/规模），避免重复尝试失败路线。
5. **继续生产**：不要为了写清单停掉已就绪的功能工作。只记实际用到的源、消费者和结论，不建立“复用审批系统”。

## 当发现真实重复：抽取/自动化/沉淀（R1）

检查[工程复用全景分类](references/REUSE-MODES.md)中适用类别。不同问题可能该用 **配置、模板、命令录制、库封装、视图、示例数据、可重建产物、决策记录、技能/教程**，不是都抽成代码类。

抽取前问：**已有两个不同业务消费者吗？重复步骤稳定吗？下一位使用者能定位到吗？抽出后比直接实现成本低吗？**

- 两个不同真实消费者已有重复 → 抽取**最小公共变化点**，实现参数/输入/输出/依赖/失败回退/许可与所有权，留两处真正引用；先同一模块/仓库，跨项目使用被证实后再提升到个人资产库。
- 只有一个场景或需求差异极大 → 保持局部可用实现，最多留配方/说明，不提前造通用平台。
- 工具/重复人工操作 → 优先调用原有可执行脚本或组合它们（CLI/流程），验证非零退出和错误处理。**脚本真正跑过两类输入才算复用。**
- 媒体/数据/构建中间产物 → 保留父源、配方/工具版本、参数、成员 SHA、大小/帧/位置信息、消费者、权限与回退；区分不可再生源、贵重中间物、廉价可再生缓存，避免重复生产和泄露。见[中间产物复用](references/REUSE-MODES.md)。
- 反复失败的操作/工具限制 → 尽快追溯以前成功的可重放方法和实日志，复用经验/诊断路径。**不要把某工具不支持的操作重复 N 次后只提交 N 份失败报告。**
- 重复进入项目时需要全仓大搜 → 修最短导航入口、示例消费、真实当前状态和历史标签；按项目已有 Git+Docs+Agent，不用新建知识平台。

## 复用证据必须分级（R2）

| 级别 | 允许声称 | 不允许声称 |
| --- | --- | --- |
| `DISCOVERED` | 找到原资产+出处/适用性 | 已被当前产品使用 |
| `CANDIDATE` | 最小提取/配方/可复用样板存在 | 已达稳定复用 |
| `CONSUMED` | 至少一个真实业务消费者已调用，来源/测试明确 | 两个业务实例都通过 |
| `REUSED` | **两个不同真实业务消费者**实际使用，同范围安全/失败验证 | 仅两个单元测试或两次重跑 |
| `INTEGRATED` | 项目真实共享集成者在精确 HEAD 接入 | 未合并 Draft 就算主干 |
| `USER_VERIFIED` | 最终用户/玩家操作或与风险匹配的实际部署/GUI验收 | 作者预览/模拟/冷启足以代替用户验收 |
| `SHARED_BASELINE` | 经拥有者评审/合法发布为项目或跨项目复用入口 | 发现代码相同就自动全局安装/授权 |

**验收和来源同源**：记录 `source_sha → output_sha → consumer_sha → actual_test/exit → user's observed behavior`，未发生的层级标 `NOT_RUN/UNKNOWN`。现成旧版本 PASS 不自动继承到最新 HEAD。只有在至少三个**可比**交付单位上有前后时间和返工证据，才尝试量化速度收益；没有对照不说“提升30%”。

## 工程资产应如何被下一位 Agent 发现（R3）

- 最短可发现入口：代码/场景旁的说明、模块 project map、项目 `docs/README.md`、`docs/agent/skills.md`、被版本固定的 Skill、已有工具 `--help`、证据路径及引用场景。只更新**受影响的一个权威入口**，不要复制到十个 Wiki/JSON/PR 评论。
- 对可执行资产，留下**两个不同真实用例**、参数、限制/不适用案例、负例/回退、版本/权限和 Owner；可直接复用的脚本和模板优先于叙述。
- 复用中间物须附父源/产生方法/重建能力；昂贵且不稳定的输出才保留不可变字节；廉价缓存不为了“知识积累”全部上传。
- 失败与拒收要保存**避免下次重犯所需的最少信息**（当时环境、真实错误、不能复用的原因、下一种可行方法）。
- Agent/多 Worktree 的协作成果用 Git commit 和消费回执交接；启动子 Agent、发 Slack 与产生实物是三个不同状态。
- 每个工程 Campaign 完成前，问：**我刚完成的工作里有哪些值得被下一个任务复用？这项复用已经在下一个消费者身上发生了吗？**

## 最小报告合同（不为小改填表）

```text
Goal + current exact ref |
reused: asset/tool/process @SHA OR NONE(reason) |
reuse mode (direct/config/composed/variant/extract/recipe/decision/other) |
actual consumer(s) |
what work was avoided and what's still missing |
targeted verification, exit, fallback, rights |
next ready consumer / promotion status (or UNKNOWN)
```

**第一准则**：给下一位工程 Agent 一条经过验证的最短路径，而不是一大篇“以后应该复用”的规划。

## 按需扩展阅读

- [人类工程复用完整分类与案例](references/REUSE-MODES.md) — 代码、工具、素材、中间物、文档、经验、环境、团队、风险和业务能力；新领域先按类发现。
- [项目级安装与自检](references/PROJECT-ADOPTION.md) — 给软件/工程项目本地安装并路由；既有项目不破坏现有工作树。
- [成熟同构方案与来源](references/MATURE-REFERENCES.md) — Godot/Unity/GitHub/Bazel/SRE/Diátaxis/Agent Skills等，重大变动前引用适用的原始参考。
