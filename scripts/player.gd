extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 22.0
@export var camera_distance: float = 5.1
@export var camera_height: float = 2.8
@export var camera_smoothing: float = 7.0

var camera: Camera3D
var avatar = preload("res://scripts/pilgrim.gd").new()
var follow_ring := false
var stick_input := Vector2.ZERO
var camera_tilt := 0.0
var camera_yaw: float = 0.0
@export var touch_camera_sensitivity: float = 0.006

func _ready() -> void:
    var mesh := SphereMesh.new()
    mesh.radius = .048
    mesh.height = .085
    mesh.radial_segments = 10
    mesh.rings = 4
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("5b412f")
    mesh.material = mat
    pebble.mesh = mesh
    pebble.top_level = true
    pebble.hide()
    add_child(pebble)
    add_child(avatar)
    avatar.build(-1,false)
    avatar.position.y = .024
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
    camera.fov = 59.0
    camera.current = true
    camera.near = 0.08
    add_child(camera)
    camera.look_at(global_position + _focus(), Vector3.UP)

func _process(delta: float) -> void:
    avatar.animate(delta,Vector2(velocity.x,velocity.z).length())
    update_stone()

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
    if busy():
        direction = Vector3.ZERO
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
        var focus := global_position + _focus()
        var target_camera_position := global_position + _camera_offset()
        var follow_weight := 1.0 - exp(-camera_smoothing * delta)
        var desired := camera.global_position.lerp(target_camera_position, follow_weight)
        var query := PhysicsRayQueryParameters3D.create(focus,desired,1,[get_rid()])
        var hit := get_world_3d().direct_space_state.intersect_ray(query)
        if not hit.is_empty():
            var point: Vector3 = hit.position
            var along := point-focus
            desired = focus + along.normalized()*maxf(.14,along.length()-.17)
        # A nearby tent wall can bring the camera close to the head.
        avatar.visible = desired.distance_to(global_position+Vector3.UP*1.54) > .49
        if Vector2(desired.x-focus.x,desired.z-focus.z).length() > .001:
            camera.global_position = desired
            camera.look_at(focus, Vector3.UP)

func _focus() -> Vector3:
    return Vector3.UP*clampf(.62+camera_distance*.26,1.12,2.65)

func _camera_offset() -> Vector3:
    var focus_y := _focus().y
    var elevation := atan2(camera_height-focus_y,camera_distance)+camera_tilt
    var length := Vector2(camera_distance,camera_height-focus_y).length()
    var height := maxf(.41,focus_y + length*sin(elevation))
    var radius := length*cos(elevation)
    return Vector3(sin(camera_yaw)*radius,height,cos(camera_yaw)*radius)

func orbit_camera(motion: Vector2) -> void:
    camera_yaw -= motion.x * touch_camera_sensitivity
    camera_tilt = clampf(camera_tilt + motion.y*.0035,-.45,.65)

func zoom_camera(amount: float) -> void:
    camera_distance = clampf(camera_distance + amount, 2.1, 11.0)
    camera_height = 1.27 + camera_distance * 0.30

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
        orbit_camera(event.relative)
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


# One visible stone travels from the animated hand into the basin.
var pebble := MeshInstance3D.new()
var release_point := Vector3.ZERO
var landing := Vector3.ZERO
var released := false
var flight := 0.0
var pickup_rock: MeshInstance3D

func busy() -> bool:
    return avatar.gesture != "" or pebble.visible

func reset_action() -> void:
    if is_instance_valid(pickup_rock):
        pickup_rock.hide()
    pickup_rock = null
    pebble.hide()
    avatar.gesture = ""
    avatar.elapsed = 1.0

func face_point(point: Vector3) -> void:
    var offset := point-global_position
    if Vector2(offset.x,offset.z).length() > .02:
        rotation.y = atan2(offset.x,offset.z)
    velocity = Vector3.ZERO

func collect(rock: MeshInstance3D) -> void:
    face_point(rock.global_position)
    pickup_rock = rock
    avatar.perform("pickup")

func throw_at(point: Vector3) -> void:
    face_point(point)
    avatar.perform("throw")
    released = false
    landing = point
    pebble.global_position = avatar.hand_position()
    pebble.show()

func update_stone() -> void:
    if is_instance_valid(pickup_rock) and avatar.elapsed >= .4:
        pickup_rock.hide()
        pickup_rock = null
    if not pebble.visible:
        return
    if not released:
        pebble.global_position = avatar.hand_position()
        if avatar.elapsed < .32:
            return
        release_point = pebble.global_position
        flight = clampf(.48+release_point.distance_to(landing)*.065,.6,.87)
        released = true
    var u := clampf((avatar.elapsed-.32)/flight,0,1)
    pebble.global_position = release_point.lerp(landing,u)+Vector3.UP*(4.905*flight*flight*u*(1-u))
    if u >= 1:
        pebble.hide()
