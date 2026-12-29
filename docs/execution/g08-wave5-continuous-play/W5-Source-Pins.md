# G08-W5 Source Pins and Gate Intake

## Reviewed W4 source

- W4 PR: [#52](https://github.com/kingwangking/ai-adult-game/pull/52), Draft/Open/Unmerged; base is the W3 candidate branch.
- Exact latest W4 HEAD: `82427a06bdd6d9766f1a6b51199f26df4f074687`.
- Independent exact-HEAD review: [review-5595351474](https://github.com/kingwangking/ai-adult-game/pull/52#pullrequestreview-5595351474), technical outcome **P1 F-G08-52-01 CLOSED / NO BLOCKING FINDINGS**. The review was posted as COMMENT because the connected GitHub account is also the PR author; it is not represented as a second-account APPROVE.
- The W4 review reproduced the repaired 48-case matrix on a clean Windows clone, with 48 real exit codes captured, every ordinary case reporting `exit=0`, the real marker+exit-7 probe rejected, and missing exit rejected. It still leaves Owner GUI, rights and product acceptance open.
- W4's gameplay runtime source pin remains `f48278060f684ec57f5e9eb0fbf00031c49dcf2f`; the later W4 commits through `82427a0` repair the regression harness and add evidence, not gameplay runtime changes.

## W5 execution source

- W5 integrator branch: `codex/g08-w5-reviewed-base-20261021`.
- W5 starting HEAD: `a0557a9b4eecb9de5ec82275cd003f27e54dc548`, with exact reviewed W4 HEAD `82427a0` as an ancestor and W5 planning commits applied on top.
- The planning PR #53 remains Draft/Open. Its planning review permits execution conditionally after W4 source review; it is not a game implementation review.
- W5 source is internal development only. CH0001–CH0099 remains the story ceiling; no W6 implementation, novel processing, paid/live inference, merge or release is authorized here.

## Nonblocking review notes carried forward

- Review P2: the runner-contract probe previously assumed `$env:ComSpec` existed. W5 Integrator adds a validated `%SystemRoot%\System32\cmd.exe` fallback and a clear prerequisite error; the final W5 matrix will run with `ComSpec` removed to exercise the fallback.
- Evidence archives retain raw stdout lines including trailing spaces. Do not rewrite snapshots to make them pass source whitespace checks; scope `git diff --check` to changed source/docs or explain preserved raw output.
- PR #52 remains a source-quality gate only; W3 late-route GUI and W4 Owner product acceptance remain open/not verified.
