# Application Sources

游戏应用源码

当前游戏工程是 [`rpg-godot/`](rpg-godot/)。该目录包含 Godot RPG 源工程；不再处于“尚未选择引擎”的 bootstrap 状态。

- 工程、工具与运行验证入口见[开发导航](../docs/development/README.md)。
- 项目当前结构与产品/实现边界见[项目真实视图](../governance/project-view.md)。
- [`rpg-godot/README.md`](rpg-godot/README.md) 是引入的上游 Godot 2D Top-Down Template 使用说明，不是本项目的 GDD、发行规范或验收标准。

不要默认引入 `ai-character-runtime`；如需采用，须先有明确的产品/架构决定及相应授权。旧的未选引擎占位版本可在 [bootstrap 初始提交 `276c5504`](https://github.com/kingwangking/ai-adult-game/blob/276c5504d30ab9bc4fbb97b90b6c90965f95df42/apps/README.md) 追溯；[Bootstrap 历史索引](../docs/development/bootstrap.md)提供背景说明。
