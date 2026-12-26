extends RefCounted

# Body sections are in metres, facing +Z. One indexed surface per pilgrim.
# Profile rows: height, half-width, depth, forward offset, optional lateral offset.
var vertices := PackedVector3Array()
var colors := PackedColorArray()
var bones := PackedInt32Array()
var weights := PackedFloat32Array()
var indices := PackedInt32Array()
var fine := false
var travel := false
var skin: Color
var textile: Color
var hair: Color
var scarf := false
var sides := 12

func make(variant: int) -> ArrayMesh:
    fine = variant < 0
    travel = variant == -2
    var style := maxi(0,variant)
    scarf = style in [2,5,7]
    sides = 24 if fine else 12
    skin = Color(["a76b48","613a2a","ca8761","d79e76","74452e","91583d","b37955","6f4533"][style])
    textile = Color(["f5f2e8","e8e4d8","354354","fffaf0","f1f1ea","455b54","eadfcf","292839"][style])
    if travel:
        textile = Color("355461")
    hair = Color("37281f") if style != 3 else Color("958b7a")
    face(style)
    garments()
    for side in [-1,1]:
        limbs(side)
    var normals := PackedVector3Array()
    normals.resize(vertices.size())
    for i in range(0,indices.size(),3):
        var a := indices[i]
        var b := indices[i+1]
        var c := indices[i+2]
        var n := (vertices[c]-vertices[a]).cross(vertices[b]-vertices[a])
        normals[a] += n
        normals[b] += n
        normals[c] += n
    for i in range(normals.size()):
        normals[i] = normals[i].normalized() if normals[i].length_squared() > 0 else Vector3.UP
    var data := []
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX] = vertices
    data[Mesh.ARRAY_NORMAL] = normals
    data[Mesh.ARRAY_INDEX] = indices
    data[Mesh.ARRAY_COLOR] = colors
    data[Mesh.ARRAY_BONES] = bones
    data[Mesh.ARRAY_WEIGHTS] = weights
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.88
    material.metallic_specular = 0.23
    mesh.surface_set_material(0,material)
    return mesh

func section(rows: Array, tint: Color, joint: int, count: int, origin := Vector3.ZERO, shape := "", other := 0, blend: Array = []) -> void:
    var start := vertices.size()
    for j in range(rows.size()):
        var row: Array = rows[j]
        var y: float = row[0]
        var weight: float = blend[j] if j < blend.size() else 0.0
        for i in range(count):
            var a := TAU*i/count
            var x := sin(a)
            var z := cos(a)
            var p := Vector3(x*row[1],y,z*row[2]+row[3])
            if row.size() > 4:
                p.x += float(row[4])
            var shade := 1.0
            var second := other
            var w := weight
            var third := 0
            var extra := 0.0
            match shape:
                "skirt":
                    var folds := sin(9*a+2*y)*0.63+sin(15*a-3*y)*0.37
                    var flare := clampf((1.0-y)*1.6,0,1)
                    p += Vector3(x,0,z)*folds*(0.005+0.013*flare)
                    p.y += (0.014*sin(3*a)+0.01*x)*flare
                    shade = 0.94+0.05*folds
                    second = 13 if z >= 0 else 14
                    var amount := smoothstep(0,.53,absf(z))
                    w = clampf((.91-y)/.37,0,1)*amount
                    if z > 0:
                        third = 15
                        extra = clampf((.91-y)/.16,0,1)*amount-w
                "wrap":
                    var drape := 0.04*x-0.058*z*z
                    p.y += drape*clampf((1.49-y)*4.0,0,1)
                    shade = 0.98 if j%2==1 else 0.87
                "scarf":
                    p.y += (.055*x-.115*maxf(0,z))*clampf((1.5-y)*5,0,1)
                    p.z += z*sin(a*12)*0.008
                "sole":
                    p.x *= 1.0+0.15*z
                "eye":
                    p.z -= p.x * signf(origin.x)*.40
                    p.y += p.x * signf(origin.x)*.10
                "cap":
                    p.y += (0.05*z+.009*sin(5*a)+.004*cos(9*a))*clampf((1.746-y)/.085,0,1)
            vertices.append(p+origin)
            colors.append(Color(tint.r*shade,tint.g*shade,tint.b*shade))
            bones.append_array(PackedInt32Array([joint,second,third,0]))
            weights.append_array(PackedFloat32Array([1.0-w-extra,w,extra,0]))
            if j>0:
                var k := start+(j-1)*count+i
                var next := start+(j-1)*count+(i+1)%count
                indices.append_array(PackedInt32Array([k,k+count,next,next,k+count,next+count]))
    var end := start+(rows.size()-1)*count
    for i in range(1,count-1):
        indices.append_array(PackedInt32Array([start,start+i,start+i+1,end,end+i+1,end+i]))

