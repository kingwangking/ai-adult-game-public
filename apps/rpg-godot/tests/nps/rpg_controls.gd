extends SceneTree
## Real inherited upstream Playground, physics input and NPS interaction coexist.
var passed := 0
var failed := 0

func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("RPG_PASS ", label)
    else:
        failed += 1
        push_error("RPG_FAIL " + label)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var level_scene: PackedScene = load("res://scenes/levels/playground_02.tscn")
    check("upstream playground real map loads", level_scene != null)
    if level_scene == null:
        quit(3)
        return
    var scene = level_scene.instantiate()
    root.add_child(scene)
    for _i in range(10):
        await physics_frame
    var player_nodes: Array[Node] = get_nodes_in_group("player")
    check("original RPG player spawns", player_nodes.size() > 0)
    if player_nodes.is_empty():
        quit(4)
        return
    var player: Node2D = player_nodes[0]
    var before: Vector2 = player.global_position
    check("original player has valid world position", before.is_finite())
    Input.action_press("move_right")
    for _i in range(20):
        await physics_frame
    Input.action_release("move_right")
    var after: Vector2 = player.global_position
    print("RPG_POSITION before=", before, " after=", after)
    check("upstream player movement from real input remains functional", after.distance_to(before) > 2)
    var conductor = scene.get_node_or_null("NPSConductor")
    check("NPS attached to inherited real playground", conductor != null)
    check("presentation can interrupt playable world", conductor.start_presentation("playground-test", conductor.sample_stages))
    check("original RPG freezes during stage", paused and conductor.active)
    conductor.abort_all()
    await process_frame
    check("RPG controls resume after aborted stage", not paused and not conductor.active)
    var earlier: Vector2 = player.global_position
    Input.action_press("move_right")
    for _i in range(12):
        await physics_frame
    Input.action_release("move_right")
    check("player still moves after returning to RPG", player.global_position.distance_to(earlier) > 1)
    scene.queue_free()
    await process_frame
    print("RPG_RESULT passed=", passed, " failed=", failed)
    quit(0 if failed == 0 else 2)
