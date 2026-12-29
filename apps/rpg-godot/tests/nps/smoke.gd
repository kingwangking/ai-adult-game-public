extends Node
## Isolated native Godot regression: four different Stage scenes on original RPG Level.
## Runs as a scene so project autoloads such as Globals exist while conductor/stage
## scripts are compiled. A bare --script SceneTree entry point cannot resolve them.

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")

var passed := 0
var failures: Array[String] = []
var checkpoints: Array[String] = []
var terminal_outcome := ""

func check(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("NPS_PASS ", label)
    else:
        failures.append(label)
        push_error("NPS_FAIL " + label)

func wait_for_stage(conductor: NPSConductor, expected_index: int, required_child: String, max_frames: int = 120) -> bool:
    for _i in range(max_frames):
        await get_tree().process_frame
        if conductor.stage_index == expected_index and is_instance_valid(conductor.current):
            if conductor.current.get_node_or_null(required_child) != null:
                return true
    return false

func wait_for_inactive(conductor: NPSConductor, max_frames: int = 120) -> bool:
    for _i in range(max_frames):
        await get_tree().process_frame
        if not conductor.active:
            return true
    return false

func finish_failed_run(conductor: NPSConductor) -> void:
    conductor.abort_all()
    await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
    print("NPS_SMOKE_RESULT passed=", passed, " failed=", failures.size())
    get_tree().quit(2)

func _ready() -> void:
    call_deferred("_run")

func _run() -> void:
    var level_scene: PackedScene = load("res://scenes/levels/Level.tscn")
    check("upstream RPG Level parses", level_scene != null)
    if level_scene == null:
        get_tree().quit(3)
        return
    var level = level_scene.instantiate()
    get_tree().root.add_child(level)
    for _i in range(3):
        await get_tree().process_frame
    var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
    check("NPS scene integrated into original RPG Level", conductor != null)
    if conductor == null:
        get_tree().quit(4)
        return
    conductor.observed_checkpoint.connect(func(id: String) -> void: checkpoints.append(id))
    conductor.ended.connect(func(_event: String, outcome: String) -> void: terminal_outcome = outcome)
    check("four distinct author-owned stages registered", conductor.sample_stages.size() == 4)
    check("player world initially unpaused", not get_tree().paused)
    var presentation_started := conductor.start_presentation("smoke_approved_event", conductor.sample_stages)
    check("presentation begins", presentation_started)
    if not presentation_started or not is_instance_valid(conductor.current):
        finish_failed_run(conductor)
        return
    check("presentation uses world pause while showing stage", get_tree().paused and conductor.active)
    check("stage 1 is letter and readable Chinese", conductor.current.get_node("Words").text.contains("朱印"))
    conductor.current.get_node("Inspect").emit_signal("pressed")
    check("calligraphy inspection is internal and emits checkpoint", checkpoints.has("inspect_seal"))
    conductor.current.get_node("Next").emit_signal("pressed")
    var audio_ready: bool = await wait_for_stage(conductor, 1, "Sound")
    check("stage 2 is audio-only", audio_ready)
    if not audio_ready:
        finish_failed_run(conductor)
        return
    check("original authored audio started", conductor.current.get_node("Sound").playing)
    conductor.current.get_node("Pause").emit_signal("pressed")
    check("music can be paused independently", conductor.current.state == "paused")
    conductor.current.get_node("Pause").emit_signal("pressed")
    check("music resumes independently", conductor.current.state == "playing")
    conductor.current.get_node("Next").emit_signal("pressed")
    var comic_ready: bool = await wait_for_stage(conductor, 2, "PanelC")
    check("stage 3 is native comic panels", comic_ready)
    if not comic_ready:
        finish_failed_run(conductor)
        return
    conductor.current.get_node("Inspect").emit_signal("pressed")
    check("comic inspection checkpoint works", checkpoints.has("inspect_panel_three"))
    conductor.current.get_node("Next").emit_signal("pressed")
    var motion_ready: bool = await wait_for_stage(conductor, 3, "Motif")
    check("fourth motion Stage loaded without Conductor medium branches", motion_ready)
    if not motion_ready:
        finish_failed_run(conductor)
        return
    check("motion has an active local tween", conductor.current.animation != null)
    conductor.current.get_node("Pause").emit_signal("pressed")
    check("animation independently pauses", conductor.current.state == "paused")
    conductor.current.get_node("Pause").emit_signal("pressed")
    conductor.current.get_node("Next").emit_signal("pressed")
    var presentation_ended: bool = await wait_for_inactive(conductor)
    check("presentation ends after final Stage", presentation_ended)
    if not presentation_ended:
        finish_failed_run(conductor)
        return
    check("RPG input/world pause restored", not get_tree().paused and not conductor.active)
    check("terminal presentation result distinct from Host Canon", terminal_outcome == "completed")
    check("world Scene remains intact", is_instance_valid(level) and level.get_node_or_null("GameCamera2D") != null)
    # Separate rerun verifies non-complete lifecycle and safe cleanup.
    conductor.start_presentation("smoke_abort", conductor.sample_stages)
    conductor.abort_all()
    await get_tree().process_frame
    check("abort restores normal world", terminal_outcome == "aborted" and not get_tree().paused and not conductor.active)
    print("NPS_SMOKE_RESULT passed=", passed, " failed=", failures.size())
    level.queue_free()
    await get_tree().process_frame
    await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
    get_tree().quit(0 if failures.is_empty() else 2)
