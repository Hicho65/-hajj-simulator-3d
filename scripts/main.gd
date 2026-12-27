extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var guide = preload("res://scripts/kaaba_guide.gd").new()
var academy = preload("res://scripts/academy.gd").new()
var journey = preload("res://scripts/journey.gd").new()
var player: CharacterBody3D
var stage_index := 0
var visit := 0
var saved_visit := []
var trip_name := Label.new()
var next_place := Button.new()
var stage_title: Label
var stage_body: Label
var progress_label: Label
var place_label: Label
var pilgrim_nodes: Array[Node3D] = []
var pilgrim_angles: Array[float] = []
const Pilgrim = preload("res://scripts/pilgrim.gd")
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
var animation_debt := PackedFloat32Array()
var crowd_frame := 0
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
    _build_world()
    _build_hajj_locations()
    _build_sai_area()
    preload("res://scripts/architecture.gd").new().build(self)
    for element in get_children():
        if element is GeometryInstance3D and element.visibility_range_end == 0:
            element.visibility_range_end = 129.0 if element is MultiMeshInstance3D else 95.0
    _build_lanterns()
    _build_waypoint()
    _build_player()
    _build_interface()
    add_child(journey)
    journey.setup(self)
    add_child(academy)
    academy.setup(self)
    add_child(guide)
    guide.setup(self)
    animation_debt.resize(pilgrim_nodes.size())
    build_flock()
    if mobile_mode:
        _enable_button_touch()
    _update_stage()

func _process(delta: float) -> void:
    if academy.panel.visible:
        return
    if visit!=0:
        if player.position.y < -2:
            spawn_visit()
        _update_crowd(delta)
        return
    if waypoint_node != null:
        waypoint_node.position.y = 0.15 + sin(Time.get_ticks_msec() * 0.002) * 0.16
        waypoint_light.light_energy = 1.8 + sin(Time.get_ticks_msec() * 0.003) * 0.45
    if journey.step in [6,15,19]:
        _update_tawaf_tracker()
    elif journey.step in [9,16]:
        _update_sai_tracker()
    _update_jamarat_tracker()
    if player.global_position.y < -3.0:
        _move_to_stage_location()
    _update_guidance()
    _update_crowd(delta)

var local_time := 0.0

func _update_crowd(delta: float) -> void:
    local_time += delta
    crowd_frame += 1
    move_flock()
    var loop := visit==1 or (visit==0 and stage_index in [1,7] and practice_mode != "sai")
    var visible_count := pilgrim_nodes.size() if loop or visit==2 else (10 if mobile_mode else 16)
    for i in range(visible_count):
        var person = pilgrim_nodes[i]
        var speed := 0.0
        if visit==2:
            var phase := TAU*(i*.382+local_time*.013)
            var lane := (i%10-4.5)*3.0
            var across := i%4==0
            var path := 13.5*sin(phase)
            var drift := .87*cos(phase)
            person.position = Vector3(840+path,-.035,4+(i%7)*3+drift) if across else Vector3(840+lane+drift,-.035,5+path)
            person.rotation.y = atan2(13.5*cos(phase),-.87*sin(phase)) if across else atan2(-.87*sin(phase),13.5*cos(phase))
            speed = absf(cos(phase))*1.1
        elif loop:
            var ring := int(i / crowd_ring_size)
            var radius := 10.0+ring*1.35
            var omega := .14-ring*.008
            pilgrim_angles[i] -= delta*omega
            var angle: float = pilgrim_angles[i]
            person.position = Vector3(cos(angle)*radius,-.035,sin(angle)*radius)
            person.rotation.y = PI-angle
            speed = radius*omega
        else:
            var lane := 1 if i%2==0 else -1
            var a := TAU*(i*.382 + local_time*.014)
            var group := int(i/2)
            match stage_index:
                0:
                    var x := -140.0 + lane*(3.25+.43*cos(a))
                    person.position = Vector3(x,-.018,1.3+12.4*sin(a))
                    person.rotation.y = atan2(-lane*.43*sin(a),12.4*cos(a))
                    speed = absf(cos(a))*1.09
                1:
                    var x := 16.8*sin(a)
                    person.position = Vector3(x,.047,34.0+lane*(1.3+.66*(group%3)))
                    person.rotation.y = atan2(16.8*cos(a),.35*sin(a))
                    speed = absf(cos(a))*1.48
                2:
                    var z := 1.0+18.0*sin(a)
                    person.position = Vector3(116.5+(i%6)*9,-.035,z)
                    person.rotation.y = atan2(.16*sin(a),cos(a))
                    speed = absf(cos(a))*1.58
                3:
                    person.position = Vector3(280+lane*(4.4+5.4*(group%4)),-.04,3.8+11*int(group/4)+.48*sin(i*3.1))
                    person.rotation.y = PI+.42*sin(i)
                4:
                    person.position = Vector3(404.0+(group%5)*7.0,-.04,-8.0+8*(i%2)+16*int(group/5))
                    person.rotation.y = i*1.55
                5,6:
                    person.position = Vector3(JAMARAT_X+18.0*sin(a),-.04,-5.0-(i%3)*1.6)
                    person.rotation.y = atan2(18*cos(a),sin(a))
                    speed = absf(cos(a))*1.58
        # Positions follow every rendered frame. Stagger distant bone updates only.
        animation_debt[i] += delta
        if not mobile_mode or delta==0 or person.position.distance_squared_to(player.position)<144 or (i+crowd_frame)%2==0:
            person.animate(animation_debt[i],speed/person.scale.y)
            animation_debt[i] = 0

