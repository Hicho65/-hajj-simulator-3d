extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody3D
var stage_index := 0
var stage_title: Label
var stage_body: Label
var progress_label: Label
var place_label: Label
var pilgrim_nodes: Array[Node3D] = []
var pilgrim_angles: Array[float] = []
var pilgrim_phases: Array[float] = []
var pilgrim_base_heights: Array[float] = []
var waypoint_node: Node3D
var waypoint_light: OmniLight3D
var waypoint_label: Label3D
var tawaf_label: Label
var tawaf_laps := 0
var tawaf_angle_progress := 0.0
var last_tawaf_angle := 0.0
var tawaf_tracking_ready := false
var sai_label: Label
var practice_mode := "tawaf"
var sai_legs := 0
var sai_target_x := -17.0
var sai_tracking_started := false
var tawaf_mode_button: Button
var sai_mode_button: Button
var interface_panel: PanelContainer
var interface_toggle_button: Button
var stick: Control
var stick_finger := -1
var look_finger := -1
var status: Label
var quick_throw: Button
const STICK_RADIUS := 88.0
const JAMARAT_X := 560.0
var camera_buttons: Array[Button] = []
var crowd_update_timer := 0.0
var crowd_update_interval := 1.0 / 30.0
var crowd_ring_size := 13
var mobile_mode := false
var jamarat_label: Label
var jamarat_throw_button: Button
var jamarat_target_index := 0
var jamarat_throws := 0
var jamarat_near_target := false

var stages := [
    {"title":"1 · Ihram und Niyya","place":"Am Miqat – vor dem Eintritt nach Mekka","body":"Bereite dich vor dem Miqat vor, fasse die Absicht (Niyya) für deine Hadsch-Form und tritt in den Ihram ein. Beachte die Ihram-Regeln. Einzelheiten unterscheiden sich je nach Hadsch-Form."},
    {"title":"2 · Ankunft in Mekka","place":"Al-Masjid al-Haram","body":"Betritt die Heilige Moschee respektvoll. Beginne die vorgeschriebenen Handlungen deiner Hadsch-Form. Im Tamattu folgt zunächst die Umra mit Tawaf und Sa'i; danach wird der Ihram beendet."},
    {"title":"3 · 8. Dhul-Hiddscha – Mina","place":"Zeltstadt Mina","body":"Am 8. Dhul-Hiddscha (Yawm at-Tarwiya) begibst du dich nach Mina. Dort verrichtest du die Gebete gemäß den Regeln deiner Hadsch-Reise und verbringst die Zeit mit Gottesdienst."},
    {"title":"4 · 9. Dhul-Hiddscha – Arafat","place":"Ebene von Arafat","body":"Der Aufenthalt in Arafat (Wuquf) ist eine zentrale Säule der Hadsch. Verbringe die Zeit mit Dua, Dhikr und Reue. Der Aufenthalt muss innerhalb der vorgeschriebenen Zeit stattfinden."},
    {"title":"5 · Nacht in Muzdalifa","place":"Muzdalifa","body":"Nach Sonnenuntergang geht es von Arafat nach Muzdalifa. Dort werden die Gebete zusammengelegt und verkürzt, soweit die Regeln es vorsehen. Übernachtung und Sammeln der Steinchen richten sich nach den jeweiligen Vorgaben."},
    {"title":"6 · 10. Dhul-Hiddscha – Eid","place":"Mina","body":"Am Eid-Tag erfolgt das Werfen auf Jamrat al-Aqaba. Je nach Hadsch-Form gehören Opfer, Haare kürzen oder rasieren und Tawaf al-Ifada zu den weiteren Handlungen. Reihenfolge und Details können variieren."},
    {"title":"7 · 11.–13. Dhul-Hiddscha – Mina","place":"Die drei Jamarat","body":"An den Taschriq-Tagen werden die drei Jamarat in der vorgeschriebenen Reihenfolge beworfen. Verbringe die Tage mit Dhikr und beachte festgelegte Zeiten und Sicherheitsanweisungen."},
    {"title":"8 · Abschied von Mekka","place":"Masjid al-Haram","body":"Vor der Abreise wird – soweit vorgeschrieben – der Abschieds-Tawaf (Tawaf al-Wada) verrichtet. Pflicht und Ausnahmen hängen von der jeweiligen Situation und Rechtsschule ab."}
]

func _ready() -> void:
    mobile_mode = "--touch" in OS.get_cmdline_user_args() or OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
    if mobile_mode:
        crowd_update_interval = 1.0 / 24.0
    _build_world()
    _build_hajj_locations()
    _build_sai_area()
    _build_waypoint()
    _build_player()
    _build_interface()
    _update_stage()

func _process(delta: float) -> void:
    if waypoint_node != null:
        waypoint_node.position.y = 0.15 + sin(Time.get_ticks_msec() * 0.002) * 0.16
        waypoint_light.light_energy = 1.8 + sin(Time.get_ticks_msec() * 0.003) * 0.45
    if practice_mode == "tawaf":
        _update_tawaf_tracker()
    else:
        _update_sai_tracker()
    _update_jamarat_tracker()
    if player.global_position.y < -3.0:
        _move_to_stage_location()
    _update_guidance()
    if stage_index != 1 and stage_index != 7:
        return
    crowd_update_timer += delta
    if crowd_update_timer >= crowd_update_interval:
        var crowd_delta := minf(crowd_update_timer, 0.08)
        crowd_update_timer = 0.0
        for i in range(pilgrim_nodes.size()):
            var ring_index := int(i / crowd_ring_size)
            pilgrim_angles[i] -= crowd_delta * (0.14 - ring_index * 0.008)
            var radius := 10.0 + float(ring_index) * 1.35
            var angle: float = pilgrim_angles[i]
            var walk_phase := Time.get_ticks_msec() * 0.006 + pilgrim_phases[i]
            var bob := absf(sin(walk_phase)) * 0.045
            var arm_swing := sin(walk_phase) * 0.34
            var pilgrim := pilgrim_nodes[i]
            pilgrim.position = Vector3(cos(angle) * radius, pilgrim_base_heights[i] + bob, sin(angle) * radius)
            pilgrim.rotation.y = PI - angle
            if pilgrim.get_child_count() >= 4:
                var left_arm := pilgrim.get_child(2) as MeshInstance3D
                var right_arm := pilgrim.get_child(3) as MeshInstance3D
                left_arm.rotation.x = arm_swing
                right_arm.rotation.x = -arm_swing
                var body := pilgrim.get_child(0) as MeshInstance3D
                body.rotation.z = sin(walk_phase * 0.5) * 0.025

# A shared arch with a narrow ochre border, stone spandrels and a recessed soffit.
func _arch_mesh() -> ArrayMesh:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(24):
        var a := PI * i / 24.0
        var b := PI * (i + 1) / 24.0
        var p := Vector3(cos(a), sin(a), 0)
        var q := Vector3(cos(b), sin(b), 0)
        var u := Vector3(p.x, p.y * 0.84, 0)
        var v := Vector3(q.x, q.y * 0.84, 0)
        var front := Vector3(0, 0, 0.28)
        _quad(surface, u - front, v - front, v + front, u + front, Color("9c886c"))
        for side in [-1, 1]:
            var face := front * float(side)
            var outer_p := p + face
            var outer_q := q + face
            _quad(surface, u + face, v + face, outer_q, outer_p, Color("bd9554") if i % 2 == 0 else Color("e6c58e"))
            _quad(surface, outer_p, outer_q, Vector3(q.x, 1.1, face.z), Vector3(p.x, 1.1, face.z), Color("e6dbc4"))
    surface.generate_normals()
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    surface.set_material(mat)
    return surface.commit()

func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
    surface.set_color(tint)
    for point in [a, b, c, a, c, d]:
        surface.add_vertex(point)

