extends Node3D
# Teaching model. +Z is the prayer direction, -X is the figure's right.
const SKIN := "c58258"
const CLOTH := "f3eee1"
const PANTS := "98b7b2"
var parts := []
var palette := {}
var cursor := 0
var sphere := SphereMesh.new()
var tube := CylinderMesh.new()
var block := BoxMesh.new()
var camera := Camera3D.new()
var angle := 0
var last := []
var origin := []
var elapsed := 0.0
var kind := "stand"
var school := 0

func _ready() -> void:
    sphere.radial_segments = 20
    sphere.rings = 12
    tube.radial_segments = 20
    tube.rings = 1
    tube.height = 1
    tube.top_radius = .44
    var sun := DirectionalLight3D.new()
    add_child(sun)
    sun.rotation_degrees = Vector3(-42,-32,0)
    sun.light_energy = 1.15
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("143f40")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("e0f0ff")
    env.ambient_light_energy = .66
    add_child(camera)
    camera.environment = env
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.current = true
    pose("stand",0)
    draw_pose(1)

func part(mesh: Mesh, p: Vector3, size: Vector3, color: String, rot := Basis.IDENTITY) -> void:
    if cursor == parts.size():
        var item := MeshInstance3D.new()
        add_child(item)
        parts.append(item)
    var node: MeshInstance3D = parts[cursor]
    cursor += 1
    if not palette.has(color):
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(color)
        mat.roughness = .86
        palette[color] = mat
    node.visible = true
    node.mesh = mesh
    node.material_override = palette[color]
    node.transform = Transform3D(rot*Basis.from_scale(size),p)

func link(a: Vector3, b: Vector3, width: float, color: String, depth := 1.0) -> void:
    var axis := b-a
    var up := axis.normalized()
    var front := Vector3.RIGHT.cross(up).normalized()
    if front.length_squared()<.01:
        front = Vector3.BACK
    var basis := Basis(up.cross(front),up,front)
    part(tube,(a+b)*.5,Vector3(width,axis.length()+.018,width*depth),color,basis)

func pose(id: String, profile: int) -> void:
    origin = last.duplicate()
    kind = id
    school = profile
    elapsed = 0

func points(id: String, f: float) -> Array:
    var hip := Vector3(0,.91,0)
    var neck := Vector3(0,1.455,0)
    var pitch := 0.0
    var yaw := 0.0
    var knee := Vector3(.105,.49,0)
    var ankle := Vector3(.105,.075,0)
    var toe := Vector3(.105,.034,.165)
    var elbow := Vector3(.25,1.11,0)
    var hand := Vector3(.245,.79,.06)
    var water := Vector3.ZERO
    if id in ["sit","right","left","down"]:
        hip = Vector3(0,.237,.01)
        knee = Vector3(.11,.082,.39)
        ankle = Vector3(.10,.146,-.015)
        toe = Vector3(.10,.031,.034)
        neck = Vector3(0,.795,.035)
        elbow = Vector3(.23,.486,.02)
        hand = Vector3(.12,.193,.33)
        yaw = -1.25 if id=="right" else (1.25 if id=="left" else 0.0)
    match id:
        "raise":
            elbow = Vector3(.35,1.155,.145)
            hand = Vector3(.256,1.502,.158)
        "fold":
            if school != 2:
                elbow = Vector3(.254,1.107,.045)
                hand = Vector3(-.052,0.98 if school==1 else 1.23,.178)
        "bow":
            neck = Vector3(0,.915,.532)
            pitch = PI/2
            elbow = Vector3(.23,.74,.255)
            hand = Vector3(.115,.51,.069)
        "down":
            hip = Vector3(0,.482,.233)
            neck = Vector3(0,.214,.71)
            pitch = 2.06
            elbow = Vector3(.344,.302,.543)
            hand = Vector3(.204,.027,.843)
        "hands":
            elbow = Vector3(.219,1.145,.112)
            hand = Vector3(.026,1.115,.416)
        "mouth","nose","face","ears","head","roots":
            elbow = Vector3(.23,1.235,.246)
            hand = Vector3(.049,1.535,.15)
            if id=="nose":
                hand.y += .042
            if id=="face":
                hand.y += f*.157
            if id=="ears":
                hand = Vector3(.112,1.58+.056*f,0)
            if id in ["head","roots"]:
                var a := lerpf(-1.04,1.22,f)
                hand = Vector3(.06,1.615+.147*cos(a),.018-.146*sin(a))
                elbow = Vector3(.257,1.43,.234-.21*f)
        "armR","armL":
            elbow = Vector3(.144,1.121,.105)
            hand = Vector3(.097,1.24,.43)
        "footR","footL":
            hip = Vector3(0,.537,-.19)
            neck = Vector3(0,.626,.35)
            pitch = 1.405
            knee = Vector3(.116,.477,.22)
            ankle = Vector3(.11,.088,.334)
            toe = Vector3(.11,.04,.5)
            elbow = Vector3(.29,.343,.383)
            hand = Vector3(.141,.137-.072*f,.334+.166*f)
        "pour","bodyR","bodyL":
            var side := -1 if id=="bodyR" else 1
            water = Vector3(0,1.82,0) if id=="pour" else Vector3(.171*side,1.46-f*1.35,.105)
    var p := [hip,neck,Vector3(pitch,yaw,0)]
    for s in [-1,1]:
        var e := elbow * Vector3(s,1,1)
        var h := hand * Vector3(s,1,1)
        if id=="fold" and school!=2 and s==-1:
            h.z += .06
        if id=="hands":
            h.y += .027*s
            h.z += .08*(f-.5)*s
        if id in ["mouth","nose"]:
            if s==1:
                h = Vector3(.135,1.14,.358)
            else:
                h = Vector3(-.08,1.16,.388).lerp(h,f)
        if id in ["armR","armL"] and (s==1)==(id=="armR"):
            h = Vector3(-s*.097,1.24,.43).lerp(Vector3(-s*.144,1.121,.105),f)+Vector3.UP*.062
            e = Vector3(s*.183,1.147,.19)
        if id in ["footR","footL"]:
            h.x = (-.11 if id=="footR" else .11)+s*.058
        p.append_array([knee*Vector3(s,1,1),ankle*Vector3(s,1,1),toe*Vector3(s,1,1),e,h])
        if (s==-1 and id in ["hands","nose","mouth","face","head","roots","ears","footR","footL","armL"]) or (s==1 and id=="armR"):
            water = h
    p.append(water)
    return p

