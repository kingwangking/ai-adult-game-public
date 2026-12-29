# GAME-I 高质量工程状态 — Spec

工作包导航：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation/当前评估](Documentation.md) · [执行目录](../README.md)

Status: DELIVERED_FOR_REVIEW · 2026-11-05 · Owner要求读取“高质量工程状态”聊天，对照成熟游戏项目，确定本项目状态并纳入GAME-I规范和目标。标准/评估已形成，工程目标仍部分达成；独立Review/Owner合并待办。

基线origin/main dea9752abc73706995200b4088668146028832f7；独占分支codex/game-i-engineering-quality-20261105。用户聊天引用是理念输入，不是外部工程事实或行业标准；其六维模型须经项目事实与成熟来源校准。角色治理沿COMMON §3A及GAME-I，不另写一套通用Agent规则。

目标：建立项目适配的质量目标、当前差距和持续执行规则，使可预见的同类内容变化主要进入输入与组合，新机制经清晰扩展边界实现，产品正确性、可验证性、可理解性与实际成本同时受控。

Done：D1完整读取引用聊天并区分理念/事实；D2至少三个成熟游戏项目的一手资料和Godot原生机制对照，明确适用与差异；D3六维目标各有可检查条件，当前main/候选/未知分开；D4稳定目标落在开发规范，GAME-I只路由及规定执行责任，当前差距落Task/Evidence；D5链接/范围/参考门复核、受控提交和可审PR。标准落地不等于工程目标已实现或独立Review已通过。

范围：GAME-I角色规则、开发规范/导航、本执行包；Owner后续要求复核导航，补充文档总导航、执行目录及程序生产入口的相关链接。保护主工作树、#167候选、未提交工作和旧进程；不改运行程序、GDD、正式艺术、共享COMMON、个人资产库或部署平台。核心/局部代码修改量与配置量都不能代替产品质量。不给未经测量的效率百分比，不创造行业成熟度等级或新审批层。合并/发布仍由Owner决定。

预先声明Reference Targets：Godot Scene/Resource/VCS（平台承载）、Wesnoth真实campaign WML/Lua（内容/机制边界）、Cataclysm-DDA JSON继承及迁移（内容维护/兼容）、OpenRA mod manifest/traits（组合输入与制作接口）。只借鉴同构责任，不迁技术栈、不复制WML/MiniYaml或导入第三方代码/素材。个人资产路由：project-governance.baseline、project-understandability、software-engineering.execution-model及agent-reference-gate；项目engineering-reuse 1.0.0适用。
