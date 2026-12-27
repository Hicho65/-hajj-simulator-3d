# godot --headless --fixed-fps 60 --script res://tests/ring.gd -- --touch
extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    game.academy.start()
    game.journey.goto_step(6)
    await process_frame
    await process_frame
    game.journey.interact()
    game.journey.confirm()
    for frame in range(7200):
        await physics_frame
        if game.tawaf_laps == 7:
            await process_frame
            print("Ring complete at frame ", frame)
            quit(1 if game.player.follow_ring else 0)
            return
    push_error("Only %d laps" % game.tawaf_laps)
    quit(1)
