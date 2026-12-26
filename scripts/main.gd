extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody3D
var stage_index := 0
var stage_title: Label
var stage_body: Label
var progress_label: Label
var place_label: Label
var pilgrim_nodes: Array[MeshInstance3D] = []
var pilgrim_angles: Array[float] = []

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
    _build_world()
    _build_player()
    _build_interface()
    _update_stage()

func _process(delta: float) -> void:
    for i in range(pilgrim_nodes.size()):
        pilgrim_angles[i] += delta * (0.12 if i % 2 == 0 else -0.10)
        var radius := 10.5 + float(i % 4) * 1.15
        var angle: float = pilgrim_angles[i]
        pilgrim_nodes[i].position = Vector3(cos(angle) * radius, 0.78, sin(angle) * radius)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.88)
    env.ambient_light_energy = 0.75
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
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
    _add_box("Kaaba base", Vector3(0,0.12,0), Vector3(7.9,0.24,7.9), Color(0.65,0.63,0.58))
    _add_box("Kaaba", Vector3(0,3.2,0), Vector3(7.5,6.4,7.5), Color(0.055,0.055,0.06))
    _add_box("Kaaba gold band", Vector3(0,5.35,0), Vector3(7.58,0.34,7.58), Color(0.78,0.57,0.16))
    _add_box("Kaaba upper gold trim", Vector3(0,6.25,0), Vector3(7.56,0.12,7.56), Color(0.62,0.45,0.14))
    _add_box("Kaaba door", Vector3(0,1.9,3.79), Vector3(1.15,2.25,0.08), Color(0.72,0.52,0.15))

    for i in range(24):
        var angle := TAU * float(i) / 24.0
        _add_cylinder("Arcade column", Vector3(cos(angle)*20.0,2.3,sin(angle)*20.0), 0.48,4.6,Color(0.94,0.92,0.86))
    for i in range(24):
        var angle := TAU * (float(i) + 0.5) / 24.0
        var beam := _add_box("Inner arcade lintel", Vector3(cos(angle)*20.0,4.55,sin(angle)*20.0), Vector3(5.25,0.42,0.72), Color(0.91,0.88,0.79))
        beam.rotation.y = -angle

    for i in range(16):
        var angle := TAU * float(i) / 16.0
        _add_cylinder("Outer pillar", Vector3(cos(angle)*31.0,2.1,sin(angle)*31.0), 0.38,4.2,Color(0.88,0.87,0.82))
        var outer_beam := _add_box("Outer arcade lintel", Vector3(cos(angle + TAU / 32.0)*31.0,4.25,sin(angle + TAU / 32.0)*31.0), Vector3(6.0,0.38,0.62), Color(0.86,0.83,0.75))
        outer_beam.rotation.y = -(angle + TAU / 32.0)

    for x in range(-4,5):
        for z in range(-4,5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var h := 5.0 + float(abs(x*3+z*5) % 5) * 2.0
            _add_box("Distant building", Vector3(x*17.0,h*0.5-0.4,z*17.0), Vector3(8,h,8), Color(0.72,0.65,0.54))

    for i in range(44):
        var angle := TAU * float(i) / 44.0
        var radius := 10.5 + float(i % 4) * 1.15
        var pilgrim := MeshInstance3D.new()
        var capsule := CapsuleMesh.new()
        capsule.radius = 0.27
        capsule.height = 1.5
        pilgrim.mesh = capsule
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.92,0.91,0.85) if i % 3 != 0 else Color(0.3,0.42,0.58)
        pilgrim.material_override = mat
        pilgrim.position = Vector3(cos(angle)*radius,0.78,sin(angle)*radius)
        add_child(pilgrim)
        pilgrim_nodes.append(pilgrim)
        pilgrim_angles.append(angle)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    node.material_override = mat
    node.position = pos
    add_child(node)
    return node

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    node.material_override = mat
    node.position = pos
    add_child(node)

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

    var panel := PanelContainer.new()
    panel.position = Vector2(22,20)
    panel.custom_minimum_size = Vector2(390,0)
    layer.add_child(panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation",9)
    panel.add_child(content)

    var heading := Label.new()
    heading.text = "HADSCH-SIMULATOR"
    heading.add_theme_font_size_override("font_size",22)
    content.add_child(heading)

    progress_label = Label.new()
    progress_label.add_theme_color_override("font_color",Color(0.68,0.48,0.16))
    content.add_child(progress_label)

    stage_title = Label.new()
    stage_title.add_theme_font_size_override("font_size",19)
    stage_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(stage_title)
    content.add_child(HSeparator.new())

    place_label = Label.new()
    place_label.add_theme_font_size_override("font_size",14)
    content.add_child(place_label)

    stage_body = Label.new()
    stage_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stage_body.custom_minimum_size = Vector2(350,105)
    content.add_child(stage_body)

    var nav := HBoxContainer.new()
    content.add_child(nav)
    var prev := Button.new()
    prev.text = "Zurück"
    prev.pressed.connect(_previous_stage)
    nav.add_child(prev)
    var next := Button.new()
    next.text = "Nächster Schritt  →"
    next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    next.pressed.connect(_next_stage)
    nav.add_child(next)

    var hint := Label.new()
    hint.text = "Laufen: WASD / Pfeiltasten oder Touch-Steuerung unten rechts."
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_font_size_override("font_size",12)
    content.add_child(hint)

    _make_touch_button(layer,"▲",Vector2(-150,-190),"move_forward")
    _make_touch_button(layer,"▼",Vector2(-150,-75),"move_back")
    _make_touch_button(layer,"◀",Vector2(-265,-75),"move_left")
    _make_touch_button(layer,"▶",Vector2(-35,-75),"move_right")

func _make_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(88,88)
    button.position = offset
    button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    button.add_theme_font_size_override("font_size",26)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    layer.add_child(button)

func _update_stage() -> void:
    var item: Dictionary = stages[stage_index]
    progress_label.text = "ABSCHNITT %d VON %d" % [stage_index+1,stages.size()]
    stage_title.text = item["title"]
    place_label.text = "Ort: " + item["place"]
    stage_body.text = item["body"]

func _next_stage() -> void:
    stage_index = mini(stage_index+1,stages.size()-1)
    _update_stage()

func _previous_stage() -> void:
    stage_index = maxi(stage_index-1,0)
    _update_stage()
