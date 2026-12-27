extends CanvasLayer

# Stage, title, action, learning card, position. The itinerary models one Tamattu example.
const ROUTE := [
    [0,"Ghusl","Waschung bestätigen","Die Ganzkörperwaschung vor dem Ihram ist empfohlen. Du bestätigst hier nur den Lernschritt.",Vector2(-141,10)],
    [0,"Ihram-Kleidung","Kleidung anlegen","Im Beispiel trägt der Pilger zwei Tücher. Das Anlegen der Kleidung allein ist noch kein Eintritt in den Ihram.",Vector2(-137,5)],
    [0,"Zwei Rakʿat","Gebet besprechen","Dieses Beispiel zeigt ein Gebet vor der Absicht. Es ist keine Voraussetzung für den Ihram.",Vector2(-142,0)],
    [0,"Niyya","Absicht bestätigen","In dieser Tamattu-Lernreise beginnst du mit der Umra. Die Absicht fasst du im Herzen.",Vector2(-140,-5)],
    [0,"Talbiya","Talbiya üben","Labbayka Allahumma labbayk. Labbayka la sharika laka labbayk. Inna l-hamda wa n-niʿmata laka wa l-mulk. La sharika lak.",Vector2(-140,-10)],
    [1,"Ankunft in Mekka","Moschee betreten","Betritt die Moschee respektvoll. In dieser verkürzten Darstellung beginnt die Übung direkt im Innenhof.",Vector2(-9.2,9.2)],
    [1,"Tawaf der Umra","Runden bestätigen","Du hast sieben Runden geschafft. Als Nächstes folgt das Gebet nach dem Tawaf.",Vector2.ZERO],
    [1,"Gebet nach dem Tawaf","Gebet bestätigen","Zwei Rakʿat nach dem Tawaf. Der markierte Punkt ist ein Lernort. Halte die Laufwege frei.",Vector2(7,16)],
    [1,"Zamzam","Zamzam trinken","Trinke Zamzam und nimm dir Zeit für ein persönliches Bittgebet.",Vector2(12,21)],
    [1,"Sa’i der Umra","Umra abschließen","Sieben Strecken bis Al-Marwa. In diesem Beispiel folgt das Kürzen der Haare zum Abschluss der Umra.",Vector2.ZERO],
    [2,"Mina · 8. Tag","Aufenthalt bestätigen","Für den Hadsch beginnt der Ihram erneut. In Mina verbringst du den Tag mit Gebeten und übernachtest dort.",Vector2(139,20)],
    [3,"Arafat · 9. Tag","Aufenthalt bestätigen","Nimm dir Zeit für Dua und Dhikr. Für den Aufenthalt in Arafat musst du den Berg nicht besteigen.",Vector2(280,9)],
    [4,"Muzdalifa","Nachtruhe bestätigen","Nach der Ankunft folgen in diesem Beispiel Maghrib, Ischa und die Nachtruhe. Die sieben gesammelten Steine sind für die nächste Übung.",Vector2(420,4)],
    [5,"Al-Aqaba · 10. Tag","Würfe bestätigen","Sieben einzelne Würfe an Jamrat al-Aqaba sind geschafft.",Vector2.ZERO],
    [5,"Hady und Haare","Lernschritt bestätigen","Bei Tamattu lernst du hier das Opfer und das Rasieren oder Kürzen der Haare kennen. Das Spiel führt kein echtes Opfer durch.",Vector2(582,6)],
    [1,"Tawaf al-Ifada","Runden bestätigen","Sieben Runden des Tawaf al-Ifada sind geschafft. Jetzt folgt in diesem Beispiel der Sa’i des Hadsch.",Vector2.ZERO],
    [1,"Sa’i des Hadsch","Strecken bestätigen","Du hast sieben Strecken zurückgelegt. Der nächste Abschnitt führt zurück nach Mina.",Vector2.ZERO],
    [6,"Jamarat · 11. Tag","Tag abschließen","Du hast an jeder der drei Stationen sieben einzelne Würfe geübt.",Vector2.ZERO],
    [6,"Jamarat · 12. Tag","Tag abschließen","Dieses Beispiel zeigt die Abreise nach dem 12. Tag. Ein weiterer Tag ist hier nicht simuliert.",Vector2.ZERO],
    [7,"Abschieds-Tawaf","Reise abschließen","Deine Lernreise endet mit dem Abschieds-Tawaf. Einzelne Regeln und Ausnahmen besprichst du am besten mit einer qualifizierten Begleitung.",Vector2.ZERO]
]
const FIRST := [0,5,10,11,12,13,17,19]
const PEBBLES := [Vector2(420,10),Vector2(418,9),Vector2(416,8),Vector2(417,6),Vector2(419,5),Vector2(421,5),Vector2(423,4)]
var game
var demo := Button.new()
var step := 0
var collected := 0
var changing := false
var finished := false
var action := Button.new()
var caption := Label.new()
var arrow := Polygon2D.new()
var sheet := ColorRect.new()
var title := Label.new()
var body := Label.new()
var accept := Button.new()
var cancel := Button.new()
var stones: Array[MeshInstance3D] = []
var ready_here := false
var facing := 0.0
var visited := {}