func _prepare_location() -> void:
    var night := stage_index == 4 and visit==0
    var env: Environment = $Atmosphere.environment
    var sky := env.sky.sky_material as ProceduralSkyMaterial
    sky.sky_top_color = Color("080f2b") if night else Color("285279")
    sky.sky_horizon_color = Color("524465") if night else Color("dbc19f")
    env.fog_light_color = Color("3c4666") if night else Color("e6c6a9")
    env.ambient_light_color = Color("a3b8f5") if night else Color("d4cbbd")
    env.ambient_light_energy = .41 if night else .54
    $Sun.light_color = Color("a3c6ff") if night else Color("ffedcf")
    $Sun.light_energy = .4 if night else 1.32
    $Sun.rotation_degrees = Vector3(-32,50,0) if night else Vector3(-43,-32,0)
    $CampLights.visible = night
    var loop := visit==1 or (visit==0 and stage_index in [1,7] and practice_mode != "sai")
    for i in range(pilgrim_nodes.size()):
        pilgrim_nodes[i].visible = loop or visit==2 or i < (10 if mobile_mode else 16)
    _update_crowd(0)

func _build_lanterns() -> void:
    var lamps := Node3D.new()
    lamps.name = "CampLights"
    add_child(lamps)
    for z in [4.0,12.0]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(421,1.42,z)
        lamp.light_color = Color("ffb454")
        lamp.omni_range = 8.0
        lamp.light_energy = 2.2
        lamp.shadow_enabled = false
        lamps.add_child(lamp)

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
    world_env.name = "Atmosphere"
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
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.05
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 36.0 if mobile_mode else 80.0
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if mobile_mode else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
    sun.light_color = Color("ffedcf")
    sun.light_energy = 1.32
    env.fog_enabled = true
    env.fog_light_color = Color("e6c6a9")
    env.fog_density = 0.003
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
    _solid(Vector3(0, 3.75, 0), Vector3(7.98, 7.50, 7.98))
    _add_box("Kaaba base", Vector3(0,0.12,0), Vector3(7.9,0.24,7.9), Color(0.65,0.63,0.58))
    _add_box("Kaaba", Vector3(0,3.75,0), Vector3(7.5,7.5,7.5), Color(0.055,0.055,0.06))
    var arch_mesh := _arch_mesh()
    _arch(arch_mesh, Vector3(-140, 2.2, -8), 0, 5, 1.8)
    _build_tawaf_floor_inlays()
    _build_courtyard_details()
    _build_haram_architecture()
    _build_haram_lighting_details()

    var crowd_count := 28 if mobile_mode else 52
    crowd_ring_size = int(ceil(float(crowd_count) / 4.0))
    for i in range(crowd_count):
        var ring_index := int(i / crowd_ring_size)
        var position_in_ring := i % crowd_ring_size
        var angle := TAU * float(position_in_ring) / float(crowd_ring_size) + float(ring_index) * 0.37 + .062 * sin(i*8.15)
        var radius := 10.0 + float(ring_index) * 1.35
        var pilgrim := _create_crowd_pilgrim(i)
        pilgrim.position = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
        pilgrim.rotation.y = PI - angle
        add_child(pilgrim)
        pilgrim_nodes.append(pilgrim)
        pilgrim_angles.append(angle)


