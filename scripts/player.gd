extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 22.0

var camera: Camera3D

func _ready() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.65
    body_mesh.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.88, 0.84, 0.73)
    body_mesh.material_override = material
    body_mesh.position.y = 0.88
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.75
    collision.shape = shape
    collision.position.y = 0.88
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5.0, 8.5)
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
        camera.global_position = camera.global_position.lerp(global_position + Vector3(0, 5.0, 8.5), 5.0 * delta)
        camera.look_at(global_position + Vector3(0, 1.0, 0), Vector3.UP)