func draw_pose(delta: float) -> void:
    elapsed += delta
    cursor = 0
    var f := .5-.5*cos(maxf(0,elapsed-.85)*TAU/2.6)
    var p := points(kind,f)
    var t := smoothstep(0,.85,elapsed)
    if not origin.is_empty() and t<1:
        for i in range(13):
            p[i] = origin[i].lerp(p[i],t)
    last = p
    var hip: Vector3 = p[0]
    var neck: Vector3 = p[1]
    var head_rot := Basis(Vector3.RIGHT,p[2].x)*Basis(Vector3.UP,p[2].y)
    var head := neck+head_rot*Vector3(0,.155,.018)
    var mat := kind in ["raise","fold","bow","sit","down","right","left","stand"]
    part(block,Vector3(0,-.025,.38),Vector3(.99,.05,1.57),"207569" if mat else "75999a")
    for s in [-1,1]:
        part(block,Vector3(.448*s,.002,.38),Vector3(.014,.005,1.49),"f3c779")
        part(block,Vector3(0,.002,.38+.74*s),Vector3(.90,.005,.014),"f3c779")
    part(sphere,hip,Vector3(.395,.246,.284),CLOTH)
    link(neck,hip,.433,CLOTH,.67)
    part(sphere,neck-Vector3.UP*.033,Vector3(.42,.159,.265),CLOTH,head_rot)
    link(neck,head,.131,SKIN)
    part(sphere,head,Vector3(.211,.262,.227),SKIN,head_rot)
    part(sphere,head+head_rot*Vector3(0,.059,-.023),Vector3(.218,.16,.209),"362c28",head_rot)
    part(sphere,head+head_rot*Vector3(0,-.016,.103),Vector3(.041,.059,.044),SKIN,head_rot)
    for s in [-1,1]:
        part(sphere,head+head_rot*Vector3(.103*s,-.013,0),Vector3(.035,.065,.044),SKIN,head_rot)
        part(sphere,head+head_rot*Vector3(.043*s,.008,.103),Vector3(.033,.006,.007),"422d25",head_rot)
        var j := 3 if s==-1 else 8
        var k: Vector3 = p[j]
        var a: Vector3 = p[j+1]
        var toe: Vector3 = p[j+2]
        var e: Vector3 = p[j+3]
        var h: Vector3 = p[j+4]
        var shoulder := neck+Vector3(.194*s,-.044,0)
        link(hip+Vector3(.094*s,0,0),k,.19,PANTS)
        part(sphere,k,Vector3.ONE*.165,PANTS)
        link(k,a,.149,PANTS)
        link(a,toe,.089,SKIN)
        part(sphere,toe,Vector3(.095,.066,.118),SKIN)
        part(sphere,shoulder,Vector3.ONE*.154,CLOTH)
        link(shoulder,e,.14,CLOTH)
        part(sphere,e,Vector3.ONE*.112,SKIN)
        link(e,h.lerp(e,.13),.099,SKIN)
        var palm := Vector3(.091,.054,.157)
        if kind in ["raise","face","mouth","nose","ears"]:
            palm = Vector3(.085,.15,.046)
        if kind=="fold" and school!=2:
            palm = Vector3(.16,.077,.053)
        part(sphere,h,palm,SKIN)
    if kind in ["footR","footL"]:
        part(block,Vector3(0,.383,-.19),Vector3(.58,.066,.38),"bc8957")
        part(block,Vector3(0,.176,-.19),Vector3(.42,.352,.31),"805335")
    var water: Vector3 = p[13]
    if water!=Vector3.ZERO and t>.83:
        for j in range(14):
            var v := fmod(j*.213+elapsed*1.45,1.0)
            var d := Vector3(.081*cos(j*2.4),.072-v*(.88 if kind=="pour" else .155),.053+.066*sin(j*2.4))
            part(sphere,water+d,Vector3(.015,.039,.015),"72e6ff")
    for i in range(cursor,parts.size()):
        parts[i].hide()
    var focus := Vector3(0,.867,.16)
    var size := 2.08
    if kind in ["hands","mouth","nose","face","armR","armL","head","ears","roots","pour"]:
        focus = Vector3(0,1.399,.15)
        size = 1.13
    elif kind in ["footR","footL"]:
        focus = Vector3(0,.386,.17)
        size = 1.21
    elif kind in ["sit","right","left","down"]:
        focus = Vector3(0,.50,.39)
        size = 1.44
    var view := -.53 if not mat else -1.21
    if kind in ["right","left","raise","fold","armL","footL"]:
        view = .28
    view += angle*PI/2
    camera.size = size
    camera.position = focus+Vector3(sin(view),.19,cos(view))*4
    camera.look_at(focus)
