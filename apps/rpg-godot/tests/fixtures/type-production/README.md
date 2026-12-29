# M0 compatibility inputs

Generated from source `540274dbd47264f6b8dce23e1655cd8ed11add2b` by the existing normal-save and presentation recovery process runners on 2026-11-04. These are isolated synthetic test saves, not Owner progress.

- `old-world.tres`: normal player Save and fresh-process read.
- `old-checkpoint.tres`: pending formula-assessment, stable cue `formula_assessment_han`.
- `old-completed.tres`: committed assessment after byte-identical read-only replay.

Source receipts: `D:/Dev/Repos/_verification/type-production-20261104/m0-normal-save` and `m0-saves`. Checkpoint SHA256 `926EA2E59B74FA294515F628F6E95191456C222A9B633F49F47B67DB6A47BC6C`; completed SHA256 `E53B7F16CFCBF681C8685717EE753D8DE8DE19CD5FD477AD24085952D00E8880`.

Tests load these read-only and write copies into an isolated profile. Never replace a real save slot with them.