func _arch(mesh: ArrayMesh, center: Vector3, yaw: float, half_width: float, height: float) -> void:
    var arch := MeshInstance3D.new()
    arch.mesh = mesh
    arch.position = center
    arch.rotation.y = yaw
    arch.scale = Vector3(half_width, height, 1.0)
    add_child(arch)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.16, 0.25, 0.34)
    sky_material.sky_horizon_color = Color(0.82, 0.66, 0.46)
    sky_material.ground_bottom_color = Color(0.20, 0.19, 0.17)
    sky_material.ground_horizon_color = Color(0.58, 0.48, 0.37)
    env.sky.sky_material = sky_material
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.78, 0.73, 0.62)
    env.ambient_light_energy = 0.48
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.05
    sun.shadow_enabled = not mobile_mode
    add_child(sun)

    _add_box("Courtyard", Vector3(0,-0.3,0), Vector3(90,0.5,90), Color(0.83,0.82,0.77))
    # Unsichtbarer physischer Boden: verhindert, dass die Spielfigur durch den Hof fällt.
    var ground_body := StaticBody3D.new()
    ground_body.name = "CourtyardCollision"
    ground_body.position = Vector3(0, -0.3, 0)
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(90, 0.5, 90)
    ground_collision.shape = ground_shape
    ground_body.add_child(ground_collision)
    add_child(ground_body)
    _solid(Vector3(0, 3.2, 0), Vector3(7.96, 6.4, 7.96))
    _add_box("Kaaba base", Vector3(0,0.12,0), Vector3(7.9,0.24,7.9), Color(0.65,0.63,0.58))
    _add_box("Kaaba", Vector3(0,3.2,0), Vector3(7.5,6.4,7.5), Color(0.055,0.055,0.06))
    _add_box("Kaaba gold band", Vector3(0,5.35,0), Vector3(7.58,0.34,7.58), Color(0.78,0.57,0.16))
    _add_box("Kaaba upper gold trim", Vector3(0,6.25,0), Vector3(7.56,0.12,7.56), Color(0.62,0.45,0.14))
    _add_box("Kaaba door", Vector3(0,1.9,3.79), Vector3(1.15,2.25,0.08), Color(0.72,0.52,0.15))
    _add_box("Kaaba door frame left", Vector3(-0.68,1.92,3.86), Vector3(0.13,2.55,0.12), Color(0.78,0.59,0.22))
    _add_box("Kaaba door frame right", Vector3(0.68,1.92,3.86), Vector3(0.13,2.55,0.12), Color(0.78,0.59,0.22))
    _add_box("Kaaba door frame top", Vector3(0,3.22,3.86), Vector3(1.48,0.14,0.12), Color(0.78,0.59,0.22))
    _add_box("Kaaba door ornament", Vector3(0,2.52,3.85), Vector3(0.52,0.62,0.035), Color(0.88,0.70,0.31))
    for sx in [-1.0, 1.0]:
        for sz in [-1.0, 1.0]:
            _add_box("Kaaba gold corner detail", Vector3(sx * 3.77,3.2,sz * 3.77), Vector3(0.09,6.0,0.09), Color(0.63,0.46,0.16))

    var arch_mesh := _arch_mesh()
    _arch(arch_mesh, Vector3(-140, 2.2, -8), 0, 5, 1.8)
    for i in range(24):
        var angle := TAU * float(i) / 24.0
        _add_cylinder("Arcade column", Vector3(cos(angle)*20.0,2.3,sin(angle)*20.0), 0.48,4.6,Color(0.94,0.92,0.86))
    for i in range(24):
        var angle := TAU * (float(i) + 0.5) / 24.0
        var span := 20.0 * cos(PI / 24.0)
        _arch(arch_mesh, Vector3(cos(angle)*span, 2.55, sin(angle)*span), -angle - PI/2, 20.0 * sin(PI/24), 1.76)
        var beam := _add_box("Inner arcade lintel", Vector3(cos(angle)*span,4.55,sin(angle)*span), Vector3(5.25,0.42,0.72), Color(0.91,0.88,0.79))
        beam.rotation.y = -angle - PI/2

    for i in range(16):
        var angle := TAU * float(i) / 16.0
        _add_cylinder("Outer pillar", Vector3(cos(angle)*31.0,2.1,sin(angle)*31.0), 0.38,4.2,Color(0.88,0.87,0.82))
        var outer_beam := _add_box("Outer arcade lintel", Vector3(cos(angle + TAU / 32.0)*30.4,4.25,sin(angle + TAU / 32.0)*30.4), Vector3(12.1,0.38,0.62), Color(0.86,0.83,0.75))
        outer_beam.rotation.y = -(angle + TAU / 32.0) - PI/2

    for x in range(-4,5):
        for z in range(-4,5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var h := 5.0 + float(abs(x*3+z*5) % 5) * 2.0
            _add_box("Distant building", Vector3(x*17.0,h*0.5-0.4,z*17.0), Vector3(8,h,8), Color(0.72,0.65,0.54))

    _build_kaaba_kiswah_details()
    _build_tawaf_floor_inlays()
    _build_courtyard_details()
    _build_haram_architecture()
    _build_haram_lighting_details()

    var crowd_count := 28 if mobile_mode else 52
    crowd_ring_size = int(ceil(float(crowd_count) / 4.0))
    for i in range(crowd_count):
        var ring_index := int(i / crowd_ring_size)
        var position_in_ring := i % crowd_ring_size
        var angle := TAU * float(position_in_ring) / float(crowd_ring_size) + float(ring_index) * 0.11
        var radius := 10.0 + float(ring_index) * 1.35
        var pilgrim := _create_crowd_pilgrim(i)
        pilgrim.position = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
        pilgrim.rotation.y = PI - angle
        add_child(pilgrim)
        pilgrim_nodes.append(pilgrim)
        pilgrim_angles.append(angle)
        pilgrim_phases.append(float(i) * 1.73)
        pilgrim_base_heights.append(0.0)


func _create_crowd_pilgrim(index: int) -> Node3D:
    var root := Node3D.new()
    root.name = "Pilgrim_%02d" % index

    var robe_colors := [
        Color(0.94, 0.92, 0.86), Color(0.83, 0.79, 0.68),
        Color(0.28, 0.38, 0.46), Color(0.47, 0.30, 0.22),
        Color(0.34, 0.42, 0.31), Color(0.67, 0.56, 0.42),
        Color(0.72, 0.73, 0.69), Color(0.20, 0.25, 0.29)
    ]
    var skin_colors := [
        Color(0.34, 0.23, 0.17), Color(0.48, 0.34, 0.25),
        Color(0.65, 0.46, 0.34), Color(0.76, 0.59, 0.43),
        Color(0.88, 0.70, 0.54)
    ]
    var robe_mat := StandardMaterial3D.new()
    robe_mat.albedo_color = robe_colors[index % robe_colors.size()]
    robe_mat.roughness = 0.94
    var skin_mat := StandardMaterial3D.new()
    skin_mat.albedo_color = skin_colors[(index * 3) % skin_colors.size()]
    skin_mat.roughness = 0.96

    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radial_segments = 16
    body_mesh.rings = 8
    body_mesh.radius = 0.25 if index % 4 == 0 else 0.29
    body_mesh.height = 1.32 + float(index % 3) * 0.06
    body.mesh = body_mesh
    body.material_override = robe_mat
    body.position.y = 0.76
    body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radial_segments = 16
    head_mesh.rings = 8
    head_mesh.radius = 0.17
    head_mesh.height = 0.34
    head.mesh = head_mesh
    head.material_override = skin_mat
    head.position = Vector3(0, 1.57, 0)
    head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(head)

    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radial_segments = 16
        arm_mesh.rings = 8
        arm_mesh.radius = 0.075
        arm_mesh.height = 0.66
        arm.mesh = arm_mesh
        arm.material_override = robe_mat
        arm.position = Vector3(side * 0.32, 0.83, 0)
        arm.rotation.z = side * -0.10
        arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        root.add_child(arm)

    # A varied cap or head covering helps distinguish silhouettes in the crowd.
    if index % 3 != 1:
        var cap := MeshInstance3D.new()
        var cap_mesh := SphereMesh.new()
        cap_mesh.radial_segments = 16
        cap_mesh.rings = 8
        cap_mesh.radius = 0.18
        cap_mesh.height = 0.13
        cap.mesh = cap_mesh
        var cap_mat := StandardMaterial3D.new()
        cap_mat.albedo_color = Color(0.91, 0.88, 0.78) if index % 2 == 0 else Color(0.27, 0.31, 0.29)
        cap_mat.roughness = 0.9
        cap.material_override = cap_mat
        cap.position = Vector3(0, 1.72, 0)
        cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        root.add_child(cap)

    # A small shoulder drape breaks up the capsule silhouette.
    if index % 4 == 0:
        var drape := MeshInstance3D.new()
        var drape_mesh := BoxMesh.new()
        drape_mesh.size = Vector3(0.56, 0.16, 0.38)
        drape.mesh = drape_mesh
        drape.material_override = robe_mat
        drape.position = Vector3(0, 1.20, 0)
        drape.rotation.z = 0.08
        drape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        root.add_child(drape)

    return root


func _build_kaaba_kiswah_details() -> void:
    # Repeating gold geometric embroidery gives the Kiswah band more depth
    # without using fabricated Quranic text or calligraphy.
    var gold := Color(0.82, 0.64, 0.25)
    var soft_gold := Color(0.68, 0.49, 0.18)
    for i in range(13):
        var x := -3.25 + float(i) * 0.54
        var motif_front := _add_box("Kiswah geometric embroidery front", Vector3(x, 5.35, 3.805), Vector3(0.22, 0.22, 0.035), gold)
        motif_front.rotation.z = PI / 4.0
        var motif_back := _add_box("Kiswah geometric embroidery back", Vector3(x, 5.35, -3.805), Vector3(0.22, 0.22, 0.035), gold)
        motif_back.rotation.z = PI / 4.0
        var motif_right := _add_box("Kiswah geometric embroidery right", Vector3(3.805, 5.35, x), Vector3(0.035, 0.22, 0.22), gold)
        motif_right.rotation.x = PI / 4.0
        var motif_left := _add_box("Kiswah geometric embroidery left", Vector3(-3.805, 5.35, x), Vector3(0.035, 0.22, 0.22), gold)
        motif_left.rotation.x = PI / 4.0

    # Fine framing lines around the door and the visible textile panels.
    for side in [-1.0, 1.0]:
        _add_box("Kiswah door side embroidery", Vector3(side * 1.02, 2.0, 3.825), Vector3(0.055, 2.55, 0.035), soft_gold)
    _add_box("Kiswah door upper embroidery", Vector3(0, 3.32, 3.825), Vector3(2.12, 0.055, 0.035), soft_gold)
    _add_box("Kiswah door lower embroidery", Vector3(0, 0.68, 3.825), Vector3(2.12, 0.055, 0.035), soft_gold)


func _build_tawaf_floor_inlays() -> void:
    # Subtle circular stone inlays add scale and a visual reference around the Kaaba.
    var ring_material := StandardMaterial3D.new()
    ring_material.albedo_color = Color(0.68, 0.62, 0.49)
    ring_material.roughness = 0.78
    for radius in [5.4, 7.0, 8.6]:
        var ring_radius: float = float(radius)
        var ring := MeshInstance3D.new()
        ring.name = "Circular marble floor inlay"
        var ring_mesh := TorusMesh.new()
        ring_mesh.inner_radius = ring_radius - 0.035
        ring_mesh.outer_radius = ring_radius + 0.035
        ring_mesh.rings = 64
        ring_mesh.ring_segments = 8
        ring.mesh = ring_mesh
        ring.material_override = ring_material
        ring.position = Vector3(0, -0.035, 0)
        ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(ring)

func _build_courtyard_details() -> void:
    # Dezente Marmorfugen und goldene Intarsien geben dem Hof mehr Tiefe.
    var seam_color := Color(0.57, 0.57, 0.54)
    for offset in [-13.0, 13.0]:
        _add_box("Marble floor seam", Vector3(0, -0.035, offset), Vector3(34, 0.035, 0.075), seam_color)
        _add_box("Marble floor seam", Vector3(offset, -0.035, 0), Vector3(0.075, 0.035, 34), seam_color)
    var inlay := Color(0.67, 0.49, 0.20)
    for offset in [-11.5, 11.5]:
        _add_box("Gold marble inlay", Vector3(0, -0.012, offset), Vector3(27, 0.025, 0.045), inlay)
        _add_box("Gold marble inlay", Vector3(offset, -0.012, 0), Vector3(0.045, 0.025, 27), inlay)

    # Palmen in bepflanzten Inseln am äußeren Rand des Innenhofs.
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        var center := Vector3(cos(angle) * 35.0, 0.0, sin(angle) * 35.0)
        _add_box("Palm planter", center + Vector3(0, 0.18, 0), Vector3(3.2, 0.36, 3.2), Color(0.48, 0.43, 0.34))
        _add_palm(center)

func _add_palm(center: Vector3) -> void:
    var trunk := _add_cylinder("Palm trunk", center + Vector3(0, 2.2, 0), 0.24, 4.4, Color(0.39, 0.25, 0.13))
    trunk.rotation.z = 0.06
    var crown := center + Vector3(0, 4.35, 0)
    for i in range(7):
        var angle := TAU * float(i) / 7.0
        var leaf := MeshInstance3D.new()
        var leaf_mesh := CapsuleMesh.new()
        leaf_mesh.radial_segments = 16
        leaf_mesh.rings = 8
        leaf_mesh.radius = 0.16
        leaf_mesh.height = 3.3
        leaf.mesh = leaf_mesh
        var leaf_mat := StandardMaterial3D.new()
        leaf_mat.albedo_color = Color(0.16, 0.34, 0.15) if i % 2 == 0 else Color(0.22, 0.42, 0.18)
        leaf_mat.roughness = 0.9
        leaf.material_override = leaf_mat
        leaf.position = crown + Vector3(cos(angle) * 1.1, -0.45, sin(angle) * 1.1)
        leaf.rotation.z = -0.72
        leaf.rotation.y = -angle
        add_child(leaf)


func _build_haram_architecture() -> void:
    # A richer architectural silhouette around the courtyard.
    var stone := Color(0.76, 0.72, 0.63)
    var shadow_stone := Color(0.43, 0.42, 0.38)
    var gold := Color(0.67, 0.46, 0.16)

    # Repeated bays create a deeper, more recognisable arcade.
    for side in [-1.0, 1.0]:
        for i in range(9):
            var z := -32.0 + float(i) * 8.0
            var x: float = float(side) * 39.0
            _add_cylinder("Haram outer arcade column", Vector3(x, 3.2, z), 0.62, 6.4, stone)
            _add_cylinder("Column capital", Vector3(x, 6.25, z), 0.82, 0.42, gold)
            _add_box("Arcade shadow bay", Vector3(x - side * 0.9, 7.0, z), Vector3(1.0, 0.45, 7.4), shadow_stone)
            _add_box("Arcade upper cornice", Vector3(x - side * 0.9, 7.55, z), Vector3(1.4, 0.22, 7.8), gold)

    # Four landmark minarets with balconies and warm stone caps.
    for sx in [-1.0, 1.0]:
        for sz in [-1.0, 1.0]:
            var base := Vector3(sx * 42.0, 0.0, sz * 42.0)
            _add_box("Minaret square base", base + Vector3(0, 1.0, 0), Vector3(4.2, 2.0, 4.2), shadow_stone)
            _add_cylinder("Minaret shaft lower", base + Vector3(0, 9.0, 0), 1.25, 14.0, stone)
            _add_cylinder("Minaret balcony", base + Vector3(0, 16.2, 0), 2.0, 0.65, gold)
            _add_cylinder("Minaret shaft upper", base + Vector3(0, 22.0, 0), 0.82, 11.0, stone)
            _add_cylinder("Minaret crown ring", base + Vector3(0, 27.5, 0), 1.25, 0.5, gold)
            _add_cylinder("Minaret pointed cap", base + Vector3(0, 29.0, 0), 0.72, 2.7, shadow_stone)
            _add_cylinder("Minaret finial", base + Vector3(0, 30.8, 0), 0.12, 1.2, gold)

    # Low, layered domes on the outer roofline.
    for i in range(8):
        var x := -28.0 + float(i) * 8.0
        var dome := MeshInstance3D.new()
        var dome_mesh := SphereMesh.new()
        dome_mesh.radial_segments = 16
        dome_mesh.rings = 8
        dome_mesh.radius = 1.0
        dome_mesh.height = 1.5
        dome.mesh = dome_mesh
        dome.scale = Vector3(2.2, 1.5, 2.2)
        dome.position = Vector3(x, 8.4, -39.0)
        var dome_mat := StandardMaterial3D.new()
        dome_mat.albedo_color = Color(0.66, 0.68, 0.64)
        dome_mat.roughness = 0.72
        dome.material_override = dome_mat
        add_child(dome)
        _add_cylinder("Dome gold finial", Vector3(x, 9.8, -39.0), 0.09, 0.65, gold)

    # Coloured guide strips make the large learning areas easier to read.
    for j in range(7):
        var z := -24.0 + float(j) * 8.0
        _add_box("Courtyard wayfinding inlay", Vector3(0, -0.015, z), Vector3(30, 0.025, 0.055), Color(0.52, 0.43, 0.29))



func _build_haram_lighting_details() -> void:
    # Warm architectural lanterns add scale and readable detail without
    # adding expensive real-time point lights to the mobile scene.
    var glow_mat := StandardMaterial3D.new()
    glow_mat.albedo_color = Color(1.0, 0.72, 0.34)
    glow_mat.emission_enabled = true
    glow_mat.emission = Color(1.0, 0.48, 0.16)
    glow_mat.emission_energy_multiplier = 1.15
    glow_mat.roughness = 0.28

    for side in [-1.0, 1.0]:
        for i in range(8):
            var z := -28.0 + float(i) * 8.0
            var x: float = side * 37.75
            _add_box("Haram lantern gold frame", Vector3(x, 4.25, z), Vector3(0.34, 0.72, 0.42), Color(0.48, 0.34, 0.17))
            var lantern_glass := _add_box("Haram lantern warm glass", Vector3(x - side * 0.19, 4.25, z), Vector3(0.055, 0.43, 0.25), Color(1.0, 0.69, 0.31))
            lantern_glass.material_override = glow_mat
            _add_box("Haram lantern top cap", Vector3(x, 4.66, z), Vector3(0.46, 0.10, 0.52), Color(0.67, 0.48, 0.20))
            _add_box("Haram lantern lower cap", Vector3(x, 3.84, z), Vector3(0.42, 0.09, 0.48), Color(0.67, 0.48, 0.20))

    # Layered bases and shaft bands make the arcade columns feel less like
    # plain cylinders when viewed from the courtyard.
    for side in [-1.0, 1.0]:
        for i in range(9):
            var z := -32.0 + float(i) * 8.0
            var x: float = float(side) * 39.0
            _add_cylinder("Arcade column foot", Vector3(x, 0.42, z), 0.88, 0.34, Color(0.66, 0.62, 0.54))
            _add_cylinder("Arcade column lower band", Vector3(x, 1.02, z), 0.69, 0.16, Color(0.83, 0.79, 0.70))
            _add_cylinder("Arcade column upper band", Vector3(x, 5.35, z), 0.69, 0.16, Color(0.83, 0.79, 0.70))

    # Fine perimeter inlays visually frame the open marble courtyard.
    var inlay_color := Color(0.62, 0.47, 0.25)
    for edge in [-1.0, 1.0]:
        _add_box("Outer marble border inlay", Vector3(0, -0.012, edge * 37.0), Vector3(76.0, 0.025, 0.07), inlay_color)
        _add_box("Outer marble border inlay", Vector3(edge * 37.0, -0.012, 0), Vector3(0.07, 0.025, 76.0), inlay_color)

func _build_hajj_locations() -> void:
    # Separate, walkable learning areas. The player is moved to the matching place
    # when the learner advances through the Hajj stages.
    _add_location_platform("Miqat ground", Vector3(-140, -0.3, 0), Color(0.72, 0.68, 0.57))
    _add_location_sign("MIQAT", Vector3(-140, 5.0, -18))
    _add_box("Miqat path", Vector3(-140, -0.04, 0), Vector3(9, 0.04, 36), Color("dacab1"))
    for side in [-1.0, 1.0]:
        var x := -140.0 + float(side) * 5.0
        _add_box("Miqat path border", Vector3(x, -0.035, 0), Vector3(0.7, 0.05, 36), Color("94754d"))
        for z in [-12, 0, 12]:
            _add_palm(Vector3(x + float(side) * 2.5, 0, z))
        _add_box("Miqat gold capital", Vector3(x, 3.92, -8), Vector3(1.34, 0.22, 1.34), Color("b18c50"))
    _add_box("Miqat entrance left", Vector3(-145, 2.2, -8), Vector3(1.0, 4.4, 1.0), Color(0.82, 0.78, 0.68))
    _add_box("Miqat entrance right", Vector3(-135, 2.2, -8), Vector3(1.0, 4.4, 1.0), Color(0.82, 0.78, 0.68))
    _add_box("Miqat entrance top", Vector3(-140, 4.4, -8), Vector3(11.0, 0.8, 1.2), Color(0.82, 0.78, 0.68))

    _add_location_platform("Mina ground", Vector3(140, -0.3, 0), Color(0.76, 0.73, 0.64))
    _add_location_sign("MINA · ZELTSTADT", Vector3(140, 7.0, -30))
    for row in range(4):
        for col in range(7):
            var x := 112.0 + float(col) * 9.0
            var z := -14.0 + float(row) * 10.0
            _add_tent(Vector3(x, 0.0, z))

    _add_location_platform("Arafat ground", Vector3(280, -0.3, 0), Color(0.78, 0.69, 0.53))
    _add_location_sign("ARAFAT · EBENE DES WUQUF", Vector3(280, 5.0, -30))
    var mountain := MeshInstance3D.new()
    mountain.name = "Mount Arafat"
    var mountain_mesh := SphereMesh.new()
    mountain_mesh.radial_segments = 16
    mountain_mesh.rings = 8
    mountain_mesh.radius = 1.0
    mountain_mesh.height = 2.0
    mountain.mesh = mountain_mesh
    mountain.scale = Vector3(28, 12, 17)
    mountain.position = Vector3(280, 8.0, -24)
    var mountain_mat := StandardMaterial3D.new()
    mountain_mat.albedo_color = Color(0.56, 0.46, 0.34)
    mountain_mat.roughness = 1.0
    mountain.material_override = mountain_mat
    add_child(mountain)
    _add_box("Arafat landmark platform", Vector3(280, 0.12, -24), Vector3(10, 0.24, 5), Color(0.68, 0.58, 0.43))
    _build_arafat_shade_area()

    _add_location_platform("Muzdalifah ground", Vector3(420, -0.3, 0), Color(0.68, 0.64, 0.56))
    _add_location_sign("MUZDALIFA · NACHTRAST", Vector3(420, 5.0, -30))
    _build_muzdalifah_rest_area()
    for i in range(36):
        var angle := TAU * float(i) / 36.0
        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radial_segments = 16
        rock_mesh.rings = 8
        rock_mesh.radius = 0.45 + float(i % 3) * 0.12
        rock_mesh.height = 0.55 + float(i % 2) * 0.2
        rock.mesh = rock_mesh
        rock.position = Vector3(420 + cos(angle) * (8.0 + float(i % 4) * 2.0), 0.35, sin(angle) * (8.0 + float(i % 4) * 2.0))
        var rock_mat := StandardMaterial3D.new()
        rock_mat.albedo_color = Color(0.43, 0.39, 0.33)
        rock.material_override = rock_mat
        add_child(rock)

    _add_location_platform("Jamarat ground", Vector3(JAMARAT_X, -0.3, 0), Color(0.76, 0.73, 0.64))
    _add_location_sign("JAMARAT · STEINIGUNGSBEREICH", Vector3(JAMARAT_X, 5.0, -24))
    _build_jamarat_walkways()
    var jamarat_names := ["KLEINE JAMRA", "MITTLERE JAMRA", "JAMRAT AL-AQABA"]
    for i in range(3):
        var pillar_x := JAMARAT_X - 12.0 + float(i) * 12.0
        var pillar := _add_cylinder("Jamarat marker", Vector3(pillar_x, 2.0, 0), 1.0, 4.0, Color(0.86, 0.85, 0.80))
        _solid(Vector3(pillar_x, 2, 0), Vector3(3, 4, 3))
        pillar.scale.x = 1.35
        pillar.scale.z = 1.35
        _add_box("Jamarat base", Vector3(pillar_x, 0.2, 0), Vector3(4.0, 0.4, 4.0), Color(0.58, 0.56, 0.51))
        var marker_label := Label3D.new()
        marker_label.text = jamarat_names[i]
        marker_label.font_size = 34
        marker_label.pixel_size = 0.006
        marker_label.position = Vector3(pillar_x, 5.2, -1.5)
        marker_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        marker_label.modulate = Color(0.98, 0.86, 0.59)
        add_child(marker_label)


func _build_arafat_shade_area() -> void:
    for row in range(3):
        for col in range(5):
            var x := 258.0 + float(col) * 11.0
            var z := 5.0 + float(row) * 12.0
            for side in [-1.0, 1.0]:
                _add_cylinder("Arafat canopy pole", Vector3(x + side * 3.2, 2.0, z), 0.09, 4.0, Color(0.68, 0.64, 0.53))
            _add_box("Arafat shade canopy", Vector3(x, 4.0, z), Vector3(7.0, 0.22, 6.5), Color(0.83, 0.79, 0.67))
            _add_box("Prayer mat", Vector3(x, 0.025, z + 4.0), Vector3(2.2, 0.05, 3.2), Color(0.38, 0.27, 0.18))

func _build_muzdalifah_rest_area() -> void:
    for row in range(4):
        for col in range(6):
            var x := 398.0 + float(col) * 7.0
            var z := -12.0 + float(row) * 8.0
            var mat_color := Color(0.43, 0.34, 0.25) if (row + col) % 2 == 0 else Color(0.61, 0.53, 0.41)
            _add_box("Muzdalifah sleeping mat", Vector3(x, 0.035, z), Vector3(2.7, 0.07, 4.2), mat_color)
            if col % 2 == 0:
                _add_cylinder("Muzdalifah lantern base", Vector3(x + 2.0, 0.55, z), 0.16, 1.1, Color(0.28, 0.25, 0.20))

func _build_jamarat_walkways() -> void:
    _add_box("Jamarat approach deck", Vector3(JAMARAT_X, -0.24, 10), Vector3(58, 0.42, 18), Color(0.63, 0.62, 0.57))
    for side in [-1.0, 1.0]:
        _add_box("Jamarat safety barrier", Vector3(JAMARAT_X, 1.15, 19.2 * side), Vector3(58, 1.8, 0.45), Color(0.82, 0.81, 0.76))
    for i in range(8):
        var x := JAMARAT_X - 25.0 + float(i) * 7.0
        _add_box("Jamarat lane marking", Vector3(x, -0.014, 10), Vector3(0.12, 0.025, 16), Color(0.88, 0.77, 0.49))

func _add_location_platform(label: String, pos: Vector3, color: Color) -> void:
    _add_box(label, pos, Vector3(82, 0.5, 82), color)
    var body := StaticBody3D.new()
    body.name = label + " collision"
    body.position = pos
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(82, 0.5, 82)
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _add_location_sign(caption: String, pos: Vector3) -> void:
    var sign := Label3D.new()
    sign.text = caption
    sign.position = pos
    sign.font_size = 56
    sign.outline_size = 14
    sign.modulate = Color(0.96, 0.78, 0.35)
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(sign)

func _add_tent(pos: Vector3) -> void:
    _add_box("Mina tent interior", pos + Vector3(0, 1.05, 0), Vector3(6.2, 2.1, 5.8), Color(0.57, 0.57, 0.50))
    var roof_left := _add_box("Mina tent fabric roof", pos + Vector3(-1.55, 2.72, 0), Vector3(3.7, 0.20, 6.2), Color(0.88, 0.86, 0.78))
    roof_left.rotation.z = -0.48
    var roof_right := _add_box("Mina tent fabric roof", pos + Vector3(1.55, 2.72, 0), Vector3(3.7, 0.20, 6.2), Color(0.82, 0.84, 0.77))
    roof_right.rotation.z = 0.48
    _add_box("Mina tent entrance", pos + Vector3(0, 1.0, 2.94), Vector3(2.35, 1.95, 0.10), Color(0.18, 0.32, 0.23))
    _add_box("Mina tent sign strip", pos + Vector3(0, 2.12, 3.02), Vector3(2.2, 0.18, 0.12), Color(0.72, 0.55, 0.25))
    for side in [-1.0, 1.0]:
        _add_cylinder("Mina tent support", pos + Vector3(side * 2.75, 1.2, -2.4), 0.07, 2.4, Color(0.55, 0.51, 0.43))


func _build_waypoint() -> void:
    waypoint_node = Node3D.new()
    waypoint_node.name = "StageWaypoint"
    add_child(waypoint_node)

    var beam := MeshInstance3D.new()
    var beam_mesh := CylinderMesh.new()
    beam_mesh.radial_segments = 16
    beam_mesh.rings = 1
    beam_mesh.top_radius = 0.10
    beam_mesh.bottom_radius = 0.24
    beam_mesh.height = 4.8
    beam.mesh = beam_mesh
    var beam_mat := StandardMaterial3D.new()
    beam_mat.albedo_color = Color(0.95, 0.68, 0.20, 0.30)
    beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    beam.material_override = beam_mat
    beam.position.y = 2.4
    waypoint_node.add_child(beam)

    var beacon := MeshInstance3D.new()
    var beacon_mesh := SphereMesh.new()
    beacon_mesh.radial_segments = 16
    beacon_mesh.rings = 8
    beacon_mesh.radius = 0.42
    beacon_mesh.height = 0.84
    beacon.mesh = beacon_mesh
    var beacon_mat := StandardMaterial3D.new()
    beacon_mat.albedo_color = Color(1.0, 0.76, 0.28)
    beacon_mat.emission_enabled = true
    beacon_mat.emission = Color(1.0, 0.55, 0.12)
    beacon_mat.emission_energy_multiplier = 1.4
    beacon.material_override = beacon_mat
    beacon.position.y = 5.0
    waypoint_node.add_child(beacon)

    waypoint_light = OmniLight3D.new()
    waypoint_light.light_color = Color(1.0, 0.72, 0.32)
    waypoint_light.light_energy = 1.8
    waypoint_light.omni_range = 9.0
    waypoint_light.position.y = 4.5
    waypoint_node.add_child(waypoint_light)

    waypoint_label = Label3D.new()
    waypoint_label.text = "DEIN LERNORT"
    waypoint_label.font_size = 48
    waypoint_label.outline_size = 10
    waypoint_label.modulate = Color(1.0, 0.88, 0.58)
    waypoint_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    waypoint_label.position.y = 5.9
    waypoint_node.add_child(waypoint_label)

func _stage_spawn_position() -> Vector3:
    match stage_index:
        0:
            return Vector3(-140, 0.1, 12)
        1, 7:
            return Vector3(0, 0.1, 15)
        2:
            return Vector3(140, 0.1, 25)
        5:
            return Vector3(JAMARAT_X + 12, 0.1, 9)
        3:
            return Vector3(280, 0.1, 12)
        4:
            return Vector3(420, 0.1, 12)
        6:
            return Vector3(JAMARAT_X - 12, 0.1, 9)
    return Vector3(0, 0.1, 15)

func _move_to_stage_location() -> void:
    if player == null:
        return
    player.global_position = _stage_spawn_position()
    if waypoint_node != null:
        waypoint_node.position = _stage_spawn_position() + Vector3(0, 0, -8)
    player.velocity = Vector3.ZERO
    if stage_index == 1 and practice_mode == "sai":
        player.global_position = Vector3(-17, 0.1, 34)
        _reset_sai_tracker()
    player.camera_yaw = -PI / 2.0 if practice_mode == "sai" else 0.0
    if player.camera != null:
        player.camera.global_position = player.global_position + player._camera_offset()
        player.camera.look_at(player.global_position + Vector3(0, 1.15, 0), Vector3.UP)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    if "gold" in label.to_lower() or "door" in label.to_lower():
        mat.metallic = 0.62
        mat.roughness = 0.34
    elif "kaaba" in label.to_lower():
        mat.roughness = 0.96
    node.material_override = mat
    node.position = pos
    add_child(node)
    return node

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := CylinderMesh.new()
    mesh.radial_segments = 16
    mesh.rings = 1
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    node.material_override = mat
    node.position = pos
    add_child(node)
    return node

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Pilgrim"
    player.set_script(PlayerScript)
    player.position = Vector3(0,0.1,15)
    add_child(player)

func _build_interface() -> void:
    var layer := CanvasLayer.new()
    layer.name = "CanvasLayer"
    add_child(layer)

    interface_panel = PanelContainer.new()
    var panel := interface_panel
    panel.position = Vector2(18,18)
    var viewport_size := get_viewport().get_visible_rect().size
    panel.custom_minimum_size = Vector2(minf(410.0, viewport_size.x * 0.42), 0)
    panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.055, 0.075, 0.085, 0.94)
    panel_style.border_color = Color(0.66, 0.48, 0.20)
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(12)
    panel_style.content_margin_left = 18
    panel_style.content_margin_right = 18
    panel_style.content_margin_top = 15
    panel_style.content_margin_bottom = 15
    panel.add_theme_stylebox_override("panel", panel_style)
    layer.add_child(panel)
    interface_toggle_button = Button.new()
    interface_toggle_button.text = "☰ Infos"
    interface_toggle_button.custom_minimum_size = Vector2(106, 46)
    interface_toggle_button.position = Vector2(18, 12)
    interface_toggle_button.visible = mobile_mode
    interface_toggle_button.focus_mode = Control.FOCUS_NONE
    _style_ui_button(interface_toggle_button, true)
    interface_toggle_button.pressed.connect(_toggle_interface)
    layer.add_child(interface_toggle_button)
    interface_panel.visible = not mobile_mode
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation",9)
    panel.add_child(content)

    var heading := Label.new()
    heading.text = "HADSCH-SIMULATOR"
    heading.add_theme_font_size_override("font_size",22)
    heading.add_theme_color_override("font_color", Color(0.92, 0.72, 0.34))
    content.add_child(heading)

    progress_label = Label.new()
    progress_label.add_theme_color_override("font_color",Color(0.68,0.48,0.16))
    content.add_child(progress_label)

    stage_title = Label.new()
    stage_title.add_theme_font_size_override("font_size",19)
    stage_title.add_theme_color_override("font_color", Color(0.98, 0.96, 0.88))
    stage_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(stage_title)
    content.add_child(HSeparator.new())

    place_label = Label.new()
    place_label.add_theme_font_size_override("font_size",14)
    place_label.add_theme_color_override("font_color", Color(0.88, 0.72, 0.42))
    content.add_child(place_label)

    stage_body = Label.new()
    stage_body.add_theme_color_override("font_color", Color(0.86, 0.88, 0.87))
    stage_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stage_body.custom_minimum_size = Vector2(maxf(180.0, minf(350.0, viewport_size.x * 0.36)), 82)
    content.add_child(stage_body)

    var practice_nav := HBoxContainer.new()
    practice_nav.add_theme_constant_override("separation", 8)
    content.add_child(practice_nav)
    tawaf_mode_button = Button.new()
    tawaf_mode_button.text = "Tawaf üben"
    _style_ui_button(tawaf_mode_button, true)
    tawaf_mode_button.pressed.connect(func(): _set_practice_mode("tawaf"))
    practice_nav.add_child(tawaf_mode_button)
    sai_mode_button = Button.new()
    sai_mode_button.text = "Sa'i üben"
    _style_ui_button(sai_mode_button, false)
    sai_mode_button.pressed.connect(func(): _set_practice_mode("sai"))
    practice_nav.add_child(sai_mode_button)

    tawaf_label = Label.new()
    tawaf_label.add_theme_font_size_override("font_size", 14)
    tawaf_label.add_theme_color_override("font_color", Color(0.98, 0.78, 0.36))
    tawaf_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    tawaf_label.visible = false
    content.add_child(tawaf_label)

    sai_label = Label.new()
    sai_label.add_theme_font_size_override("font_size", 14)
    sai_label.add_theme_color_override("font_color", Color(0.64, 0.88, 0.72))
    sai_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    sai_label.visible = false
    content.add_child(sai_label)

    jamarat_label = Label.new()
    jamarat_label.add_theme_font_size_override("font_size", 14)
    jamarat_label.add_theme_color_override("font_color", Color(0.98, 0.78, 0.36))
    jamarat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    jamarat_label.visible = false
    content.add_child(jamarat_label)
    jamarat_throw_button = Button.new()
    jamarat_throw_button.text = "Stein werfen"
    _style_ui_button(jamarat_throw_button, true)
    jamarat_throw_button.visible = false
    jamarat_throw_button.disabled = true
    jamarat_throw_button.pressed.connect(_perform_jamarat_throw)
    content.add_child(jamarat_throw_button)

    var nav := HBoxContainer.new()
    content.add_child(nav)
    var prev := Button.new()
    prev.text = "Zurück"
    _style_ui_button(prev, false)
    prev.pressed.connect(_previous_stage)
    nav.add_child(prev)
    var next := Button.new()
    next.text = "Nächster Schritt  →"
    _style_ui_button(next, true)
    next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    next.pressed.connect(_next_stage)
    nav.add_child(next)

    var hint := Label.new()
    hint.text = "Links ziehen zum Laufen · Rechts wischen zum Drehen" if mobile_mode else "Laufen: WASD / Pfeiltasten. Rechts ziehen zum Drehen · Mausrad zum Zoomen."
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_font_size_override("font_size",12)
    content.add_child(hint)

    if mobile_mode:
        _build_touch_hud(layer)
    _layout_mobile_interface()
    get_viewport().size_changed.connect(_layout_mobile_interface)