func _create_crowd_pilgrim(index: int) -> Node3D:
    var model := Pilgrim.new()
    model.name = "Pilgrim_%02d" % index
    model.phase = fmod(index*1.73,TAU)
    model.build(index%8,mobile_mode)
    var width := .91 + .045*float((index*3)%6)
    model.scale = Vector3(width,.91+.025*float(index%7),width)
    return model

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

var fronds: ArrayMesh

func _add_palm(center: Vector3) -> void:
    var trunk := _add_cylinder("Date palm",center+Vector3(0,2.1,0),0.19,4.2,Color("73513a"))
    trunk.mesh.top_radius = 0.135
    if fronds == null:
        var surface := SurfaceTool.new()
        surface.begin(Mesh.PRIMITIVE_TRIANGLES)
        for i in range(17):
            var theta := i * 2.4
            var ray := Vector3(cos(theta),0,sin(theta))
            var side := ray.cross(Vector3.UP)
            var length := 2.64 - i*0.087
            var tint := Color("365528").lerp(Color("879e44"),i/18.0)
            for k in range(13):
                var t := k/13.0
                var u := (k+1)/13.0
                var a := ray*length*t+Vector3.UP*(t*(1.9+i*0.065)-t*t*length*1.15)
                var b := ray*length*u+Vector3.UP*(u*(1.9+i*0.065)-u*u*length*1.15)
                _quad(surface,a-side*0.025,b-side*0.02,b+side*0.02,a+side*0.025,tint)
                var spread := 0.34*sin(PI*(t+0.07))
                for signum in [-1,1]:
                    var blade := side*float(signum)*spread + ray*0.3 - Vector3.UP*spread*0.65
                    _quad(surface,a,b,b+blade*0.91,a+blade,tint.lightened(0.035*(k%3)))
        surface.generate_normals()
        var mat := StandardMaterial3D.new()
        mat.vertex_color_use_as_albedo = true
        mat.cull_mode = BaseMaterial3D.CULL_DISABLED
        surface.set_material(mat)
        fronds = surface.commit()
    var crown := MeshInstance3D.new()
    crown.mesh = fronds
    crown.position = center + Vector3.UP*4.18
    crown.rotation.y = center.x*1.7 + center.z
    add_child(crown)

func _build_haram_architecture() -> void:
    var gold := Color(0.67, 0.46, 0.16)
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
        dome.position = Vector3(x, 14.4, -39.0)
        var dome_mat := StandardMaterial3D.new()
        dome_mat.albedo_color = Color(0.66, 0.68, 0.64)
        dome_mat.roughness = 0.72
        dome.material_override = dome_mat
        add_child(dome)
        _add_cylinder("Dome gold finial", Vector3(x, 15.8, -39.0), 0.09, 0.65, gold)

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
    for x in [-145,-135]:
        _solid(Vector3(x,2.2,-8),Vector3(1.1,4.4,1.1))
    _add_box("Miqat entrance left", Vector3(-145, 2.2, -8), Vector3(1.0, 4.4, 1.0), Color(0.82, 0.78, 0.68))
    _add_box("Miqat entrance right", Vector3(-135, 2.2, -8), Vector3(1.0, 4.4, 1.0), Color(0.82, 0.78, 0.68))
    _add_box("Miqat entrance top", Vector3(-140, 4.4, -8), Vector3(11.0, 0.8, 1.2), Color(0.82, 0.78, 0.68))

    _add_location_platform("Mina ground", Vector3(140, -0.3, 0), Color(0.76, 0.73, 0.64))
    _add_location_sign("MINA · ZELTSTADT", Vector3(140, 6.3, 10))
    _add_location_platform("Arafat ground", Vector3(280, -0.3, 0), Color(0.78, 0.69, 0.53))
    _add_location_sign("ARAFAT · EBENE DES WUQUF", Vector3(280, 5.0, -5))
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
        _add_box("Jamra wall",Vector3(pillar_x,2,0),Vector3(4.6,4,.58),Color("bfb59f"))
        _solid(Vector3(pillar_x, 2, 0), Vector3(4.6,4,.58))
        _solid(Vector3(pillar_x, .36, 0), Vector3(6.6,.78,4.3))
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
                var glass := _add_cylinder("Lantern glass",Vector3(x+2,1.32,z),.146,.46,Color("ffcc81"))
                glass.material_override.emission_enabled = true
                glass.material_override.emission = Color("ffb357")
                glass.material_override.emission_energy_multiplier = 1.8
                _add_cylinder("Lantern lid",Vector3(x+2,1.58,z),.21,.08,Color("483839"))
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
    beam_mesh.height = 2.4
    beam.mesh = beam_mesh
    var beam_mat := StandardMaterial3D.new()
    beam_mat.albedo_color = Color(0.95, 0.68, 0.20, 0.30)
    beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    beam.material_override = beam_mat
    beam.position.y = 1.2
    waypoint_node.add_child(beam)

    var beacon := MeshInstance3D.new()
    var beacon_mesh := SphereMesh.new()
    beacon_mesh.radial_segments = 16
    beacon_mesh.rings = 8
    beacon_mesh.radius = 0.18
    beacon_mesh.height = 0.36
    beacon.mesh = beacon_mesh
    var beacon_mat := StandardMaterial3D.new()
    beacon_mat.albedo_color = Color(1.0, 0.76, 0.28)
    beacon_mat.emission_enabled = true
    beacon_mat.emission = Color(1.0, 0.55, 0.12)
    beacon_mat.emission_energy_multiplier = 1.4
    beacon.material_override = beacon_mat
    beacon.position.y = 2.4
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
    waypoint_label.position.y = 3.0
    waypoint_node.add_child(waypoint_label)

