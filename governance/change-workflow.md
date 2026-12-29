# Change Workflow

Status: initial lightweight governance.

## Startup and bootstrap exception

The initial repository bootstrap may create and push the first commit to `main` (no earlier branch exists). This is the only direct-main exception.

跨角色派单、实际 Writer CLAIM/RELEASE/ACK、GitHub/Slack 协作只在 [唯一协作协议](github-slack-collaboration-protocol.md)定义；此处只负责 Git 变更流程。

长任务退出、工作树/证据/资产保全及资源回收按[任务退出与资源保全规程](cleanup-and-exit.md)人工核对；该规程不替代 Claim 协议或当前对象的授权。

## Normal development

1. Read `AGENTS.md`, current state, relevant product and architecture decisions.
2. Identify one demonstrable game/product behavior, small documentation change or explicit research question.
3. Use mature reference games/tools and existing source before proposing new infrastructure.
4. Work on a branch; record nontrivial Spec/Plan and concise acceptance evidence. Avoid overdesign.
5. Validate at the level actually affected: docs structure, code compile/tests, packaged playable game as applicable.
6. Open PR for independent review and explicit owner decision before merging. An explicit, scoped standing delegation from Owner may authorize the executor to merge after independent PASS and required checks; record its source and scope in the original Task/PR. Review must cover the final exact head and applicable base. A local independent reviewer is valid; web review is not mandatory. Do not bypass branch protection, expand scope, or treat planning PASS as implementation acceptance.
7. After authorized merge, record merge SHA and actual result in the originating Issue/PR and safely reconcile local/remote `main`. Update `docs/status/current-state.md` **only when** the merge causes a material milestone, project priority/phase change, significant blocker/risk or Owner product decision; ordinary commits/PR HEAD and local test results belong to the original Task/Evidence, not duplicated in the State snapshot.

## Guardrails

- Stop for a fundamental product-goal change, unapproved dependency/platform decision, distributed spending or destruction of repo/assets.
- Factual game-world authority belongs to the Game Host, never an Agent's generated answer.
- Never mark an AI output as accepted story/game state without the owning game rule/check.
- Preserve secrets, rights, age/consent safeguards, distribution-policy evidence and cost caps.
- A very small personal project needs not adopt enterprise process, dozens of merge gates, or generic infrastructure without validated need.