func _layout_mobile_interface() -> void:
    if not mobile_mode:
        return
    var screen := get_viewport().get_visible_rect().size
    interface_panel.position = Vector2(26, 88)
    interface_panel.custom_minimum_size.x = 420
    interface_panel.reset_size()
    var fit := minf(1.0, (screen.y - 100.0) / maxf(interface_panel.size.y, 1.0))
    interface_panel.scale = Vector2.ONE * fit
    interface_toggle_button.position = Vector2(26, 18)
    interface_toggle_button.custom_minimum_size = Vector2(158, 60)
    status.position = Vector2(198, 18)
    status.size = Vector2(screen.x - 240, 60)
    stick.position = Vector2(56, screen.y - 232)
    quick_throw.position = screen - Vector2(286, 125)
    for i in range(2):
        camera_buttons[i].position = Vector2(screen.x - 120, screen.y * 0.34 + 84 * i)

func _toggle_interface() -> void:
    if interface_panel == null:
        return
    _release_controls()
    interface_panel.visible = not interface_panel.visible
    stick.visible = not interface_panel.visible
    _layout_mobile_interface()
    interface_toggle_button.text = "✕ Schließen" if interface_panel.visible else "☰ Infos"

func _make_camera_button(layer: CanvasLayer, caption: String, offset: Vector2, zoom_amount: float) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(72, 64)
    button.position = offset
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 25)
    _style_ui_button(button, false)
    button.pressed.connect(func():
        if player != null:
            player.zoom_camera(zoom_amount)
    )
    layer.add_child(button)
    camera_buttons.append(button)