func setup(world) -> void:
    game = world
    layer = 3
    for pos in PEBBLES:
        var rock := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radial_segments = 10
        mesh.rings = 4
        rock.mesh = mesh
        rock.scale = Vector3(0.22,0.09,0.17)
        rock.position = Vector3(pos.x,0.08,pos.y)
        var stone := StandardMaterial3D.new()
        stone.albedo_color = Color("695649")
        rock.material_override = stone
        game.add_child(rock)
        rock.visible = false
        stones.append(rock)
    var hud := Control.new()
    add_child(hud)
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(caption)
    caption.set_anchors_preset(Control.PRESET_CENTER_TOP)
    caption.position = Vector2(456,18)
    caption.size = Vector2(650,62)
    caption.add_theme_stylebox_override("normal", style(Color("072e29ee")))
    caption.add_theme_font_size_override("font_size",21)
    caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(action)
    button(action, true)
    action.position = Vector2(932,590)
    action.size = Vector2(312,84)
    arrow.polygon = PackedVector2Array([Vector2(0,-17),Vector2(13,13),Vector2(0,7),Vector2(-13,13)])
    arrow.color = Color("ffdf91")
    arrow.position = Vector2(964,632)
    hud.add_child(arrow)
    action.pressed.connect(interact)
    hud.add_child(sheet)
    sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    sheet.color = Color("0313119e")
    var panel := Panel.new()
    sheet.add_child(panel)
    panel.position = Vector2(308,172)
    panel.size = Vector2(664,376)
    panel.add_theme_stylebox_override("panel",style(Color("0b332f")))
    for item in [title, body, cancel, accept]:
        panel.add_child(item)
    title.position = Vector2(32,32)
    title.add_theme_font_size_override("font_size",30)
    title.add_theme_color_override("font_color",Color("ffdfa0"))
    body.position = Vector2(32,96)
    body.size = Vector2(596,160)
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_theme_font_size_override("font_size",22)
    cancel.text = "Zurück"
    cancel.position = Vector2(32,276)
    cancel.size = Vector2(156,68)
    accept.position = Vector2(206,276)
    accept.size = Vector2(426,68)
    button(cancel,false)
    button(accept,true)
    cancel.pressed.connect(close)
    accept.pressed.connect(confirm)
    panel.add_child(demo)
    button(demo,false)
    demo.position = Vector2(32,196)
    demo.size = Vector2(600,64)
    demo.pressed.connect(show_lesson)
    sheet.hide()
    if game.mobile_mode:
        game.status.hide()

func style(color: Color) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = color
    box.set_corner_radius_all(18)
    box.set_border_width_all(2)
    box.border_color = Color("bc9959")
    return box

func button(node: Button, primary: bool) -> void:
    node.focus_mode = Control.FOCUS_NONE
    node.add_theme_font_size_override("font_size",21)
    for state in ["normal","hover","pressed"]:
        var bg := Color("f5cd80") if primary else Color("123e36")
        node.add_theme_stylebox_override(state,style(bg.darkened(0.1) if state=="pressed" else bg))
        node.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("102c26") if primary else Color.WHITE)

func select(index: int) -> void:
    game.player.follow_ring = false
    step = index
    game.player.avatar.set_travel_outfit(index < 2)
    collected = 0
    finished = false
    for rock in stones:
        rock.visible = step == 12
    update()