func _stage_spawn_position() -> Vector3:
    match stage_index:
        0:
            return Vector3(-140, 0.1, 12)
        1, 7:
            return Vector3(-1,0,1).normalized()*15+Vector3.UP*.1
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
    _prepare_location()
    player.reset_action()
    player.global_position = _stage_spawn_position()
    if waypoint_node != null:
        waypoint_node.position = _stage_spawn_position() + Vector3(0, 0, -8)
    player.velocity = Vector3.ZERO
    player.avatar.position.y = .116 if practice_mode == "sai" else .024
    if stage_index == 1 and practice_mode == "sai":
        player.global_position = Vector3(-17, 0.1, 34)
        _reset_sai_tracker()
    player.camera_tilt = 0
    player.camera_yaw = -PI / 2.0 if practice_mode == "sai" else 0.0
    if stage_index in [1,7] and practice_mode=="tawaf":
        player.camera_yaw = -PI/4
        player.camera_tilt = -.32
    player.rotation.y = player.camera_yaw+PI
    if player.camera != null:
        player.camera.global_position = player.global_position + player._camera_offset()
        player.camera.look_at(player.global_position + player._focus(), Vector3.UP)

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

    var heading := trip_name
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
    var next := next_place
    next.text = "Ort wechseln  →"
    _style_ui_button(next, true)
    next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    next.pressed.connect(_next_stage)
    nav.add_child(next)

    var shadows := CheckButton.new()
    shadows.text = "Sonnenschatten"
    shadows.button_pressed = true
    shadows.toggled.connect(func(on: bool): $Sun.shadow_enabled = on)
    content.add_child(shadows)
    var hint := Label.new()
    hint.text = "Links ziehen zum Laufen · Rechts wischen zum Umschauen" if mobile_mode else "F: Handeln · WASD: Laufen. Rechts ziehen zum Drehen · Mausrad zum Zoomen."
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
    player.follow_ring = false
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

# Older Godot versions only translate the first finger to a GUI mouse click.
# Track each tap separately so that the thumb operating the stick can stay down.
var touch_actions: Array[Node] = []
var captured := {}
var previous_emulation := false

func _enable_button_touch() -> void:
    previous_emulation = Input.emulate_mouse_from_touch
    Input.emulate_mouse_from_touch = false
    touch_actions = find_children("*","BaseButton",true,false)

func _exit_tree() -> void:
    if mobile_mode and not touch_actions.is_empty():
        Input.emulate_mouse_from_touch = previous_emulation

