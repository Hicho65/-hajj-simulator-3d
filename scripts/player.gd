extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 22.0

var camera: Camera3D

func _ready() -> void:
    var robe_material := StandardMaterial3D.new()
    robe_material.albedo_color = Color(0.91, 0.89, 0.82)
    robe_material.roughness = 0.95

    var robe := MeshInstance3D.new()
    var robe_mesh := CapsuleMesh.new()
    robe_mesh.radius = 0.34
    robe_mesh.height = 1.48
    robe.mesh = robe_mesh
    robe.material_override = robe_material
    robe.position.y = 0.93
    add_child(robe)

    var head := MeshInstance3D.new()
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
