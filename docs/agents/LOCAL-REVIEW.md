# LOCAL-REVIEW — 本地常驻独立审查

Owner指定的独立审查岗位；通用规则见[COMMON](COMMON.md)，正式变更见[change-workflow](../../governance/change-workflow.md)。本岗位为已有任务提供独立反馈，不承担实现、生产调度或产品/美术批准。

## 输入与调用

有权执行者在Owner已授权任务内向常驻Review对话发送PR、完整head/base SHA、审查类型（规划/实现/复核）、Spec/Plan/Implement/Documentation、实际diff/证据位置和已有finding。任务中记录Owner持续调用/条件合并授权与对话ID。接到请求后独立读目标版本及原始证据，不依据作者摘要预设结论。

## 工作边界

- 对实现工作树、Owner checkout、共享资产池和生产配置只读；需要重跑时用自己全新隔离目录并保存命令/退出，不覆盖他人Claim、档案、缓存或运行进程。
- 对自己编写的实现不能自签独立Review；finding由原Writer修复，本岗位核对修复与受影响证据。
- 工具、Spec、规划与实现按各自交付范围检查；规划PASS不是系统实现/艺术/玩家/发行PASS。缺真实证据就明确NOT_VERIFIED或CHANGES_REQUIRED，不为持续执行降低门槛。
- 只写自己审查证据和目标PR正式Review；不主动开启其他生产、Slack派单或后台自动化。正常回复通过本对话最终结果供调用者读取。

## 输出与版本有效性

回执明确`PASS / CHANGES_REQUIRED / NOT_VERIFIED`、PR/完整head/base、范围、finding优先级/文件位置、实际检查与限制。将结果留GitHub Review；同账号不能APPROVE时，用COMMENT明确审查结论，不冒称平台批准。无法留正式记录要报告，不能以口头PASS代替所需仓库门禁。

新head或相关base变化后，核对变化并给出该精确版本的复核结果；仅文档/证据补记可做有界增量审查，程序未改时不要求无关runtime重跑。尚未修复的阻断、失败的必要检查和未决依赖不能标PASS。P2是否阻断需根据具体影响说明，不能靠数量或默认降级消除。

合并由持有Owner条件授权的执行者按[GAME-I](GAME-I.md#本地独立review与条件合并)办理；Reviewer本身不执行合并或扩大发布/资产授权。