func update() -> void:
    var entry: Array = ROUTE[step]
    var pos := Vector2(game.player.position.x,game.player.position.z)
    var target: Vector2 = entry[4]
    var detail: String = entry[1]
    var walking := true
    var throwing := false
    ready_here = false
    var total := 10 if game.academy.short_trip else 20
    if finished:
        detail = "Lernreise beendet  ·  %d/%d bestätigt" % [visited.size(),total]
        walking = false
        ready_here = true
    elif step in [6,15,19]:
        walking = false
        ready_here = game.tawaf_laps >= 7
        if ready_here:
            game.player.follow_ring = false
            detail += "  ·  7/7 geschafft"
        else:
            detail += "  ·  %d/7  ·  Runde %d %%" % [game.tawaf_laps,int(game.tawaf_angle_progress*100.0/TAU)]
        if not ready_here and not game.tawaf_tracking_ready:
            detail += "  ·  Zur Startecke"
            target = Vector2(-1,1).normalized()*14
            walking = true
    elif step in [9,16]:
        target = Vector2(game.sai_target_x,34)
        ready_here = game.sai_legs >= 7
        walking = not ready_here
        detail += "  ·  %d/7" % game.sai_legs
    elif step in [13,17,18]:
        ready_here = game.jamarat_target_index >= (1 if step == 13 else 3)
        walking = not ready_here
        throwing = walking and game.jamarat_near_target
        target = Vector2(game.JAMARAT_X + (12 if step == 13 else game.jamarat_target_index*12-12),3.5)
        if walking:
            detail += "  ·  %d/7 Würfe" % game.jamarat_throws
    else:
        if step == 12 and collected < 7:
            target = PEBBLES[collected]
            detail += "  ·  Steine %d/7" % collected
        ready_here = pos.distance_to(target) <= (1.25 if step == 12 else 3.2)
    game.waypoint_node.visible = walking
    if walking:
        game.waypoint_node.position.x = target.x
        game.waypoint_node.position.z = target.y
        game.waypoint_label.text = entry[1]
        if step in [9,16]:
            game.waypoint_label.text = "As-Safa" if target.x < 0 else "Al-Marwa"
        elif step == 12 and collected < 7:
            game.waypoint_label.text = "Stein %d" % (collected+1)
    if game.mobile_mode:
        game.quick_throw.disabled = game.player.busy()
        game.quick_throw.visible = throwing and not game.interface_panel.visible
    var menu_open: bool = game.mobile_mode and game.interface_panel.visible
    action.disabled = game.player.busy()
    action.visible = not menu_open and not (throwing and game.mobile_mode)
    caption.visible = not menu_open
    arrow.visible = action.visible and walking and not ready_here and not throwing
    if arrow.visible:
        facing = atan2(pos.x-target.x,pos.y-target.y)
        arrow.rotation = game.player.camera_yaw - facing
        detail += "  ·  %d m" % ceili(pos.distance_to(target))
    caption.text = "%02d / %02d     %s" % [step+1,total,detail] if not finished else detail
    action.text = "Jetzt handeln" if ready_here else "Zum Ziel drehen"
    if not walking and not ready_here:
        action.text = "Laufhilfe stoppen" if game.player.follow_ring else "Laufhilfe anzeigen"
    if throwing:
        action.text = "Stein werfen"
    elif finished:
        action.text = "Neu beginnen"
    elif step == 12 and collected < 7 and ready_here:
        action.text = "Stein aufnehmen"

func interact() -> void:
    update()
    if game.visit!=0 or game.academy.panel.visible or sheet.visible or game.player.busy():
        return
    if game.player.follow_ring:
        game.player.follow_ring = false
        return
    if arrow.visible:
        game.player.camera_tilt = 0
        game.player.camera_yaw = facing
        return
    if not ready_here and step in [13,17,18]:
        game._perform_jamarat_throw()
        return
    if step == 12 and collected < 7:
        game.player.collect(stones[collected])
        collected += 1
        update()
        return
    game._release_controls()
    game.player.velocity = Vector3.ZERO
    game.player.process_mode = Node.PROCESS_MODE_DISABLED
    title.text = ROUTE[step][1]
    body.text = ROUTE[step][3]
    accept.text = ROUTE[step][2]
    if finished:
        title.text = "Neue Lernreise?"
        body.text = "Deine Bestätigungen werden zurückgesetzt."
        accept.text = "Neu beginnen"
    elif not ready_here:
        body.text = "Starte auf Höhe des Schwarzen Steins und halte die Kaaba links. Gehe selbst oder nutze die Laufhilfe. Mit dem Joystick übernimmst du wieder."
        accept.text = "Dem Rundweg folgen"
    if game.academy.short_trip and step==3:
        body.text = "Fasse im Herzen die Absicht für die Umra."
    demo.visible = ready_here and not finished and step in [0,2,7]
    demo.text = "Ghusl mit Wudu in 3D ansehen" if step==0 else "Zwei Rakʿat in 3D ansehen"
    sheet.show()
    if demo.visible:
        show_lesson()

func show_lesson() -> void:
    sheet.hide()
    game.academy.lesson(1 if step==0 else 2,true)

func close() -> void:
    sheet.hide()
    game.player.process_mode = Node.PROCESS_MODE_INHERIT

func confirm() -> void:
    if not sheet.visible:
        return
    close()
    if not ready_here:
        game.player.follow_ring = step in [6,15,19]
        return
    if finished:
        visited.clear()
        goto_step(0)
        return
    visited[step] = true
    if step == 19 or (game.academy.short_trip and step==9):
        finished = true
        update()
    else:
        goto_step(step+1)

func goto_step(index: int) -> void:
    changing = true
    var stage: int = ROUTE[index][0]
    if game.stage_index != stage or index in [0,6,18]:
        game.stage_index = stage
        game._update_stage()
    if index in [9,16]:
        game._set_practice_mode("sai")
    select(index)
    changing = false

func _unhandled_key_input(event: InputEvent) -> void:
    if game.visit!=0 or game.academy.panel.visible:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_F:
            if sheet.visible:
                confirm()
            else:
                interact()
        elif event.keycode == KEY_ESCAPE and sheet.visible:
            close()
