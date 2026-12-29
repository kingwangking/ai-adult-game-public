# RPG 内容生产接入 — Spec

Owner 2026-11-04：用旧资产实际走新事件、地图与演出接入，消除重复手工核心修改，向本项目游戏类型级生产引擎推进。基点 #161 / 941a71e89396cfe137f2b032b16ed61d5dd43367，main 31c3b130 已包含；沿用既有工作树并保留原未提交捕图脚本。

目标类型：Godot 2D 探索/交互 RPG + 离线多模态演出，Host 唯一拥有结算。类型级能力指相同机制的新内容可通过有验证的 Resource/Scene 与工具接入；新玩法/新结果规则仍由程序实现和审查，不承诺任意游戏零代码。

Done：实际完成旧资产内容接入样例，分别记录事件登记、地图配置、演出资源和素材替换所需文件/核心修改；将稳定重复点移至资源/局部组合并实际消费；提供可执行接入/预检入口、错误定位、正常及错误输入验证；现有 Host 一次结算、回放只读、Save兼容和地图控制权无回归；保留真实原生验证证据；独立审查后更新 #161。

设计依据：当前 SRS、CH1–10 O01–O09 及 NPS 合同。旧资产仅技术验证，不新增原著事实、奖励或正式编排，不恢复 OPEN-C 试验。不得把迁移既有事件谎称新 Canon，不把隔离技术样例冒充正式地图上线。

成熟参考目标：Godot 原生 Resource/PackedScene 的数据与行为分离、独立场景组合（https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html）；现有 NPS Architecture/AuthoringModel/ProgramReadyIntegration。使用原引擎与工具，不另造编辑器、DSL 或资产服务。