func oval(at: Vector3, r: Vector3, tint: Color, joint: int, count := 8, shape := "") -> void:
    var rows := []
    for j in range(5):
        var angle := lerpf(-1.45,1.45,j/4.0)
        rows.append([r.y*sin(angle),r.x*cos(angle),r.z*cos(angle),0])
    section(rows,tint,joint,count,at,shape)

func face(style: int) -> void:
    section([[1.41,.074,.072,0],[1.55,.059,.059,.005],[1.61,.062,.060,.014]],skin.darkened(.13),1,10)
    section([[1.531,.033,.044,.058],[1.55,.062,.075,.035],[1.59,.082,.095,.013],
        [1.633,.090,.108,.003],[1.68,.088,.107,-.003],[1.727,.084,.098,-.007],
        [1.766,.063,.078,-.01],[1.788,.027,.039,-.012],[1.792,.01,.014,-.012]],skin,2,sides)
    if not scarf:
        if style != 4:
            section([[1.655,.091,.112,-.006],[1.699,.095,.116,-.008],[1.74,.089,.104,-.008],
                [1.78,.065,.08,-.009],[1.793,.036,.047,-.009],[1.797,.01,.013,-.009]],hair,2,sides,Vector3.ZERO,"cap")
        if style != 1:
            section([[1.515,.028,.034,.069],[1.533,.057,.05,.061],[1.559,.074,.066,.042],
                [1.59,.084,.078,.024],[1.604,.081,.072,.022]],hair,2,sides)
    else:
        section([[1.30,.229,.162,-.035],[1.39,.221,.153,-.031],[1.49,.136,.128,-.029],
            [1.59,.109,.105,-.027],[1.69,.105,.118,-.022],[1.75,.096,.123,-.011],
            [1.791,.072,.089,-.01],[1.81,.035,.05,-.012],[1.814,.012,.02,-.012]],textile.lightened(.11),1,16,Vector3.ZERO,"",2,[0,.06,.33,.72,1,1,1,1,1])
    section([[1.607,.013,.012,.109],[1.617,.018,.018,.109],[1.628,.011,.018,.106],[1.663,.008,.009,.099]],skin,2,8)
    oval(Vector3(0,1.587,.108),Vector3(.024,.003,.004),skin.darkened(.45),2)
    for signum in [-1.0,1.0]:
        var x := float(signum)
        if not scarf:
            oval(Vector3(.089*x,1.625,-.006),Vector3(.015,.03,.017),skin,2)
        oval(Vector3(.035*x,1.648,.100),Vector3(.016,.006,.0035),Color("e7ceb3"),2,8,"eye")
        oval(Vector3(.034*x,1.648,.103),Vector3(.006,.006,.0028),Color("33241c"),2,8,"eye")
        oval(Vector3(.035*x,1.654,.101),Vector3(.016,.0018,.003),skin.darkened(.44),2,8,"eye")
        oval(Vector3(.035*x,1.666,.098),Vector3(.021,.004,.005),hair,2,8,"eye")
        if fine:
            oval(Vector3(.032*x,1.65,.106),Vector3(.0015,.0015,.0015),Color("e5c7a6"),2)
            oval(Vector3(.079*x,1.61,.031),Vector3(.008,.043,.013),hair,2)
            oval(Vector3(.017*x,1.598,.107),Vector3(.021,.006,.007),hair,2)