func _style_ui_button(button: Button, highlighted: bool) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.43, 0.29, 0.12) if highlighted else Color(0.13, 0.17, 0.18)
    normal.border_color = Color(0.82, 0.62, 0.28)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(7)
    normal.content_margin_left = 12
    normal.content_margin_right = 12
    normal.content_margin_top = 8
    normal.content_margin_bottom = 8
    button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color(0.57, 0.39, 0.16) if highlighted else Color(0.21, 0.26, 0.27)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_color_override("font_color", Color(1.0, 0.96, 0.85))

func _solid(center: Vector3, dimensions: Vector3) -> void:
    var body := StaticBody3D.new()
    var collider := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collider.shape = shape
    body.position = center
    body.add_child(collider)
    add_child(body)

func _build_touch_hud(layer: CanvasLayer) -> void:
    stick = Control.new()
    stick.size = Vector2.ONE * STICK_RADIUS * 2.0
    stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(stick)
    stick.draw.connect(func():
        var center := stick.size / 2.0
        stick.draw_circle(center, STICK_RADIUS, Color("10282ac0"))
        stick.draw_arc(center, STICK_RADIUS, 0, TAU, 64, Color("e6c286"), 3, true)
        stick.draw_circle(center + player.stick_input * 55.0, 32, Color("f6dcaa"))
    )
    status = Label.new()
    status.mouse_filter = Control.MOUSE_FILTER_IGNORE
    status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    status.add_theme_font_size_override("font_size", 22)
    var bg := StyleBoxFlat.new()
    bg.bg_color = Color("10282ae8")
    bg.set_corner_radius_all(14)
    bg.content_margin_left = 22
    status.add_theme_stylebox_override("normal", bg)
    layer.add_child(status)
    quick_throw = Button.new()
    quick_throw.text = "Stein werfen"
    quick_throw.custom_minimum_size = Vector2(220, 76)
    quick_throw.visible = false
    _style_ui_button(quick_throw, true)
    quick_throw.pressed.connect(_perform_jamarat_throw)
    layer.add_child(quick_throw)
    _make_camera_button(layer, "+", Vector2.ZERO, -0.8)
    _make_camera_button(layer, "−", Vector2.ZERO, 0.8)
    for button in [quick_throw, interface_toggle_button]:
        button.add_theme_font_size_override("font_size", 20)