func _can_tap(button: BaseButton) -> bool:
    if button.disabled or not button.is_visible_in_tree():
        return false
    if academy.panel.visible:
        return academy.panel.is_ancestor_of(button)
    if journey.sheet.visible:
        return journey.sheet.is_ancestor_of(button)
    if button==academy.menu:
        return true
    if interface_panel.visible:
        return button == interface_toggle_button or interface_panel.is_ancestor_of(button)
    return true

func _button_input(event: InputEvent) -> bool:
    if event is InputEventScreenDrag:
        return captured.has(event.index)
    if not event is InputEventScreenTouch:
        return false
    if event.pressed and not event.canceled:
        for button: BaseButton in touch_actions:
            if _can_tap(button) and button.get_global_rect().has_point(event.position):
                if not captured.values().has(button):
                    captured[event.index] = button
                    button.self_modulate = Color(.83,.83,.83)
                return true
    elif captured.has(event.index):
        var button: BaseButton = captured[event.index]
        captured.erase(event.index)
        button.self_modulate = Color.WHITE
        if not event.canceled and _can_tap(button) and button.get_global_rect().has_point(event.position):
            if button.toggle_mode:
                button.button_pressed = not button.button_pressed
            button.pressed.emit()
        return true
    return false

func _release_controls() -> void:
    for button in captured.values():
        button.self_modulate = Color.WHITE
    captured.clear()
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
    if mobile_mode and _button_input(event):
        get_viewport().set_input_as_handled()
        return
    if guide.overlay.visible or academy.panel.visible or journey.sheet.visible or not mobile_mode or stick == null or interface_panel.visible:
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
            player.orbit_camera(event.relative)
        else:
            return
    else:
        return
    get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
    if guide.overlay.visible or academy.panel.visible or journey.sheet.visible or not mobile_mode or interface_panel.visible or look_finger != -1:
        return
    if event is InputEventScreenTouch and event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
        for button in camera_buttons + [quick_throw]:
            if button.visible and button.get_global_rect().has_point(event.position):
                return
        look_finger = event.index
        get_viewport().set_input_as_handled()

func _update_guidance() -> void:
    journey.update()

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
    if radius < 9.0 or radius > 24.0:
        tawaf_label.text = "TAWAF-ÜBUNG: Bleib in einem gleichmäßigen Abstand zur Kaaba."
        tawaf_tracking_ready = false
        tawaf_angle_progress = 0.0
        return

    var current_angle := atan2(offset.z, offset.x)
    if not tawaf_tracking_ready:
        if absf(wrapf(current_angle-3*PI/4,-PI,PI))>.13:
            tawaf_label.text = "Beginne wieder auf Höhe des Schwarzen Steins."
            return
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
        tawaf_tracking_ready = false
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
    _add_box("Safa marker platform", Vector3(-18, 0.013, 34), Vector3(3.2, 0.09, 8.8), Color(0.63, 0.57, 0.46))
    _add_box("Marwa marker platform", Vector3(18, 0.013, 34), Vector3(3.2, 0.09, 8.8), Color(0.63, 0.57, 0.46))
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
    if not journey.changing:
        journey.select(9 if mode == "sai" else 6)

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
        jamarat_throw_button.disabled = player.busy()
        jamarat_throw_button.text = "Stein werfen"
        jamarat_label.text = "%s: %d von 7 Würfen. Tippe auf „Stein werfen“." % [target_name, jamarat_throws]
    else:
        jamarat_throw_button.disabled = true
        jamarat_throw_button.text = "Gehe zur Ziel-Jamra"
        jamarat_label.text = "Ziel: %s · %d/7. Nähere dich der markierten Wand." % [target_name, jamarat_throws]

func _perform_jamarat_throw() -> void:
    if journey.step == 14 or not jamarat_near_target or (stage_index != 5 and stage_index != 6):
        return
    if player.busy():
        return
    var center := Vector3(JAMARAT_X - 12 + 12*(2 if stage_index == 5 else jamarat_target_index),0,0)
    var normal := player.global_position-center
    normal.y = 0
    var point := center+Vector3(clampf(normal.x*.45,-1.7,1.7),0,1.2 if normal.z>=0 else -1.2)
    point.y = .42
    player.throw_at(point)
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
    progress_label.text = "ABSCHNITT %d VON %d" % [stage_index+1,2 if academy.short_trip else stages.size()]
    stage_title.text = item["title"]
    place_label.text = "Ort: " + item["place"]
    stage_body.text = item["body"]
    trip_name.text = "UMRA · LERNREISE" if academy.short_trip else "TAMATTU · LERNREISE"
    next_place.disabled = stage_index >= (1 if academy.short_trip else 7)
    if academy.short_trip:
        stage_body.text = "Bereite dich auf die Umra vor. Fasse die Absicht vor dem Überschreiten der Miqat-Grenze und sprich die Talbiya." if stage_index==0 else "Beginne den Tawaf am Schwarzen Stein. Nach dem Gebet und Zamzam folgen Sa’i und das Kürzen der Haare."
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
    if not journey.changing:
        journey.select(journey.FIRST[stage_index])