func garments() -> void:
    var hem := .16 if scarf or travel else .391
    var n := 52 if fine else 20
    section([[hem,.247,.202,0],[hem+.024,.25,.205,0],[.50,.245,.201,0],[.57,.23,.184,0],[.675,.224,.175,-.006],[.75,.22,.174,-.008],
        [.82,.217,.165,-.006],[.88,.204,.156,-.009],[1.03,.175,.132,0],[1.09,.162,.126,0]],textile,0,n,Vector3.ZERO,"skirt")
    section([[1.0,.191,.15,0],[1.055,.199,.157,0],[1.087,.184,.142,0],[1.13,.185,.146,0],
        [1.157,.195,.161,0],[1.18,.19,.15,0],[1.245,.204,.157,.003],[1.27,.207,.167,.005],
        [1.29,.21,.157,.004],[1.346,.219,.158,.002],[1.371,.23,.161,0],[1.402,.239,.151,0],
        [1.444,.235,.134,0],[1.47,.187,.113,0],[1.494,.084,.078,.004]],
        textile,1,sides,Vector3.ZERO,"wrap",0,[.84,.77,.71,.56,.45,.4,.25,.16,.1])
    if scarf:
        # Loose shoulder cape with an asymmetric, pleated front edge.
        section([[1.187,.236,.191,0],[1.21,.244,.193,0],[1.25,.25,.19,0],
            [1.328,.283,.182,0],[1.356,.291,.188,0],[1.412,.287,.179,0],
            [1.463,.245,.155,-.008],[1.524,.134,.126,-.019],[1.57,.108,.107,-.024]],
            textile.lightened(.089),1,24,Vector3.ZERO,"scarf",2,[0,0,0,0,0,0,.03,.35,.72])
    if travel:
        section([[1.46,.096,.088,.001],[1.51,.091,.084,.001],[1.518,.088,.082,.002]],Color("253948"),1,24)
        for i in range(4):
            oval(Vector3(0,1.438-i*.045,.139+i*.011),Vector3(.007,.007,.006),Color("c2af8c"),1)
        # Strap wraps over the left shoulder and down to a travel satchel.
        for signum in [-1,1]:
            var strap := []
            var factors := []
            for i in range(22):
                var u := i/21.0
                var x := lerpf(-.17,.145,u)
                var y := lerpf(.936,1.486,u)
                var z := float(signum)*(.11+.061*sin(PI*u)+.022*u-.072*pow(u,18))
                strap.append([y,.029,.012,z,x])
                factors.append(1.0-smoothstep(.04,.57,u))
            section(strap,Color("795237"),1,8,Vector3.ZERO,"",0,factors)
        section([[1.456,.029,.064,0,.131],[1.488,.028,.049,0,.146]],Color("795237"),1,10)
        section([[.808,.079,.049,.112,-.174],[.843,.105,.055,.112,-.174],
            [.965,.104,.057,.112,-.174],[.991,.084,.044,.112,-.174]],Color("734a34"),0,12)
        oval(Vector3(-.174,.923,.173),Vector3(.018,.012,.007),Color("dbad66"),0)
    elif not scarf:
        # Overlapping woven border crossing the chest and back.
        for j in range(3):
            var rings := []
            for v in [0,.013,.044,.052]:
                rings.append([1.144+j*.054+v,.216+j*.009,.174+(0.005 if v==.013 else 0.0),0])
            var first := vertices.size()
            section(rings,textile.darkened(.045*j),1,sides,Vector3.ZERO,"wrap")
            for k in range(first,vertices.size()):
                vertices[k].y += vertices[k].x*.52
    if fine and not travel:
        # A woven waist border and an overlapping vertical seam.
        section([[.965,.196,.157,0],[.984,.194,.154,0],[1.004,.19,.153,0]],Color("d8d1bd"),0,32)


func limbs(signum: int) -> void:
    var left := signum < 0
    var shoulder := 3 if left else 5
    var hip := 7 if left else 10
    var arm := Vector3(signum*.24,0,0)
    var leg := Vector3(signum*.102,0,0)
    var n := 12 if fine else 8
    section([[1.061,.046,.048,0],[1.11,.048,.052,0],[1.25,.057,.067,0],
        [1.37,.062,.07,0],[1.416,.052,.054,0],[1.434,.023,.024,0]],skin,shoulder,n,arm,"",shoulder+1,[.88,.34,0])
    section([[1.214 if not scarf else .822,.073,.079,0],[1.30,.077,.089,0],[1.405,.076,.085,0],
        [1.448,.055,.061,0],[1.462,.022,.03,0]],textile,shoulder,n,arm,"",shoulder+1,[1.0 if scarf else 0.0,0])
    if not scarf:
        section([[.815,.029,.031,0],[.891,.034,.04,0],[1.012,.051,.056,0],
            [1.088,.048,.05,0],[1.128,.042,.043,0]],skin,shoulder+1,n,arm,"",shoulder,[0,0,.03,.34,.78])
    section([[.672,.013,.021,.01],[.69,.019,.034,.005],[.757,.024,.046,0],
        [.795,.023,.039,0],[.836,.027,.031,0]],skin,shoulder+1,n,arm)
    oval(arm+Vector3(-.013*signum,.759,.044),Vector3(.014,.039,.015),skin,shoulder+1)
    if fine:
        for i in range(4):
            oval(arm+Vector3(-.003,.687,.032-.019*i),Vector3(.014,.038-.002*i,.009),skin,shoulder+1)
    section([[.064,.037,.039,0],[.145,.037,.041,0],[.26,.051,.061,-.012],[.356,.065,.074,-.014],
        [.445,.058,.061,.003],[.51,.067,.067,0],[.568,.061,.066,0]],
        skin,hip+1,n,leg,"",hip,[0,0,0,.025,.27,.87,1])
    var foot := hip+2
    section([[.006,.052,.131,.067],[.023,.053,.132,.067],[.035,.051,.128,.067]],Color("41342b"),foot,n,leg,"sole")
    section([[.031,.049,.123,.066],[.055,.05,.12,.064],[.08,.039,.062,.011],[.118,.032,.038,0]],skin,foot,n,leg,"sole")
    section([[.029,.056,.031,.108],[.066,.054,.03,.108],[.079,.039,.03,.108]],Color("765338"),foot,n,leg)
