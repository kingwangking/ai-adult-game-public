# W4 source pins and gate intake

Date: 2026-10-21

W4 branch: `codex/g08-w4-productization-20261021`

## Runtime source

| Evidence | Exact commit / state |
| --- | --- |
| W3 independently reviewed runtime source | `472aea6109f57c31059023213c749007f9fa9b39` |
| W3 PR #51 current head when W4 began | `1794dca1d407f82bfdba72d5d8516cd5356f5b1e` |
| Difference from reviewed source to W3 current head | Documentation/evidence only; `git diff --name-only 472aea6109f57c31059023213c749007f9fa9b39..1794dca1d407f82bfdba72d5d8516cd5356f5b1e` contains no `apps/rpg-godot` paths |
| W3 independent source review | At `472aea6109f57c31059023213c749007f9fa9b39`: no blocking findings; P1 `F-G08-51-01` closed |
| W3 PR state | #51 Open, Draft, Unmerged; W3 late-state GUI Save→OS exit→Continue remains Open / Not Verified |
| W4 initial source branch | This branch, initialized directly from W3 PR #51 head `1794dca1d407f82bfdba72d5d8516cd5356f5b1e` |

The incomplete W3 E4 GUI route is carried as an explicit product gap. W4 source work is allowed by the reviewed W4 plan because the independently reviewed W3 runtime source has no open P0/P1 source blocker; this does not accept W3 or waive W4's own GUI gate.

## Fixed product boundaries

- Existing Godot 4 / Game Host / Save / NPS only; Host remains authoritative.
- Player is 韩立; playable story remains CH0001–CH0099. Do not add chapters, Canon Events, future timeline facts, or novel-processing deliverables.
- No live/paid NPC calls, new executable dependency, or public release.
- No raw novel prose in this branch. Source adaptation and third-party production-media rights remain separate unresolved gates.
- Windows candidate is internal Debug only; PR remains Draft and unmerged.

## Reproducible source check

```powershell
git diff --name-only 472aea6109f57c31059023213c749007f9fa9b39..1794dca1d407f82bfdba72d5d8516cd5356f5b1e
git show -s --format=%H 1794dca1d407f82bfdba72d5d8516cd5356f5b1e
```

Re-run this relationship check against PR #51 if its head changes; do not silently advance W4's base.
