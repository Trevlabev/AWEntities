extends SceneTree
var failures = 0
func check(ok: bool, label: String) -> void:
    print(("PASS " if ok else "FAIL ") + label)
    if not ok: failures += 1
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var m = load("res://scenes/Main.tscn").instantiate()
    root.add_child(m)
    await process_frame
    m.start_case()
    m.state.choose("AWE-004")
    m.state.g.flags.deployed = true
    m.state.g.flags.astralAccess = true
    m.state.visit("astral")
    m.state.g.x = 21
    m.state.g.y = 10
    m.load_map()
    await process_frame
    var p = m.world.get_node("Objects/Point_wild110")
    check(p.get_script() != null, "rig attached to existing map point")
    check(p.host == m, "reduced-motion host found")
    check(p.pieces.size() == 4, "four rig cutouts instantiated")
    check(p.get_meta("point").id == "wild110", "interaction metadata retained")
    p.set_process(false)
    m.reduced_scene_motion = false
    p._process(1.0)
    check(abs(p.pieces[0].rotation) > 0.01 and p.pieces[0].rotation * p.pieces[1].rotation < 0.0, "wings articulate in opposite directions")
    check(p.pieces[0].texture != null and p.pieces[3].texture != null, "rig textures loaded")
    m.reduced_scene_motion = true
    p._process(0.1)
    check(is_zero_approx(p.clock) and is_zero_approx(p.pieces[0].rotation) and is_zero_approx(p.pieces[1].rotation), "reduced motion restores neutral pose")
    m.queue_free()
    await process_frame
    quit(failures)