func _release_controls() -> void:
    stick_finger = -1
    look_finger = -1
    if is_instance_valid(stick) and is_instance_valid(player):
        player.stick_input = Vector2.ZERO
        stick.queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
        _release_controls()

func _move_stick(point: Vector2) -> void:
    var offset := point - stick.get_global_rect().get_center()
    var speed := clampf((offset.length() - 10.0) / 55.0, 0.0, 1.0)
    player.stick_input = offset.normalized() * speed
    stick.queue_redraw()

func _input(event: InputEvent) -> void:
    if not mobile_mode or stick == null or interface_panel.visible:
        return
    if event is InputEventScreenTouch:
        if not event.pressed or event.canceled:
            if event.index == stick_finger:
                stick_finger = -1
                _move_stick(stick.get_global_rect().get_center())
            elif event.index == look_finger:
                look_finger = -1
            else:
                return
        elif stick_finger == -1 and stick.get_global_rect().grow(16).has_point(event.position):
            stick_finger = event.index
            _move_stick(event.position)
        else:
            return
    elif event is InputEventScreenDrag:
        if event.index == stick_finger:
            _move_stick(event.position)
        elif event.index == look_finger:
            player.camera_yaw -= event.relative.x * player.touch_camera_sensitivity
        else:
            return
    else:
        return
    get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
    if not mobile_mode or interface_panel.visible or look_finger != -1:
        return
    if event is InputEventScreenTouch and event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
        for button in camera_buttons + [quick_throw]:
            if button.visible and button.get_global_rect().has_point(event.position):
                return
        look_finger = event.index
        get_viewport().set_input_as_handled()

