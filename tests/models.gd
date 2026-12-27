# godot --headless --fixed-fps 60 -s tests/models.gd -- --touch
extends SceneTree

var failures := 0

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    if not ok:
        push_error(label)
        failures += 1

func validate_actor(actor) -> void:
    var body: MeshInstance3D = actor.body
    var rig: Skeleton3D = actor.rig
    check(body.get_node(body.skeleton)==rig,"skeleton path")
    check(body.skin.get_bind_count()==rig.get_bone_count(),"bind count")
    for j in rig.get_bone_count():
        check((rig.get_bone_global_rest(j)*body.skin.get_bind_pose(j)).is_equal_approx(Transform3D.IDENTITY),"inverse bind")
    var arrays := body.mesh.surface_get_arrays(0)
    var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
    var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
    var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
    check(v.size()>500 and v.size()*4==weights.size(),"mesh and weights")
    for i in v.size():
        var total := 0.0
        for j in range(4):
            var k := i*4+j
            total += weights[k]
            if joints[k]>=rig.get_bone_count() or weights[k] < 0:
                check(false,"invalid skin data")
                return
        if absf(total-1.0)>.0001 or not v[i].is_finite():
            check(false,"non-normalized weights")
            return

func run() -> void:
    var game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    game.academy.start()
    await process_frame
    var player = game.player
    var hero = player.avatar
    validate_actor(hero)
    for i in range(8):
        validate_actor(game.pilgrim_nodes[i])
    check(game.pilgrim_nodes[0].body.mesh==game.pilgrim_nodes[8].body.mesh,"mesh reuse")
    var outfit = hero.body.mesh
    game.journey.goto_step(2)
    validate_actor(hero)
    check(hero.body.mesh != outfit,"travel outfit changed")
    game.journey.goto_step(10)
    player.position = Vector3(139,.1,21)
    player.stick_input = Vector2.UP
    for i in range(71):
        await physics_frame
    player.stick_input = Vector2.ZERO
    check(player.position.z < 17 and player.position.z>13,"tent entrance")
    for i in range(50):
        await physics_frame
    check(player.camera.position.is_finite() and player.is_on_floor(),"tent camera")
    game.journey.goto_step(12)
    check(game.get_node("CampLights").visible,"night lights")
    player.position = Vector3(420,0,10)
    game.journey.interact()
    game.journey.interact()
    check(player.busy() and game.journey.collected==1,"one pickup per gesture")
    for i in range(60):
        await process_frame
    check(not game.journey.stones[0].visible and not player.busy(),"completed pickup")
    game.journey.goto_step(13)
    check(not game.get_node("CampLights").visible,"daylight restored")
    player.position = Vector3(game.JAMARAT_X+12,0,4)
    game._update_jamarat_tracker()
    game._perform_jamarat_throw()
    game._perform_jamarat_throw()
    check(game.jamarat_throws==1 and player.busy(),"throw guard")
    for i in range(30):
        await process_frame
    check(player.pebble.visible and player.released and player.pebble.position.y>1.0,"stone in flight")
    for i in range(56):
        await process_frame
    check(not player.busy() and player.pebble.global_position.distance_to(player.landing)<.01,"stone in basin")
    print("Model test failures: ",failures)
    quit(1 if failures else 0)
