extends Node3D

const Builder = preload("res://scripts/pilgrim_mesh.gd")
const JOINTS := ["Pelvis","Spine","Head","Arm_R","Forearm_R","Arm_L","Forearm_L","Thigh_R","Shin_R","Foot_R","Thigh_L","Shin_L","Foot_L","FrontFold","BackFold","KneeFold"]
const PARENTS := [-1,0,1,1,3,1,5,0,7,8,0,10,11,0,0,0]
const PIVOTS := [
    Vector3(0,.91,0),Vector3(0,1.04,0),Vector3(0,1.52,0),
    Vector3(-.24,1.403,0),Vector3(-.24,1.094,0),Vector3(.24,1.403,0),Vector3(.24,1.094,0),
    Vector3(-.102,.91,0),Vector3(-.102,.491,0),Vector3(-.102,.072,0),
    Vector3(.102,.91,0),Vector3(.102,.491,0),Vector3(.102,.072,0),
    Vector3(0,.91,0),Vector3(0,.91,0),Vector3(0,.91,0)]
static var models := {}
var rig := Skeleton3D.new()
var body := MeshInstance3D.new()
var phase := 0.0
var blend := 0.0
var gesture := ""
var elapsed := 0.0
var breath := 0.0

func build(style: int, simple_shadows: bool) -> void:
    if not models.has(style):
        models[style] = Builder.new().make(style)
    rig.name = "Skeleton3D"
    add_child(rig)
    var skin := Skin.new()
    for i in range(JOINTS.size()):
        rig.add_bone(JOINTS[i])
        var parent: int = PARENTS[i]
        var offset: Vector3 = PIVOTS[i]
        if parent >= 0:
            rig.set_bone_parent(i,parent)
            offset -= PIVOTS[parent]
        rig.set_bone_rest(i,Transform3D(Basis.IDENTITY,offset))
        skin.add_bind(i,Transform3D(Basis.IDENTITY,-PIVOTS[i]))
    rig.reset_bone_poses()
    body.name = "PilgrimMesh"
    body.mesh = models[style]
    body.skin = skin
    body.skeleton = NodePath("..")
    body.custom_aabb = AABB(Vector3(-.7,-.15,-.85),Vector3(1.4,2.4,1.85))
    if simple_shadows:
        body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    rig.add_child(body)
    animate(0,0)

func set_travel_outfit(on: bool) -> void:
    var style := -2 if on else -1
    if not models.has(style):
        models[style] = Builder.new().make(style)
    body.mesh = models[style]

func pose(joint: int, x: float, y := 0.0, z := 0.0) -> void:
    rig.set_bone_pose_rotation(joint,Quaternion.from_euler(Vector3(x,y,z)))

func perform(kind: String) -> void:
    gesture = kind
    elapsed = 0

func animate(delta: float, speed: float) -> void:
    breath += delta
    elapsed += delta
    var pickup := 0.0
    var wind := 0.0
    var release := 0.0
    if gesture == "pickup":
        pickup = pow(sin(PI * minf(elapsed/.85,1.0)),2)
    elif gesture == "throw":
        wind = smoothstep(0,.2,elapsed)*(1.0-smoothstep(.2,.37,elapsed))
        release = smoothstep(.2,.38,elapsed)*(1.0-smoothstep(.4,.8,elapsed))
    if elapsed >= .85:
        gesture = ""
    var stride := clampf(speed/1.42,0,1)
    blend = move_toward(blend,stride,delta*6)
    var jog := smoothstep(1.8,4.7,speed)
    phase = fmod(phase+delta*minf(12.3,TAU*speed/1.36),TAU)
    var wave := sin(phase)*blend
    var sweep := cos(phase)*blend
    var drop := .014+(.055+.02*jog)*absf(sweep)-.012*absf(wave)+.368*pickup
    rig.set_bone_pose_position(0,PIVOTS[0]+Vector3(wave*.022,-drop,-.08*pickup))
    pose(0,0,.065*sweep,.024*wave)
    pose(1,.014+.092*jog+1.10*pickup+.004*sin(breath*2.7),-.17*sweep+.36*(wind-release),-.035*wave)
    pose(2,-.035*jog-.36*pickup,.105*sweep+.024*sin(breath*1.6),.012*wave)
    var front := 0.0
    var back := 0.0
    for side in range(2):
        var signum := 1.0 if side==0 else -1.0
        var hip := 7+side*3
        var swing := maxf(0,-signum*wave)
        var travel := signum*sweep*(.307+.05*jog)
        var lift := swing*(.106+.14*jog)
        var depth := travel+.08*pickup
        var height := .838-drop-lift
        var bend := acos(clampf(Vector2(height,depth).length()/.838,0,1))
        var thigh := -atan2(depth,height)-bend
        pose(hip,thigh)
        pose(hip+1,2*bend)
        pose(hip+2,-thigh-2*bend+.45*swing*maxf(0,-sweep*signum))
        front = maxf(front,-.419*sin(thigh))
        back = minf(back,travel*.72)
        var arm := 3+side*2
        var pitch := signum*sweep*(.35+.14*jog)+.075
        var elbow := -.19-.68*jog-.09*absf(wave)
        var roll := -.092*signum
        if side == 0:
            pitch += -1.33*pickup-1.22*wind-1.9*release
            elbow += .18*pickup-1.71*wind
            roll -= .96*wind+.2*release
        else:
            pitch -= .6*pickup
        pose(arm,pitch,0,roll)
        pose(arm+1,elbow)
    rig.set_bone_pose_position(13,Vector3(0,.026*pickup,maxf(0,front-.013+.036*pickup)))
    rig.set_bone_pose_position(15,Vector3(0,.026*pickup,(front+.03)*pickup))
    rig.set_bone_pose_position(14,Vector3(0,0,back*.76))

func hand_position() -> Vector3:
    return rig.global_transform * (rig.get_bone_global_pose(4)*Vector3(0,-.34,.03))