func _update_guidance() -> void:
    var throwing := stage_index in [5, 6]
    var courtyard := stage_index in [1, 7]
    waypoint_node.visible = true
    var message: String = stages[stage_index]["title"] + "   ·   Infos öffnen für den nächsten Schritt"
    if courtyard and practice_mode == "sai":
        waypoint_node.visible = sai_legs < 7
        waypoint_node.position.x = sai_target_x
        waypoint_node.position.z = 34.0
        waypoint_label.text = "AS-SAFA" if sai_target_x < 0 else "AL-MARWA"
        message = sai_label.text
    elif courtyard:
        waypoint_node.visible = false
        message = tawaf_label.text
        if tawaf_laps < 7 and tawaf_tracking_ready:
            message += "   ·   Kaaba links halten"
    elif throwing:
        waypoint_node.visible = not jamarat_throw_button.disabled or jamarat_target_index < (1 if stage_index == 5 else 3)
        waypoint_label.text = "WURFPOSITION"
        message = jamarat_label.text
    else:
        waypoint_label.text = "DEIN LERNORT"
    if mobile_mode:
        if status.text != message:
            status.text = message
        quick_throw.visible = throwing and jamarat_near_target and not interface_panel.visible

func _update_tawaf_tracker() -> void:
    if tawaf_label == null or practice_mode != "tawaf":
        return
    if stage_index != 1 and stage_index != 7:
        tawaf_label.visible = false
        tawaf_tracking_ready = false
        return

    tawaf_label.visible = true
    if player == null:
        return

    if tawaf_laps >= 7:
        return
    var offset := player.global_position
    var radius := Vector2(offset.x, offset.z).length()
    if radius < 5.5 or radius > 24.0:
        tawaf_label.text = "TAWAF-ÜBUNG: Bleib in einem gleichmäßigen Abstand zur Kaaba."
        tawaf_tracking_ready = false
        tawaf_angle_progress = 0.0
        return

    var current_angle := atan2(offset.z, offset.x)
    if not tawaf_tracking_ready:
        last_tawaf_angle = current_angle
        tawaf_tracking_ready = true
        tawaf_label.text = "TAWAF-ÜBUNG: %d von 7 Rundgängen" % tawaf_laps
        return

    var angle_delta := wrapf(current_angle - last_tawaf_angle, -PI, PI)
    last_tawaf_angle = current_angle

    # From above, +Z points down the screen. Backtracking cancels forward motion.
    if absf(angle_delta) < 0.35:
        tawaf_angle_progress = maxf(0.0, tawaf_angle_progress - angle_delta)
        if tawaf_angle_progress >= TAU - 0.00001:
            tawaf_angle_progress = maxf(0.0, tawaf_angle_progress - TAU)
            tawaf_laps += 1
    else:
        tawaf_angle_progress = 0.0

    if tawaf_laps >= 7:
        tawaf_label.text = "ÜBUNG ABGESCHLOSSEN: 7 von 7 Rundgängen"
    else:
        var percent := int((tawaf_angle_progress / TAU) * 100.0)
        tawaf_label.text = "TAWAF-ÜBUNG: %d/7 Rundgänge · nächste Runde %d%%" % [tawaf_laps, percent]

