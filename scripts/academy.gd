extends CanvasLayer

const Lessons = preload("res://scripts/lessons.gd")
const COURSES := ["Wudu  ·  Gebetswaschung","Ghusl  ·  Ganzkörperwaschung","Gebet  ·  Zwei Rakʿat","Reise  ·  Regeln und Quellen"]
var game
var panel := ColorRect.new()
var home := Control.new()
var book := Control.new()
var stage := SubViewport.new()
var model = preload("res://scripts/ritual_pose.gd").new()
var quiz := Control.new()
var question: Label
var feedback: Label
var choices := []
var holder := SubViewportContainer.new()
var replay: Button
var city_buttons := []
var menu: Button
var resume: Button
var back: Button
var forward: Button
var pause: Button
var spin: Button
var course_buttons := []
var profiles := []
var routes := []
var school := 0
var short_trip := false
var pending := false
var course := 0
var page := 0
var pages := []
var nav: Label
var heading: Label
var copy: Label
var note: Label
var hint: Label
var bar: ColorRect
var stopped := false
var from_trip := false
var started := false
var save_profile := true

func label(parent: Node, rect: Rect2, value: String, size: int, tint := "f3f6eb") -> Label:
    var node := Label.new()
    parent.add_child(node)
    node.position = rect.position
    node.size = rect.size
    node.text = value
    node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    node.add_theme_font_size_override("font_size",size)
    node.add_theme_color_override("font_color",Color(tint))
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return node

func button(parent: Node, rect: Rect2, value: String, callback: Callable, primary := false) -> Button:
    var node := Button.new()
    parent.add_child(node)
    node.position = rect.position
    node.size = rect.size
    node.text = value
    game.journey.button(node,primary)
    node.pressed.connect(callback)
    return node

func card(parent: Node, rect: Rect2, tint := "113e39") -> void:
    var node := Panel.new()
    parent.add_child(node)
    node.position = rect.position
    node.size = rect.size
    var style = game.journey.style(Color(tint))
    style.set_border_width_all(0)
    node.add_theme_stylebox_override("panel",style)

func setup(world) -> void:
    game = world
    layer = 6
    save_profile = DisplayServer.get_name()!="headless"
    var config := ConfigFile.new()
    if save_profile and config.load("user://lernen.cfg")==OK:
        school = clampi(int(config.get_value("profil","schule",0)),0,4)
        short_trip = bool(config.get_value("profil","umra",false))
    menu = button(self,Rect2(1120,18,134,62),"Lernen",open)
    add_child(panel)
    panel.color = Color("062925")
    panel.size = Vector2(1280,720)
    panel.add_child(home)
    panel.add_child(book)
    label(home,Rect2(52,30,800,65),"Hadsch & Umra",44)
    label(home,Rect2(54,99,1080,44),"Lerne die Bewegungen einzeln oder begleite einen Pilger auf seiner Reise.",23,"b3d5c9")
    city_buttons.append(button(home,Rect2(688,28,257,62),"Mekka erkunden",world.enter_city.bind(1)))
    city_buttons.append(button(home,Rect2(960,28,271,62),"Medina erkunden",world.enter_city.bind(2)))
    card(home,Rect2(48,158,650,489))
    card(home,Rect2(724,158,508,489))
    label(home,Rect2(78,182,460,42),"01    Deine Lernreise",27,"ffda91")
    routes.append(button(home,Rect2(78,238,308,66),"Hadsch · Tamattu",route.bind(false)))
    routes.append(button(home,Rect2(402,238,266,66),"Nur Umra",route.bind(true)))
    label(home,Rect2(78,329,550,48),"02    Rechtsschule",27,"ffda91")
    for i in range(5):
        profiles.append(button(home,Rect2(78+201*(i%3),385+76*int(i/3),188,63),Lessons.PROFILES[i],profile.bind(i)))
    hint = label(home,Rect2(78,552,587,90),"",19,"bee0d4")
    label(home,Rect2(754,182,440,48),"Direkt üben",27,"ffda91")
    for i in range(4):
        course_buttons.append(button(home,Rect2(754,238+81*i,448,65),COURSES[i],lesson.bind(i)))
    resume = button(home,Rect2(754,568,448,63),"Reise starten",start,true)
    label(home,Rect2(52,666,1175,48),"Lernbeispiel mit ausgewählten Schulunterschieden. Persönliche Fragen bitte mit einer Lehrperson klären.",19,"b3d5c9")
    nav = label(book,Rect2(46,38,1000,60),"",24,"ffda91")
    button(book,Rect2(1020,22,214,65),"Schließen",leave)
    var track := ColorRect.new()
    book.add_child(track)
    track.position = Vector2(46,104)
    track.size = Vector2(1188,6)
    track.color = Color("28635a")
    bar = ColorRect.new()
    track.add_child(bar)
    bar.color = Color("f5cd80")
    book.add_child(quiz)
    card(quiz,Rect2(46,137,516,527))
    label(quiz,Rect2(70,163,440,40),"WISSENSCHECK",19,"ffda91")
    question = label(quiz,Rect2(70,216,462,147),"",24)
    for i in range(2):
        choices.append(button(quiz,Rect2(70,371+85*i,466,70),"",answer.bind(i)))
    feedback = label(quiz,Rect2(70,548,464,111),"",20,"ffda91")
    book.add_child(holder)
    holder.position = Vector2(46,137)
    holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
    holder.add_child(stage)
    stage.size = Vector2i(516,420)
    stage.own_world_3d = true
    stage.add_child(model)
    heading = label(book,Rect2(601,142,642,62),"",33)
    copy = label(book,Rect2(601,214,621,182),"",23)
    card(book,Rect2(593,409,641,155))
    note = label(book,Rect2(615,427,600,131),"",21,"ffdfa0")
    spin = button(book,Rect2(46,586,165,76),"Drehen",rotate_view)
    pause = button(book,Rect2(221,586,140,76),"Pause",toggle_pause)
    replay = button(book,Rect2(371,586,191,76),"Wiederholen",repeat)
    back = button(book,Rect2(595,586,220,76),"Zurück",previous)
    forward = button(book,Rect2(830,586,404,76),"Weiter",next,true)
    open()

