# godot --headless --script res://tests/smoke.gd -- --touch
extends SceneTree

var game
var failures := 0

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    if not ok:
        failures += 1
        push_error(label)

func finger(index: int, point: Vector2, down: bool) -> void:
    var touch := InputEventScreenTouch.new()
    touch.position = point
    touch.index = index
    touch.pressed = down
    root.push_input(touch, true)

func drag(index: int, point: Vector2, delta: Vector2) -> void:
    var motion := InputEventScreenDrag.new()
    motion.position = point
    motion.relative = delta
    motion.index = index
    root.push_input(motion, true)

func run() -> void:
    game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    game.academy.start()
    await process_frame
    await process_frame
    if not game.mobile_mode:
        push_error("Use -- --touch")
        quit(1)
        return
    var center: Vector2 = game.stick.get_global_rect().get_center()
    finger(0, center, true)
    drag(0, center + Vector2.UP * 38, Vector2.UP * 38)
    check(game.player.stick_input.y < -0.4 and game.player.stick_input.y > -0.6, "analog speed")
    finger(1, Vector2(890, 320), true)
    drag(1, Vector2(990, 320), Vector2(100, 0))
    check(game.player.camera_yaw < -0.5, "simultaneous rotation")
    drag(1, Vector2(990, 180), Vector2(0, -140))
    check(game.player.camera_tilt < -0.3, "look up")
    finger(1, Vector2(990, 180), false)
    check(game.player.stick_input.y < 0, "walk after rotation")
    finger(0, center, false)
    check(game.player.stick_input == Vector2.ZERO, "released")
    finger(0,center,true)
    var tap: Vector2 = game.journey.action.get_global_rect().get_center()
    finger(1,tap,true)
    finger(1,tap+Vector2.UP*200,false)
    check(not game.journey.sheet.visible, "release outside cancels")
    finger(1,tap,true)
    finger(1,tap,false)
    check(game.academy.book.visible, "action with second finger")
    game.academy.leave()
    check(game.player.stick_input==Vector2.ZERO, "modal stops movement")
    tap = game.journey.cancel.get_global_rect().get_center()
    finger(1,tap,true)
    finger(1,tap,false)
    finger(0,center,false)
    check(not game.journey.sheet.visible, "cancel by touch")
    for press in range(2):
        tap = game.interface_toggle_button.get_global_rect().get_center()
        finger(0,tap,true)
        finger(0,tap,false)
        await process_frame
        check(game.interface_panel.visible==(press==0), "toggle details")
    for stage in range(8):
        game.stage_index = stage
        game._update_stage()
        for frame in range(18):
            await physics_frame
        check(game.player.is_on_floor(), "ground at %d" % stage)
        game._toggle_interface()
        await process_frame
        await process_frame
        check(game.interface_panel.get_global_rect().end.y <= root.get_visible_rect().end.y, "panel at %d" % stage)
        game._toggle_interface()
    game.stage_index = 1
    game._update_stage()
    game._update_tawaf_tracker()
    game.player.position = Vector3(0,0,15)
    for i in range(100):
        game.player.position.x = 2 if i % 2 == 0 else 0
        game._update_tawaf_tracker()
    check(game.tawaf_laps == 0, "no laps from rocking")
    game.player.position = game._stage_spawn_position()
    game._reset_tawaf_tracker()
    game._update_tawaf_tracker()
    for i in range(1, 7 * 128 + 1):
        var a := -PI/4 + TAU * i / 128.0
        game.player.position = Vector3(sin(a), 0, cos(a)) * 15
        game._update_tawaf_tracker()
    check(game.tawaf_laps == 7, "seven laps")
    game._set_practice_mode("sai")
    game._update_sai_tracker()
    for i in range(7):
        game.player.position.x = 17 if i % 2 == 0 else -17
        game._update_sai_tracker()
    game._update_sai_tracker()
    check(game.sai_legs == 7 and "ABGESCHLOSSEN" in game.sai_label.text, "stable Sa'i finish")
    for stage in [5, 6]:
        game.stage_index = stage
        game._update_stage()
        game._update_jamarat_tracker()
        game._perform_jamarat_throw()
        check(game.jamarat_throws == 0, "out of range")
        for i in range(2 if stage == 5 else 0, 3):
            game.player.position = Vector3(game.JAMARAT_X - 12 + i * 12, 0, 4)
            game._update_jamarat_tracker()
            game._update_guidance()
            check(game.quick_throw.visible, "throw button")
            for j in range(7):
                game.quick_throw.pressed.emit()
                while game.player.busy():
                    await process_frame
        game._update_jamarat_tracker()
        game._update_guidance()
        check(not game.quick_throw.visible and game.jamarat_target_index == (1 if stage == 5 else 3), "throws completed")
    print("Smoke test failures: ", failures)
    quit(1 if failures else 0)