func _reset_tawaf_tracker() -> void:
    tawaf_laps = 0
    tawaf_angle_progress = 0.0
    tawaf_tracking_ready = false
    if tawaf_label != null:
        tawaf_label.text = "TAWAF-ÜBUNG: 0 von 7 Rundgängen"


func _build_sai_area() -> void:
    # Separate practice corridor representing the Safa–Marwa walkway.
    _add_box("Sa'i marble corridor", Vector3(0, -0.02, 34), Vector3(39, 0.12, 8), Color(0.88, 0.87, 0.82))
    _add_box("Sa'i central guide strip", Vector3(0, 0.055, 34), Vector3(28, 0.025, 0.10), Color(0.68, 0.57, 0.35))
    for side in [-1.0, 1.0]:
        for x in range(-16, 17, 8):
            _add_cylinder("Sa'i arcade column", Vector3(float(x), 2.1, 34 + side * 5.2), 0.22, 4.2, Color(0.83, 0.80, 0.72))
    _add_box("Safa marker platform", Vector3(-18, 0.16, 34), Vector3(3.2, 0.32, 8.8), Color(0.63, 0.57, 0.46))
    _add_box("Marwa marker platform", Vector3(18, 0.16, 34), Vector3(3.2, 0.32, 8.8), Color(0.63, 0.57, 0.46))
    _add_location_sign("AS-SAFA", Vector3(-18, 4.2, 29))
    _add_location_sign("AL-MARWA", Vector3(18, 4.2, 29))
    for x in [-4.0, 4.0]:
        var green := _add_box("Sa'i green light zone", Vector3(x, 0.10, 34), Vector3(0.32, 0.035, 7.2), Color(0.20, 0.56, 0.31))
        var glow := StandardMaterial3D.new()
        glow.albedo_color = Color(0.20, 0.56, 0.31)
        glow.emission_enabled = true
        glow.emission = Color(0.10, 0.42, 0.18)
        glow.emission_energy_multiplier = 0.6
        green.material_override = glow

