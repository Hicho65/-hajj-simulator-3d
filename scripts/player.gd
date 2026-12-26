extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 22.0

var camera: Camera3D
var robe_node: MeshInstance3D
var head_node: MeshInstance3D
var arm_nodes: Array[MeshInstance3D] = []
var walk_clock := 0.0

func _ready() -> void:
    var robe_material := StandardMaterial3D.new()
    robe_material.albedo_color = Color(0.91, 0.89, 0.82)
    robe_material.roughness = 0.95

    robe_node = MeshInstance3D.new()
    var robe := robe_node
    var robe_mesh := CapsuleMesh.new()
    robe_mesh.radius = 0.34
    robe_mesh.height = 1.48
    robe.mesh = robe_mesh
    robe.material_override = robe_material
    robe.position.y = 0.93
    add_child(robe)

    head_node = MeshInstance3D.new()
    var head := head_node
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.material_override = robe_material
    head.position = Vector3(0, 1.82, 0)
    add_child(head)

    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.115
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.material_override = robe_material
        arm.position = Vector3(side * 0.39, 1.02, 0)
        arm.rotation.z = side * -0.12
        add_child(arm)
        arm_nodes.append(arm)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.36
    shape.height = 1.95
    collision.shape = shape
    collision.position.y = 0.98
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5.4, 9.2)
    camera.current = true
    add_child(camera)
    camera.look_at(global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _process(delta: float) -> void:
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if horizontal_speed > 0.15:
        walk_clock += delta * minf(horizontal_speed * 2.8, 12.0)
        var swing := sin(walk_clock) * 0.34
        for i in range(arm_nodes.size()):
            arm_nodes[i].rotation.x = swing * (1.0 if i == 0 else -1.0)
        robe_node.position.y = 0.93 + absf(sin(walk_clock * 2.0)) * 0.035
        head_node.position.y = 1.82 + absf(sin(walk_clock * 2.0)) * 0.025
    else:
        for arm in arm_nodes:
            arm.rotation.x = move_toward(arm.rotation.x, 0.0, delta * 2.0)
        robe_node.position.y = move_toward(robe_node.position.y, 0.93, delta * 0.12)
        head_node.position.y = move_toward(head_node.position.y, 1.82, delta * 0.12)

func _physics_process(delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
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
        camera.global_position = camera.global_position.lerp(global_position + Vector3(0, 5.4, 9.2), 4.0 * delta)
        camera.look_at(global_position + Vector3(0, 1.0, 0), Vector3.UP)
