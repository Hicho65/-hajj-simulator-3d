extends SceneTree

var game
var failures := 0

func _initialize() -> void:
    # Avoid extreme font oversampling on the 64px headless display of Godot 4.3.
    if root.size.x < 128:
        root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
    run.call_deferred()

func check(ok: bool, message: String) -> void:
    if not ok:
        push_error(message)
        failures += 1

func tap(button: Button) -> void:
    for down in [true,false]:
        var event := InputEventScreenTouch.new()
        event.position = button.get_global_rect().get_center()
        event.pressed = down
        root.push_input(event,true)

func run() -> void:
    game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    var a = game.academy
    await process_frame
    await process_frame
    check(a.home.is_visible_in_tree(),"menu at boot")
    var before: Vector3 = game.player.position
    for i in [0,1]:
        tap(a.city_buttons[i])
        await process_frame
        check(game.visit==i+1 and not game.journey.visible,"city entry")
        var landmark := Vector3(26,53, -59) if i==0 else Vector3(843,21,-19)
        check(game.player.camera.is_position_in_frustum(landmark),"landmark in view")
        if i==0:
            var guide = game.guide
            tap(guide.light)
            tap(guide.launch)
            for k in guide.STOPS.size():
                await process_frame
                check(guide.overlay.visible and guide.page==k and guide.lens.current,"guide camera")
                check(guide.lens.is_position_in_frustum(guide.STOPS[k][3]),"guide focus")
                check(guide.copy.get_rect().end.y<=710,"guide overflow")
                tap(guide.forward)
            check(game.player.camera.current and game.player.visible and guide.evening,"guide exit")
        tap(a.menu)
        check(game.visit==0 and game.player.position==before and a.home.is_visible_in_tree(),"city return")
    tap(a.routes[1])
    for i in range(5):
        tap(a.profiles[i])
        check(a.school==i,"profile %d" % i)
        await process_frame
        check(a.hint.get_rect().end.y<645,"profile overflow")
    for course in range(4):
        tap(a.course_buttons[course])
        check(a.course==course and a.book.visible,"open course %d" % course)
        if course!=3:
            tap(a.pause)
            var now: float = a.model.elapsed
            await process_frame
            check(a.model.elapsed==now and a.stopped,"pause")
            tap(a.spin)
            check(a.model.angle==1,"rotate camera")
            tap(a.replay)
            check(not a.stopped,"repeat")
        for page in a.pages.size():
            await process_frame
            check(a.page==page,"next page")
            check(a.copy.get_rect().end.y<=409 and a.note.get_rect().end.y<=578 and a.heading.get_rect().end.y<=213,"text overflow %d / %d" % [course,page])
            if course==3:
                var correct: int = a.Lessons.CHECKS[page][3]
                tap(a.choices[1-correct])
                await process_frame
                check(a.feedback.text.begins_with("Versuche") and a.feedback.get_rect().end.y<=665,"feedback")
                tap(a.choices[correct])
                check(a.feedback.text.begins_with("Richtig"),"correct answer")
            else:
                a.model.draw_pose(1.7)
                for mesh in a.model.parts:
                    check(mesh.transform.is_finite(),"pose")
            tap(a.forward)
        check(a.home.is_visible_in_tree(),"return")
    tap(a.resume)
    check(a.short_trip and not a.panel.visible,"start Umra")
    game.journey.goto_step(6)
    for i in range(20):
        var old: Vector3 = game.pilgrim_nodes[0].position
        await process_frame
        check(old.distance_to(game.pilgrim_nodes[0].position)>.001,"crowd skip")
    game._next_stage()
    check(game.stage_index==1,"Umra boundary")
    game.journey.goto_step(9)
    game.sai_legs = 7
    game.journey.update()
    tap(game.journey.action)
    tap(game.journey.accept)
    check(game.journey.finished,"Umra end")
    tap(a.menu)
    tap(a.routes[0])
    tap(a.resume)
    check(game.journey.step==0 and game.journey.visited.is_empty(),"switch routes")
    print("Academy test failures: ", failures)
    quit(1 if failures else 0)
