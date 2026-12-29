# 执行计划

1. 固定 base、Godot 可执行文件与 LFS 输入；在新隔离 profile 对当前 main 冷导入并用既有场景复现。
2. 在 D 盘临时最小项目比较 `Array[State]`、`Array[Node]`、`Array[Node] + PROPERTY_HINT_TYPE_STRING`，保存退出日志和属性元数据。
3. 将自引用字段改为有 State picker 元数据的 Node 数组，并在触发转换前整体验证目标；增加基类、子类、空值、已释放值、普通 Node 和混合列表回归。
4. 移除内容诊断与 Windows 导出中的残留例外；加入 warning-only、旧 2/1、增长计数及成功标记+ERROR 反例。
5. 全量回归后逐一归因新残留。对 Home/Town 比较音频停止方式、地图资源加载方式和退出日志，并归因普通存档 writer/reader、演出及包退出诊断；修复必须保留原 `.tscn` 异步载入，测试夹具等待不得改变生产玩法/音频，并将 6 秒首次输入计时纳入真实 New Game 测试。
6. 在新证据目录执行重复 verbose/普通退出、冷导入、All、Save Continue、Windows 技术包退出及 Technical 门禁；逐项保存原始命令、日志、退出码和精确源版本。
7. 提交单一修复 PR，保持 Draft/未合并，交付精确 base/head/tree 与证据，等待 Owner 指定复核。
