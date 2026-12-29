# G06-P1 native source-first implementation evidence (2026-10-17)

> **后续 P2 部分实现已接入当前 PR：** 原有 P1 技术记录保留，新增事实、各流程 3 个独立进程、真实 Level Host 集成、GUI 边界及开放 Gate 见 [P2-Report.md](P2-Report.md)。本文件中 `Host/Canon = No business state written` 是**P1 当时的事实**，不是 2026-10-17 P2 分支最新代码范围；当前 Host 可记录测试事件和 checkpoint 的持久 receipt，但**尚无正式 Quest/XP、关系状态或全程玩家验收**。

**Source:** `feature/g06-p1-native-nps-20261017` stacked on accepted-at-design-level **PR #26 HEAD `dac8688e9317a870b6e3a1b244399cc3ff535388`**. Parent PR #24 and selection PR #22 remain separate Draft/unmerged, not silently applied to main. This worktree is isolated; the user's existing `D:\Dev\Repos\ai-adult-game` checkout was not overwritten.

## Actual facts recorded

| Evidence | Result | Limit |
| --- | --- | --- |
| Original upstream `stesproject/godot-2d-topdown-template` SHA `ea95789514fe28532d4ed444bdd06a9d4cddad31` | 368 upstream tracked files retained in `apps/rpg-godot`; one temporary file `scenes/levels/lev5F7E.tmp` omitted and three files adapted, root MIT LICENSE preserved | Third-party graphic rights inventory still OPEN |
| Exact upstream independent native import | Godot 4.7.2 exit **0**, launch for 100 headless frames exit **0** | STDERR warnings/errors on image UID lookup and leaked resources, cannot call clean |
| P1 native import after adding NPS | Godot 4.7.2 import exit **0**, **no scripting compilation errors** from logged scan | Godot Editor GUI not manually operated |
| P1 actual upstream Level smoke | `res://tests/nps/smoke.gd`: **21 PASS / 0 FAIL**, exit **0** | Scene smoke only; no real save/crash/gameplay acceptance |
| Added fourth unfamiliar media Stage | `motion_stage.tscn` registered only via `conductor.tscn` PackedScene array | Functional code shows no medium type branches; authoring time not yet measured |
| P1 debug trigger | `Level.tscn` contains NPSConductor, F8 debug-mode entrance | Windows GUI F8 and camera/interaction appearance NOT PLAYTESTED |
| Host/Canon/game Save state | **No business state written by NPS** | Durable Host integration/receipts belong to G06-P2, NOT VERIFIED |
| AGI artwork/music/voice/video | **NOT PRODUCED** | Only procedural original WAV and native Scene art/test placeholders |

## Precise validation limitations

Godot exits with `ERROR: 1 resources still in use at exit` despite exit 0, and original upstream plugin gave several resource-UID loading warnings or errors. These were **not repaired or ignored as nonissues**, only recorded as separate open problems. Original third-party image/voice/animation asset rights also need an inventory and independent commercial review.

**NO claim of NPS Function Complete, standalone game complete, human aesthetic acceptance, AI-agent runtime, or PR merge.** Tests are real headless Godot scene tests; no mocked `21/21` count.