func _set_practice_mode(mode: String) -> void:
    if stage_index != 1 or player == null:
        return
    practice_mode = mode
    _reset_tawaf_tracker()
    _reset_sai_tracker()
    tawaf_label.visible = (mode == "tawaf")
    sai_label.visible = (mode == "sai")
    tawaf_mode_button.disabled = (mode == "tawaf")
    sai_mode_button.disabled = (mode == "sai")
    _move_to_stage_location()
    if mobile_mode and interface_panel.visible:
        _toggle_interface()

func _reset_sai_tracker() -> void:
    sai_legs = 0
    sai_target_x = -17.0
    sai_tracking_started = false
    if sai_label != null:
        sai_label.text = "SA'I-ÜBUNG: Starte bei As-Safa."

func _update_sai_tracker() -> void:
    if sai_label == null or practice_mode != "sai":
        return
    if stage_index != 1 or player == null:
        sai_label.visible = false
        return
    sai_label.visible = true
    if sai_legs >= 7:
        return
    var distance_to_target := absf(player.global_position.x - sai_target_x)
    var lane_distance := absf(player.global_position.z - 34.0)
    if lane_distance > 5.0:
        sai_label.text = "Bleib auf dem markierten Weg zwischen As-Safa und Al-Marwa."
        return
    if not sai_tracking_started:
        if absf(player.global_position.x + 17.0) <= 2.8:
            sai_tracking_started = true
            sai_target_x = 17.0
            sai_label.text = "Start bei As-Safa. Gehe jetzt zu Al-Marwa."
        else:
            sai_label.text = "Gehe zum Startpunkt As-Safa."
        return
    if distance_to_target <= 2.8:
        sai_legs += 1
        if sai_legs >= 7:
            sai_label.text = "ÜBUNG ABGESCHLOSSEN: 7 von 7 Wegstrecken. Ende bei Al-Marwa."
            sai_tracking_started = false
            return
        sai_target_x = -17.0 if sai_target_x > 0.0 else 17.0
        var target_name := "As-Safa" if sai_target_x < 0.0 else "Al-Marwa"
        sai_label.text = "Sa'i: %d/7 Wegstrecken. Weiter zu %s." % [sai_legs, target_name]
    else:
        var target_name := "Al-Marwa" if sai_target_x > 0.0 else "As-Safa"
        sai_label.text = "Sa'i: %d/7 · Ziel: %s" % [sai_legs, target_name]


func _reset_jamarat_tracker() -> void:
    jamarat_target_index = 0
    jamarat_throws = 0
    jamarat_near_target = false
    if jamarat_label != null:
        if stage_index == 5:
            jamarat_label.text = "Eid-Tag: Übe hier nur Jamrat al-Aqaba. Gehe nahe an die markierte Säule."
        elif stage_index == 6:
            jamarat_label.text = "Taschriq-Übung: Kleine, mittlere, dann Jamrat al-Aqaba – jeweils sieben Würfe."
        jamarat_throw_button.disabled = true
        jamarat_throw_button.text = "Gehe zur Ziel-Jamra"

func _update_jamarat_tracker() -> void:
    if jamarat_label == null or (stage_index != 5 and stage_index != 6):
        return
    if jamarat_target_index >= (1 if stage_index == 5 else 3):
        jamarat_near_target = false
        jamarat_throw_button.disabled = true
        jamarat_throw_button.text = "Übung abgeschlossen"
        return
    var pillar_index := 2 if stage_index == 5 else jamarat_target_index
    var target_x := JAMARAT_X - 12.0 + float(pillar_index) * 12.0
    var distance := Vector2(player.global_position.x - target_x, player.global_position.z).length()
    jamarat_near_target = distance <= 5.8
    var names := ["Kleine Jamra", "Mittlere Jamra", "Jamrat al-Aqaba"]
    var target_name: String = names[pillar_index]
    waypoint_node.position.x = target_x
    waypoint_node.position.z = 3.5
    if jamarat_near_target:
        jamarat_throw_button.disabled = false
        jamarat_throw_button.text = "Stein werfen"
        jamarat_label.text = "%s: %d von 7 Würfen. Tippe auf „Stein werfen“." % [target_name, jamarat_throws]
    else:
        jamarat_throw_button.disabled = true
        jamarat_throw_button.text = "Gehe zur Ziel-Jamra"
        jamarat_label.text = "Ziel: %s · %d/7. Nähere dich der markierten Säule." % [target_name, jamarat_throws]

func _perform_jamarat_throw() -> void:
    if not jamarat_near_target or (stage_index != 5 and stage_index != 6):
        return
    jamarat_throws += 1
    if jamarat_throws >= 7:
        jamarat_throws = 0
        jamarat_target_index += 1
        var max_targets := 1 if stage_index == 5 else 3
        if jamarat_target_index >= max_targets:
            jamarat_near_target = false
            jamarat_label.text = "Lernübung abgeschlossen. Die tatsächlichen Zeiten und Regeln sind gesondert zu beachten."
            jamarat_throw_button.text = "Abgeschlossen"
            jamarat_throw_button.disabled = true
            return
        _update_jamarat_tracker()
    else:
        _update_jamarat_tracker()

func _update_stage() -> void:
    var item: Dictionary = stages[stage_index]
    progress_label.text = "ABSCHNITT %d VON %d" % [stage_index+1,stages.size()]
    stage_title.text = item["title"]
    place_label.text = "Ort: " + item["place"]
    stage_body.text = item["body"]
    _reset_tawaf_tracker()
    _reset_sai_tracker()
    practice_mode = "tawaf"
    tawaf_label.visible = (stage_index == 1 or stage_index == 7)
    sai_label.visible = false
    tawaf_mode_button.visible = (stage_index == 1)
    sai_mode_button.visible = (stage_index == 1)
    tawaf_mode_button.disabled = false
    sai_mode_button.disabled = false
    jamarat_label.visible = (stage_index == 5 or stage_index == 6)
    jamarat_throw_button.visible = (stage_index == 5 or stage_index == 6)
    _reset_jamarat_tracker()
    _move_to_stage_location()
    if mobile_mode and interface_panel.visible:
        _toggle_interface()

func _next_stage() -> void:
    if stage_index == stages.size() - 1:
        return
    stage_index = mini(stage_index+1,stages.size()-1)
    _update_stage()

func _previous_stage() -> void:
    if stage_index == 0:
        return
    stage_index = maxi(stage_index-1,0)
    _update_stage()