func freeze() -> void:
    game._release_controls()
    game.player.process_mode = Node.PROCESS_MODE_DISABLED
    game.player.velocity = Vector3.ZERO
    panel.show()
    menu.hide()

func open() -> void:
    if game.journey.sheet.visible or game.player.busy():
        return
    freeze()
    if game.visit!=0:
        game.exit_city()
    book.hide()
    stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
    home.show()
    route(short_trip)
    profile(school)

func route(value: bool) -> void:
    pending = value
    for i in range(2):
        game.journey.button(routes[i],pending==(i==1))
    resume.text = "Route wechseln und neu starten" if started and pending!=short_trip else ("Reise fortsetzen" if started else "Reise starten")

func profile(value: int) -> void:
    school = value
    for i in profiles.size():
        game.journey.button(profiles[i],school==i)
    hint.text = Lessons.HEAD[school]
    save()

func save() -> void:
    if save_profile:
        var config := ConfigFile.new()
        config.set_value("profil","schule",school)
        config.set_value("profil","umra",short_trip)
        config.save("user://lernen.cfg")

func start() -> void:
    var reset := short_trip!=pending
    short_trip = pending
    started = true
    save()
    if reset:
        game.journey.visited.clear()
        game.journey.goto_step(0)
    panel.hide()
    menu.show()
    game.player.process_mode = Node.PROCESS_MODE_INHERIT
    game.journey.update()

func lesson(index: int, trip := false) -> void:
    from_trip = trip
    freeze()
    home.hide()
    book.show()
    quiz.visible = index==3
    for node in [holder,spin,pause,replay]:
        node.visible = index!=3
    stage.render_target_update_mode = SubViewport.UPDATE_DISABLED if index==3 else SubViewport.UPDATE_ALWAYS
    course = index
    pages = Lessons.pages(index,school)
    model.last.clear()
    show_page(0)

func show_page(index: int) -> void:
    page = index
    var entry: Array = pages[page]
    nav.text = "%s     /     %02d von %02d     /     %s" % [COURSES[course],page+1,pages.size(),Lessons.PROFILES[school]]
    bar.size = Vector2(1188.0*(page+1)/pages.size(),6)
    heading.text = entry[1]
    copy.text = entry[2]
    note.text = entry[3]
    back.text = "Schließen" if page==0 else "Zurück"
    forward.text = "Weiter" if page+1<pages.size() else ("Zur Bestätigung" if from_trip else "Zum Menü")
    model.angle = 0
    stopped = false
    pause.text = "Pause"
    if course==3:
        var check: Array = Lessons.CHECKS[page]
        question.text = check[0]
        feedback.text = "Wähle eine Antwort."
        for i in range(2):
            choices[i].text = check[i+1]
            game.journey.button(choices[i],false)
        return
    model.pose(entry[0],school)
    model.draw_pose(0)

func answer(index: int) -> void:
    var check: Array = Lessons.CHECKS[page]
    for i in range(2):
        game.journey.button(choices[i],i==index)
    feedback.text = ("Richtig. " if check[3]==index else "Versuche es noch einmal. ")+check[4]

func rotate_view() -> void:
    model.angle = (model.angle+1)%4
    model.draw_pose(0)

func toggle_pause() -> void:
    stopped = not stopped
    pause.text = "Abspielen" if stopped else "Pause"

func repeat() -> void:
    model.last = model.points(pages[maxi(0,page-1)][0],0.0)
    show_page(page)

func previous() -> void:
    if page==0:
        leave()
    else:
        show_page(page-1)

func next() -> void:
    if page+1<pages.size():
        show_page(page+1)
    else:
        leave()

func leave() -> void:
    book.hide()
    stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
    if from_trip:
        panel.hide()
        menu.show()
        game.journey.sheet.show()
    else:
        home.show()

func _process(delta: float) -> void:
    if book.visible and course!=3 and not stopped:
        model.draw_pose(delta)

func _unhandled_key_input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    if game.guide.overlay.visible:
        if event.keycode==KEY_ESCAPE:
            game.guide.finish()
        elif event.keycode==KEY_RIGHT:
            game.guide.move(1)
        elif event.keycode==KEY_LEFT:
            game.guide.move(-1)
        get_viewport().set_input_as_handled()
        return
    if panel.visible:
        if book.visible:
            if event.keycode in [KEY_F,KEY_RIGHT,KEY_ENTER]:
                next()
            elif event.keycode==KEY_LEFT:
                previous()
            elif event.keycode==KEY_ESCAPE:
                leave()
        elif event.keycode in [KEY_ENTER,KEY_F]:
            start()
        elif event.keycode==KEY_ESCAPE and started:
            route(short_trip)
            start()
        get_viewport().set_input_as_handled()
    elif event.keycode==KEY_L or (event.keycode==KEY_ESCAPE and game.visit!=0):
        open()
