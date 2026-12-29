# W4 performance baseline

Status (2026-10-21): **PARTIAL, exact integrated runtime `f482780`**. The test host is recorded below. This update separates measured headless/process data from GUI title startup, frame timing, and Owner observation; it does not infer the latter from test counts.

## Capture protocol

Use the pinned Godot 4.7.2 Windows x64 executable and a clean copy of `apps/rpg-godot` at the exact source SHA. Record Windows build, CPU, RAM, display mode, GPU/render driver, power profile, Godot version, source SHA, profile isolation, and whether the process is GUI/headless. Run at least five cold starts and five warmed starts; report median and range. For representative map and NPS cycles, sample frame delta, process working set, audio player count, scene-node count, and error logs before and after 20 repetitions. A 30-minute technical soak is a separate W4-E item.

## W4 baseline table

| Measurement | Baseline source | Method | Result |
| --- | --- | --- | --- |
| Godot version | W3 runtime base | `Godot_v4.7.2-stable_win64_console.exe --version` | `4.7.2.stable.official.ed1daf0bf` |
| Cold first-import duration | W3 runtime base `1794dca` | Clean `apps/rpg-godot` copy with `.godot` absent; headless editor import; one sample | 15.995 s, process exit 0, cache created |
| W4 cold import and native suite | Runtime `f482780`; reliable exit capture fix `72e478f6ea4f53b18ff49aeb649a34dc82f06746` | Harness copied without `.godot`, checked absent, imported once, ran all 48 cases on that same copy; direct .NET process wait/exit capture | Exit 0; **48/48 pass, 48/48 exit codes captured as 0, 0 missing**; real marker+exit-7 and null-code contract negatives pass; [summary and 100 process logs](evidence/p1-exit-capture-20261021/README.md); no script/parse/failed-resource-load error matched |
| Environment map-art crop checks | `26e6877` map-art integration (unchanged through `f482780`) | Normal-renderer SubViewport capture of manually offset art nodes, 640×360; no world camera or player | 6/6 output/difference checks; 24,898 distinct pixel samples. This does not verify camera framing or full-game GUI acceptance; [evidence](evidence/w4a-art-20261021/README.md) |
| NPS cleanup short cycle | `f482780` | 12 existing stage skip/cleanup cycles in headless runner | 0.535 s; root node count 7→7; audio nodes 0→0; max cycle 93 ms; pass |
| Packaged export headless startup | `f482780` | Five consecutive EXE starts from extracted isolated-profile ZIP, `--headless --quit-after 120`, wrapper+process stopwatch | Median **1,545 ms**, range **1,453–1,716 ms**, all exit 0; this is not GUI window startup. [Samples](evidence/w4-validation-20261021-f482780/packaged-headless-startup.json) |
| GUI title and Continue startup | W4 Windows Debug package | Five cold + five warm starts with visible real window | **NOT MEASURED** |
| Frame time/FPS and gameplay process memory | Han village + Shenshou Valley | Representative visible game route and OS/Godot counters | **NOT MEASURED**; no arbitrary FPS pass claim |
| Headless soak working set | `f482780` NPS lifecycle process | Windows `Get-Process` / WMI sample | Excluded: ~5.1 MiB working set and ~1.1 MiB private bytes for Godot were judged implausibly low for memory evidence |
| 30-minute technical lifecycle soak | `f482780` | Repeated existing departure/admission NPS start→skip→cleanup, one cycle/sec, node/audio counters, elapsed time | **Completed:** 1,727 cycles / 1,800.472 s; nodes baseline/max/final 7/7/7; audio 0/0/0; max cycle 280 ms; failed=0, process exit 0. Shutdown still reports 2 ObjectDB instances and 1 resource in use; [progress/final log](evidence/w4-validation-20261021-f482780/nps-soak-progress.txt) |

### Cold import environment and finding

Measurements ran on Windows 10 Pro `10.0.19045`, Intel Core i7-8750H (6 cores / 12 threads), 31.9 GiB RAM, NVIDIA GeForce GTX 1050 Ti at 1920×1080; the active display also reports an Oray virtual display driver. Headless test/startup data is not a GPU or visual baseline. The final 48-case summary and logs (and the earlier 46-case intermediate run) are in [the W4 integrated validation packet](evidence/w4-validation-20261021-f482780/README.md).

The W3 intake first import exited 0 and created `.godot`, but raised an inherited `DMCodeEdit` nil-times-float script error and failed to load addon art before import. W4-E commit `ff32456` now defers the Dialogue Manager main view until imports finish, uses an editor-theme icon during first import, and handles absent font theme overrides. A new clean-copy first import exited 0, created `.godot`, and had no script/parse errors or failed resource loads. Godot still reports invalid-UID text-path fallbacks and exit-time ObjectDB/resource warnings; these remain visible in the captured log. This result does not measure GUI startup or runtime performance.

The package manifest and final ZIP/EXE hashes are in the W4 validation packet. The exported Debug template does not support `--scene` overrides, so process-level Save/Continue/replay is validated on the imported source project but not from the shipped EXE. No universal 60 FPS target is asserted. Do not mark the memory, GUI, packaged Save/Continue, or Owner product gate complete without reliable measurements/interaction evidence.
