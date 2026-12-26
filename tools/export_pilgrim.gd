# godot --headless --script res://tools/export_pilgrim.gd
extends SceneTree

const Actor = preload("res://scripts/pilgrim.gd")

func _initialize() -> void:
    export_all.call_deferred()

func clip(model: Node3D, action: String, duration: float) -> Animation:
    var anim := Animation.new()
    anim.length = duration
    var tracks := []
    for i in model.rig.get_bone_count():
        var path := NodePath("Skeleton3D:"+str(model.rig.get_bone_name(i)))
        var rot := anim.add_track(Animation.TYPE_ROTATION_3D)
        anim.track_set_path(rot,path)
        var pos := -1
        if i in [0,13,14,15]:
            pos = anim.add_track(Animation.TYPE_POSITION_3D)
            anim.track_set_path(pos,path)
        tracks.append([rot,pos])
    var steps := ceili(duration*30)
    var moving := action=="Walk"
    if moving or action=="Idle":
        anim.loop_mode = Animation.LOOP_LINEAR
    model.perform(action.to_lower())
    model.blend = 1.0 if moving else 0.0
    for frame in range(steps+1):
        var u := float(frame)/steps
        model.phase = u*TAU
        model.elapsed = duration*u
        model.breath = u*TAU/2.7 if action=="Idle" else 0.0
        model.animate(0,1.42 if moving else 0.0)
        for i in tracks.size():
            anim.rotation_track_insert_key(tracks[i][0],u*duration,model.rig.get_bone_pose_rotation(i))
            if tracks[i][1]>=0:
                anim.position_track_insert_key(tracks[i][1],u*duration,model.rig.get_bone_pose_position(i))
    return anim

func export_all() -> void:
    var actor := Actor.new()
    actor.name = "Pilgrim"
    root.add_child(actor)
    actor.build(-1,false)
    # glTF vertex colors are linear. The runtime material accepts sRGB.
    var data: Array = actor.body.mesh.surface_get_arrays(0)
    var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
    for i in colors.size():
        colors[i] = colors[i].srgb_to_linear()
    data[Mesh.ARRAY_COLOR] = colors
    var linear_mesh := ArrayMesh.new()
    linear_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    var finish := StandardMaterial3D.new()
    finish.vertex_color_use_as_albedo = true
    finish.roughness = .88
    linear_mesh.surface_set_material(0,finish)
    actor.body.mesh = linear_mesh
    var player := AnimationPlayer.new()
    actor.add_child(player)
    var library := AnimationLibrary.new()
    for key in ["Walk","Pickup","Throw","Idle"]:
        library.add_animation(key,clip(actor,key,2.4 if key=="Idle" else 1.0))
    player.add_animation_library("",library)
    actor.rig.reset_bone_poses()
    var gltf := GLTFDocument.new()
    var state := GLTFState.new()
    var error := gltf.append_from_scene(actor,state)
    if error==OK:
        error = gltf.write_to_filesystem(state,"res://docs/models/Pilgrim.glb")
    print("Pilgrim export: ",error_string(error))
    quit(error)