func _next_stage() -> void:
    if stage_index == stages.size() - 1 or (academy.short_trip and stage_index>=1):
        return
    stage_index = mini(stage_index+1,stages.size()-1)
    _update_stage()

func _previous_stage() -> void:
    if stage_index == 0:
        return
    stage_index = maxi(stage_index-1,0)
    _update_stage()


func enter_city(index: int) -> void:
    if visit!=0 or not academy.home.is_visible_in_tree():
        return
    _release_controls()
    saved_visit = [player.transform,player.camera_yaw,player.camera_tilt,player.camera_distance,player.camera_height,player.follow_ring,interface_panel.visible,player.avatar.position.y]
    visit = index
    guide.visible = visit==1
    interface_panel.hide()
    interface_toggle_button.hide()
    if mobile_mode:
        quick_throw.hide()
        stick.show()
    journey.hide()
    waypoint_node.hide()
    academy.panel.hide()
    academy.menu.text = "Zurück"
    academy.menu.show()
    player.follow_ring = false
    player.process_mode = Node.PROCESS_MODE_INHERIT
    spawn_visit()
    _prepare_location()

func spawn_visit() -> void:
    player.position = Vector3(-11,.1,11) if visit==1 else Vector3(840,.1,18)
    player.avatar.position.y = .024
    player.camera_yaw = -.70 if visit==1 else 0
    player.camera_tilt = -.32
    player.camera_distance = 5.1
    player.camera_height = 2.8
    player.rotation.y = player.camera_yaw+PI
    player.velocity = Vector3.ZERO
    snap_view()

func snap_view() -> void:
    player.camera.global_position = player.position+player._camera_offset()
    player.camera.look_at(player.position+player._focus(),Vector3.UP)

func exit_city() -> void:
    guide.hide()
    if guide.evening:
        guide.toggle_light()
    visit = 0
    player.transform = saved_visit[0]
    player.camera_yaw = saved_visit[1]
    player.camera_tilt = saved_visit[2]
    player.camera_distance = saved_visit[3]
    player.camera_height = saved_visit[4]
    player.follow_ring = saved_visit[5]
    interface_panel.visible = saved_visit[6]
    player.avatar.position.y = saved_visit[7]
    interface_toggle_button.visible = mobile_mode
    if mobile_mode:
        stick.visible = not interface_panel.visible
    academy.menu.text = "Lernen"
    journey.show()
    snap_view()
    _prepare_location()
    journey.update()

var wings := MultiMesh.new()

func build_flock() -> void:
    var flock := MultiMeshInstance3D.new()
    var wing := SphereMesh.new()
    wing.radial_segments = 8
    wing.rings = 4
    var tint := StandardMaterial3D.new()
    tint.albedo_color = Color("565055")
    wing.material = tint
    wings.transform_format = MultiMesh.TRANSFORM_3D
    wings.mesh = wing
    wings.instance_count = 28
    flock.multimesh = wings
    flock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(flock)

func move_flock() -> void:
    var center := Vector3(840 if visit==2 else 0,0,0)
    for i in range(14):
        var angle := local_time*.24+i*.091+sin(i*7.0)*.21
        var radius := 19+4*cos(i*1.52)
        var at := center+Vector3(radius*cos(angle),13+2*sin(i*3.4+local_time*.67),radius*sin(angle))
        for j in range(2):
            var side := 2*j-1
            var bank := side*(.18+.63*sin(local_time*14+i*1.6))
            var rot := Basis(Vector3.UP,-angle)*Basis(Vector3.BACK,bank)
            wings.set_instance_transform(2*i+j,Transform3D(rot*Basis.from_scale(Vector3(.43,.066,.155)),at+rot*Vector3(.19*side,0,0)))
