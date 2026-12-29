# Project Adoption — 工程项目必须安装的 Engineering Reuse Skill

> Owner 2026-10-25：所有**受管理的软件/工程项目**在项目级必须有工程复用 Skill。此要求是个人工程治理制度，不适用于开放式纯创作项目，也不代表任何未装好的项目已经安装成功。Scope/rules/project-owned paths 仍由项目和用户批准。

## 1. 何时必须检查与安装

- **新建工程**：项目最初建立 `Git+Docs+Agent` 与 Skill Selection 时，同时安装 `engineering-reuse`，作为该工程项目的最小核心工程 Skill。
- **既有工程第一次接手或实质开发**：核实际已安装 Skills，优先复用同名且来源可信/版本足够的能力；若不存在就安装，不能因其它 Skills 已存在而省略。
- **不同于“所有文件/任务都加载整套指令”**：对纯对话、艺术创作不触发。工程中的功能实现、组件维护、工具、数据/媒体加工、测试、构建、调试和文档结构发生实质变更时按需触发；每次只做有界 R0 复用检查。
- **版本升级**：从确切 Git SHA 审查差异、必要时更新项目副本，不能引用浮动的远程 main 作为唯一执行配置。

## 2. 推荐的项目落盘方式

```text
<engineering-project>/
  AGENTS.md                         # 一句话：何时调用此Skill及权限边界
  docs/
    agent/skills.md                 # name, source ref, installed path, version, owner, status
  .agents/
    skills/
      engineering-reuse/
        SKILL.md
        references/
          REUSE-MODES.md
          PROJECT-ADOPTION.md
          MATURE-REFERENCES.md
```

- **首选项目级副本**：从 `kingwangking/personal-assets` 中选**具体已审 Git SHA**，通过已有安装器或安全的文件复制安装，便于各独立 Agent/Codex 不依赖远程可用性。**不要把单个远程链接当“已安装”**。
- 若执行器实际只支持 `.codex/skills/` 或其它项目 local Skills，使用该执行器证实的可读目录，同时在 `docs/agent/skills.md` 注明原因、适用范围和版本。
- 尽量 **vendor-neutral**：Open Agent Skills `SKILL.md` 格式为可移植源；项目原 CODEX/HOST/Godot 工具文档继续归其 Owner。复制的是复用方法，不复制个人资产库的全部历史项目事实。
- 不应使用未经许可的自动更新任务、软链接到用户私有目录、暴露私有 token 的安装脚本或在项目根粘贴完整 Skill 内容。

## 3. 安装操作

**有本地克隆的推荐做法（在有权限的 Codex/本地工程执行）：**

1. `git -C <personal-assets> rev-parse HEAD` 记录一个**实际提交**，确认内含本 Skill 并且来源/内容已审。
2. 核项目 `AGENTS.md`、`docs/agent/skills.md`、项目模块Owner；先确认没有一个已经安装且独占本工作流的同名 Skill。
3. 用自带的离线安装脚本（或 Agent 自身可信安装器）执行`python <personal-assets>/skills/engineering-reuse/scripts/install_project.py --project <project-root> --apply`。默认不覆盖已有不同内容的安装；如确需升级先 Review diff，然后显式 `--update`。
4. 在项目 `AGENTS.md` 加 **简短路由规则**，例如：
   ```md
   Managed engineering changes: apply project-local `.agents/skills/engineering-reuse/SKILL.md`
   for bounded reuse discovery before implementation, and promote only actual
   reused assets with real consumers. Follow project Owner/Host/rights boundaries.
   ```
5. 在 `docs/agent/skills.md` 记录项目版号、来源仓库+**精确commit**、安装目标、选择理由、已有 skills 的重叠/单Owner、是否已通过真实功能消费检查。
6. 在项目合法分支提交安装及导航更新、Review，不越权改别人占有的 shared Agent/Host/Save/code 文件。按产品工作线继续，安装不应将其它安全功能开发全面冻结。

**源克隆暂不可用**：只记录 `INSTALL_BLOCKED_SOURCE_UNAVAILABLE` 并附源 Git URL/SHA/所需权限，继续可独立进行的工程工作；待下次具备工具再安装。不要宣称已安装，也不要打开危险沙箱权限或额外付费。

## 4. 安装后的三项必验

1. **格式与可发现性**：安装目录存在 `SKILL.md` 且 YAML frontmatter 的 `name: engineering-reuse`、`description` 有效；支持该格式的 Agent 可以从项目 scope 列出/路由；项目 AGENTS 和技能清单可以找到这个文件。
2. **实际开发使用**：一次当前工程真实任务能查到**一个已验证的旧成果**（可能是源码、CLI、正确工具操作、构建产物、测试或失败记录），直接复用或标明确实不适用的理由。仅加载 Skill 不算成果。
3. **可复用沉淀**：至少两个不同实际业务消费者用同一个组件/脚本/配方，或一个旧成功操作成为可重放 How-to 并在下一任务证实节省查找。没有消费者时仅候选。

## 5. 项目级保持 Skill 可用，而不是持续制造规则

- 项目 `docs/agent/skills.md` 是**安装事实**，不是个人资产库资产登记的替代品。
- `AGENTS.md` 只保留激活条件/权限边界，不贴完整 37类清单；在用户/Agent 有任务时才打开相应 references。
- 项目版本可稍后再升级：只有真实消费者需要新功能或旧 Skill 产生可复现问题才同步新的精确 SHA。
- 独立工程 Agent 对非自己写区的 `AGENTS.md`、`docs/agent/skills.md` 提供补丁/PR，具体 Owner 单写集成。Slack/聊天通知不等于项目已安装。
- 若项目已有完全同构的 approved Skill，Owner 可以做 `EQUIVALENT_IMPLEMENTATION_ACCEPTED` 的证据性登记，但**不能因此丢失工程复用核心步骤**。这是避免两个同义 Skill 争夺一类任务的兼容出口。
- 项目完成一次实地导入前本共享 Skill 本身维持 `candidate`，即使 Owner 已规定安装；**Required 与 Verified 是两个不同维度**。

## 6. AI 游戏首个实际迁移的硬证据例子（动态值不进入 Skill 根指令）

用于 `kingwangking/ai-adult-game` 的示范：已有 `FRMPrivateArtLoader`、`FRMPrivateArtBundleLoader`（隐潭、隐峡、村庄）、`FRMCinematicArt`、原 Windows 工具/正常角色移动经验与 DOT 中间 mask/配方；GAME-R 已证明组件和进程脚本两消费者有价值，但是否完成 Skill 安装与新版同源玩家连续 GUI 路线 **另行核证**。项目侧 Owner/GAME-I 安装时记录在自己的 `docs/agent/skills.md`，不把游戏完整状态写到个人资产库。

## 7. 安全的安装状态值

`NOT_INSTALLED` / `INSTALL_REQUESTED` / `INSTALLED_UNVERIFIED` / `SKILL_DISCOVERABLE` / `USED_IN_REAL_TASK` / `OWNER_APPROVED_PROJECT_BASELINE` / `INSTALL_BLOCKED(reason)`。

禁止仅凭“personal-assets PR 存在”标记为 `INSTALLED`；也禁止在安装完一个 Skill 后宣称项目整体工程复用能力提高百分比。
