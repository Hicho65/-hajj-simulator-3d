# godot --headless --script res://tests/journey.gd -- --touch
extends SceneTree

var game
var guide

func _initialize() -> void:
    run.call_deferred()

func click(button: Button) -> void:
    var point := button.get_global_rect().get_center()
    for down in [true,false]:
        if game.mobile_mode:
            var touch := InputEventScreenTouch.new()
            touch.position = point
            touch.index = 0
            touch.pressed = down
            root.push_input(touch,true)
            continue
        var event := InputEventMouseButton.new()
        event.position = point
        event.button_index = MOUSE_BUTTON_LEFT
        event.pressed = down
        root.push_input(event,true)

func run() -> void:
    game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    game.academy.start()
    guide = game.journey
    await process_frame
    await process_frame
    click(guide.action)
    await process_frame
    click(game.academy.back)
    if not guide.sheet.visible:
        push_error("Start button did not open")
        quit(1)
        return
    click(guide.cancel)
    if guide.sheet.visible or guide.step != 0:
        quit(2)
        return
    for i in range(20):
        if guide.step != i:
            push_error("Wrong step before %d" % i)
            quit(3)
            return
        if i in [6,15,19]:
            game._update_tawaf_tracker()
            for j in range(1,7*128+1):
                var a := -PI/4 + TAU*j/128.0
                game.player.position = Vector3(sin(a),0,cos(a))*15
                game._update_tawaf_tracker()
        elif i in [9,16]:
            game._update_sai_tracker()
            for j in range(7):
                game.player.position.x = 17 if j%2==0 else -17
                game._update_sai_tracker()
        elif i in [13,17,18]:
            for pillar in range(2 if i==13 else 0,3):
                game.player.position = Vector3(game.JAMARAT_X-12+pillar*12,0,4)
                game._update_jamarat_tracker()
                for j in range(7):
                    game._update_guidance()
                    await process_frame
                    click(game.quick_throw if game.mobile_mode else guide.action)
                    while game.player.busy():
                        await process_frame
        else:
            if i == 12:
                for pos in guide.PEBBLES:
                    game.player.position = Vector3(pos.x,0,pos.y)
                    game._update_guidance()
                    await process_frame
                    click(guide.action)
                    while game.player.busy():
                        await process_frame
            var target: Vector2 = guide.ROUTE[i][4]
            game.player.position = Vector3(target.x,0,target.y)
        guide.update()
        await process_frame
        click(guide.action)
        await process_frame
        if i in [0,2,7]:
            for j in game.academy.pages.size():
                click(game.academy.forward)
                await process_frame
        if not guide.sheet.visible or not guide.ready_here:
            push_error("Cannot confirm step %d" % i)
            quit(4)
            return
        click(guide.accept)
        await process_frame
    if guide.finished and guide.visited.size() == 20:
        print("Journey completed: 20/20")
        quit(0)
    else:
        quit(5)
