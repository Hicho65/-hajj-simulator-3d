extends CanvasLayer

const STOPS := [
    ["Beginn des Tawaf","Beginne auf Höhe des Schwarzen Steins. Gehe mit der Kaaba zu deiner Linken. Du musst dich nicht durch die Menge drängen.",Vector3(-13,10,13),Vector3(-3.75,1,3.75)],
    ["Hajar al-Aswad","Der Schwarze Stein sitzt in der silbernen Einfassung. Auf Höhe dieser Ecke endet jede Runde und die nächste beginnt.",Vector3(-5.4,1.53,5.4),Vector3(-3.75,.97,3.75)],
    ["Multazam","Das ist der schmale Wandabschnitt zwischen der Ecke mit dem Schwarzen Stein und der Tür.",Vector3(-4.3,2.1,7.8),Vector3(-3.17,1.68,3.75)],
    ["Tür und Sitara","Die goldene Tür liegt über dem Boden. Der bestickte Vorhang vor ihr heißt Sitara. Im Modell ist er teilweise geöffnet.",Vector3(-2.87,3.4,9.3),Vector3(-1.74,2.88,3.8)],
    ["Maqam Ibrahim","Das goldene Gehäuse steht vor der Türseite. Halte den Laufweg frei, wenn du nach dem Tawaf einen Platz für das Gebet suchst.",Vector3(.68,2.3,9.42),Vector3(-1.3,1.15,7.37)],
    ["Rukn al-Iraqi","Die irakische Ecke folgt auf die Türseite. Von hier siehst du die Rundung des Hijr.",Vector3(9,5.1,9),Vector3(3.75,3.6,3.75)],
    ["Hijr Ismail","Folge beim Tawaf der Außenseite der niedrigen, halbrunden Mauer. Gehe nicht durch den Bereich zwischen Mauer und Kaaba.",Vector3(13,9,3),Vector3(6,1,0)],
    ["Mizab · Regenrinne","Die goldene Rinne ragt über die Dachkante hinaus. Von hier fließt Regenwasser in Richtung des Hijr.",Vector3(7.5,9.1,2.3),Vector3(4.44,7.55,0)],
    ["Rukn al-Shami","An der anderen Seite des Hijr liegt die schamische Ecke. Von hier führt der Weg an der Rückseite der Kaaba entlang.",Vector3(9,5,-9),Vector3(3.75,3,-3.75)],
    ["Rukn al-Yamani","Die jemenitische Ecke ist die letzte vor dem Schwarzen Stein. Die Runde endet erst an der Startecke.",Vector3(-9,5,-9),Vector3(-3.75,3,-3.75)],
    ["Kiswa · Das Tuch","Deine Vorlage nennt für diese Seite Sure 22, Vers 32. Darin geht es um die Ehrung der Zeichen Allahs. Das Modell zeigt geometrische Ornamente anstelle von Korantext.",Vector3(-8.8,5.7,.1),Vector3(-3.75,5.24,.1)]
]
var game
var launch: Button
var light: Button
var overlay := Control.new()
var lens := Camera3D.new()
var heading: Label
var copy: Label
var forward: Button
var previous: Button
var page := 0
var evening := false

func setup(world) -> void:
    game = world
    layer = 7
    var a = game.academy
    launch = a.button(self,Rect2(24,18,265,62),"Kaaba kennenlernen",begin,true)
    light = a.button(self,Rect2(304,18,204,62),"Abendlicht",toggle_light)
    game.add_child(lens)
    add_child(overlay)
    overlay.size = Vector2(1280,720)
    a.card(overlay,Rect2(28,538,1224,157))
    heading = a.label(overlay,Rect2(54,550,830,44),"",26,"ffda91")
    copy = a.label(overlay,Rect2(54,596,792,97),"",20)
    previous = a.button(overlay,Rect2(880,585,150,76),"Zurück",move.bind(-1))
    forward = a.button(overlay,Rect2(1045,585,182,76),"Weiter",move.bind(1),true)
    a.button(overlay,Rect2(1014,18,236,62),"Führung beenden",finish)
    overlay.hide()
    hide()

func begin() -> void:
    game._release_controls()
    game.player.process_mode = Node.PROCESS_MODE_DISABLED
    game.player.hide()
    game.academy.menu.hide()
    game.get_node("CanvasLayer").hide()
    launch.hide()
    overlay.show()
    page = 0
    lens.make_current()
    move(0)

func move(amount: int) -> void:
    page = maxi(page+amount,0)
    if page>=STOPS.size():
        finish()
        return
    var item: Array = STOPS[page]
    lens.position = item[2]
    lens.look_at(item[3])
    lens.fov = 62
    heading.text = "%02d / %02d    %s" % [page+1,STOPS.size(),item[0]]
    copy.text = item[1]
    previous.disabled = page==0
    forward.text = "Zum Hof" if page==STOPS.size()-1 else "Weiter"

func finish() -> void:
    overlay.hide()
    game.player.camera.make_current()
    game.player.show()
    game.player.process_mode = Node.PROCESS_MODE_INHERIT
    game.get_node("CanvasLayer").show()
    game.academy.menu.show()
    launch.show()

func toggle_light() -> void:
    evening = not evening
    light.text = "Tageslicht" if evening else "Abendlicht"
    if not evening:
        game._prepare_location()
        return
    var env: Environment = game.get_node("Atmosphere").environment
    var sky := env.sky.sky_material as ProceduralSkyMaterial
    sky.sky_top_color = Color("214683")
    sky.sky_horizon_color = Color("ff9960")
    env.fog_light_color = Color("ffb379")
    env.ambient_light_color = Color("dddcff")
    env.ambient_light_energy = .56
    var sun: DirectionalLight3D = game.get_node("Sun")
    sun.rotation_degrees = Vector3(-12,39,0)
    sun.light_color = Color("ffb071")
    sun.light_energy = 1.08
