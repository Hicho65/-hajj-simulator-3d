extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 22.0
@export var camera_distance: float = 7.4
@export var camera_height: float = 4.0
@export var camera_smoothing: float = 7.0

var camera: Camera3D
var robe_node: MeshInstance3D
var head_node: MeshInstance3D
var arm_nodes: Array[MeshInstance3D] = []
var leg_pivots: Array[Node3D] = []
var walk_clock := 0.0
var follow_ring := false
var stick_input := Vector2.ZERO
var camera_yaw: float = 0.0
@export var touch_camera_sensitivity: float = 0.006

func _ready() -> void:
    var robe_material := StandardMaterial3D.new()
    robe_material.albedo_color = Color(0.91, 0.89, 0.82)
    robe_material.roughness = 0.95

    robe_node = MeshInstance3D.new()
    var robe := robe_node
    var robe_mesh := CapsuleMesh.new()
    robe_mesh.radial_segments = 16
    robe_mesh.rings = 8
    robe_mesh.radius = 0.34
    robe_mesh.height = 1.48
    robe.mesh = robe_mesh
    robe.material_override = robe_material
    robe.position.y = 0.93
    add_child(robe)

    head_node = MeshInstance3D.new()
    var head := head_node
    var head_mesh := SphereMesh.new()
    head_mesh.radial_segments = 16
    head_mesh.rings = 8
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    var skin_material := StandardMaterial3D.new()
    skin_material.albedo_color = Color(0.48, 0.34, 0.25)
    skin_material.roughness = 0.92
    head.material_override = skin_material
    head.position = Vector3(0, 1.82, 0)
    add_child(head)

    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radial_segments = 16
        arm_mesh.rings = 8
        arm_mesh.radius = 0.115
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.material_override = robe_material
        arm.position = Vector3(side * 0.39, 1.02, 0)
        arm.rotation.z = side * -0.12
        add_child(arm)
        arm_nodes.append(arm)


    # Two softly shaded cloth layers make the Ihram silhouette clearer.
    var upper_cloth := MeshInstance3D.new()
    var upper_mesh := BoxMesh.new()
    upper_mesh.size = Vector3(0.72, 0.72, 0.13)
    upper_cloth.mesh = upper_mesh
    upper_cloth.material_override = robe_material
    upper_cloth.position = Vector3(0, 1.28, 0.31)
    upper_cloth.rotation.z = -0.10
    add_child(upper_cloth)

    var lower_fold := MeshInstance3D.new()
    var fold_mesh := BoxMesh.new()
    fold_mesh.size = Vector3(0.70, 0.42, 0.16)
    lower_fold.mesh = fold_mesh
    lower_fold.material_override = robe_material
    lower_fold.position = Vector3(0, 0.70, 0.28)
    add_child(lower_fold)

    # Lower legs and feet remain visible below the wrapped cloth.
    var leg_material := StandardMaterial3D.new()
    leg_material.albedo_color = Color(0.43, 0.30, 0.22)
    leg_material.roughness = 0.94
    var sandal_material := StandardMaterial3D.new()
    sandal_material.albedo_color = Color(0.24, 0.18, 0.13)
    sandal_material.roughness = 0.9
    for side in [-1.0, 1.0]:
        var leg_pivot := Node3D.new()
        leg_pivot.position = Vector3(side * 0.18, 0.52, 0.0)
        add_child(leg_pivot)
        leg_pivots.append(leg_pivot)

        var lower_leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radial_segments = 16
        leg_mesh.rings = 8
        leg_mesh.radius = 0.105
        leg_mesh.height = 0.72
        lower_leg.mesh = leg_mesh
        lower_leg.material_override = leg_material
        lower_leg.position.y = -0.27
        leg_pivot.add_child(lower_leg)

        var sandal := MeshInstance3D.new()
        var sandal_mesh := BoxMesh.new()
        sandal_mesh.size = Vector3(0.25, 0.09, 0.40)
        sandal.mesh = sandal_mesh
        sandal.material_override = sandal_material
        sandal.position = Vector3(0.0, -0.47, 0.07)
        leg_pivot.add_child(sandal)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.36
    shape.height = 1.95
    collision.shape = shape
    collision.position.y = 0.98
    add_child(collision)

    camera = Camera3D.new()
    camera.top_level = true
    camera.position = global_position + _camera_offset()
    camera.fov = 68.0
    camera.current = true
    camera.near = 0.08
    add_child(camera)
    camera.look_at(global_position + Vector3(0, 2.42, 0), Vector3.UP)

func _process(delta: float) -> void:
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if horizontal_speed > 0.15:
        walk_clock += delta * minf(horizontal_speed * 2.8, 12.0)
        var swing := sin(walk_clock) * 0.34
        for i in range(arm_nodes.size()):
            arm_nodes[i].rotation.x = swing * (1.0 if i == 0 else -1.0)
        for i in range(leg_pivots.size()):
            leg_pivots[i].rotation.x = -swing * (1.0 if i == 0 else -1.0)
        robe_node.position.y = 0.93 + absf(sin(walk_clock * 2.0)) * 0.035
        head_node.position.y = 1.82 + absf(sin(walk_clock * 2.0)) * 0.025
    else:
        for arm in arm_nodes:
            arm.rotation.x = move_toward(arm.rotation.x, 0.0, delta * 2.0)
        for leg in leg_pivots:
            leg.rotation.x = move_toward(leg.rotation.x, 0.0, delta * 2.0)
        robe_node.position.y = move_toward(robe_node.position.y, 0.93, delta * 0.12)
        head_node.position.y = move_toward(head_node.position.y, 1.82, delta * 0.12)

func _physics_process(delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if stick_input.length_squared() > input_dir.length_squared():
        input_dir = stick_input
    # Movement stays relative to the camera, so touch controls remain intuitive after swiping to rotate the view.
    var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_yaw)
    if input_dir.length_squared() > 0.001:
        follow_ring = false
    if follow_ring:
        var radial := Vector3(global_position.x,0,global_position.z)
        var inward := clampf((radial.length()-12.0)*0.45,-1.0,1.0)
        direction = (Vector3.UP.cross(radial) - radial*inward).normalized()
        camera_yaw = lerp_angle(camera_yaw,atan2(radial.x,radial.z),minf(delta*5.0,1.0))
    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), 8.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()

    if camera:
        var target_camera_position := global_position + _camera_offset()
        var follow_weight := 1.0 - exp(-camera_smoothing * delta)
        camera.global_position = camera.global_position.lerp(target_camera_position, follow_weight)
        camera.look_at(global_position + Vector3(0, 2.42, 0), Vector3.UP)

func _camera_offset() -> Vector3:
    return Vector3(sin(camera_yaw) * camera_distance, camera_height, cos(camera_yaw) * camera_distance)

func zoom_camera(amount: float) -> void:
    camera_distance = clampf(camera_distance + amount, 4.5, 12.0)
    camera_height = clampf(camera_height + amount * 0.42, 2.8, 6.0)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
        camera_yaw -= event.relative.x * touch_camera_sensitivity
    elif event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            zoom_camera(-0.7)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            zoom_camera(0.7)
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_Q:
            zoom_camera(-0.7)
        elif event.keycode == KEY_E:
            zoom_camera(0.7)

