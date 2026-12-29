# G08-W5 Performance Baseline and Measurement Plan

## Carried W4 measurements

The W4 packet measured a Windows 10 Pro 19045 machine with an i7-8750H, 31.9 GiB RAM, GTX 1050 Ti, 1920×1080 display and Godot 4.7.2. The 48-case headless matrix median was 1,545 ms (range 1,453–1,716 ms); this is suite runtime, not game frame rate. A 30-minute NPS soak completed 1,727 cycles over 1,800.472 seconds, with node/audio counts 7/7/7 and 0/0/0, maximum cycle 280 ms, and shutdown logged 2 ObjectDB plus 1 resource-in-use notices. W4 did not measure actual GUI FPS or process memory.

## W5 method

Use the same machine and display where possible, record exact OS/Godot/build and profile identity, and sample the actual packaged GUI in map, combat and NPS scenes. Record per-scene frame-time distribution and FPS, process working set/private bytes, input-to-visible-response delay, node/audio counts and warnings over a repeatable route. Run the planned soak only if time permits and report its actual duration/cycle count. Do not use headless timings or implausible memory readings as gameplay performance.

## Current W5 status

No W5 GUI performance measurement is claimed yet. Final report must use `NOT MEASURED` for any metric without a recorded capture and reproducible method.
