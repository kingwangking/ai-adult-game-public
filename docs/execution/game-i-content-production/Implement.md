# Implement

恢复入口：读本目录 Documentation，再 git status/当前验证进程。只有本任务新建的验证进程可退出；不操作旧 PID 10708/43392，不覆盖脏 capture-game-window.ps1。

原始摩擦：Bridge 同时维护 EVENT_SCENES、EVENT_MAPS、PERFORMANCE_EDITIONS 和 home 的特殊场景分支；新增表现绑定需要改共享脚本。MapSpace 只服务两张固定边界地图；舞台有局部 Scene 但未统一可发现的内容生产入口。实际改动和测量随实现记录。

实现结果与精确证据见 [Documentation](Documentation.md)。事件登记、路由/回看元数据、score、地图profile已资源化；原有消费者迁移，新A/B地图和隔离新事件实际运行。复用现有Godot Resource/PackedScene、World/Transfer、Host/Save/NPS与回归器，无新依赖。工具成功要求唯一回执、真实退出码及无意外诊断。修复经过实走发现的碰撞挡路、命名空间身份冒用和跨地图无效回看；新机制仍需局部程序扩展。
