extends RefCounted

var art
var box := BoxMesh.new()
var cylinder := CylinderMesh.new()
var ball := SphereMesh.new()
const GOLD := "dba859"
const SAND := "d3bda1"
const GLASS := "34515b"

func piece(frame: Transform3D, at: Vector3, size: Vector3, color: String, mesh: Mesh = null) -> void:
    art.part(frame,box if mesh==null else mesh,at,size,color)

func build(builder, tower: Mesh) -> void:
    art = builder
    cylinder.radial_segments = 48
    cylinder.height = 1
    var clock := Transform3D(Basis(Vector3.UP,-.48),Vector3(26,0,-59))
    hotel(clock,12,35,0)
    for s in [-1,1]:
        hotel(clock.translated_local(Vector3(11*s,0,2)),9,29,1)
        hotel(clock.translated_local(Vector3(20*s,0,6)),8,25,2)
    piece(clock,Vector3(0,37,0),Vector3(11,10,11),"63534b")
    for h in [32,33,41.7,42.4]:
        piece(clock,Vector3(0,h,0),Vector3(11.9,.38,11.9),GOLD)
    for j in range(4):
        var face := clock.rotated_local(Vector3.UP,j*PI/2).translated_local(Vector3(0,37.25,5.55))
        for band in [[9,.03,GOLD],[8.49,.12,"104943"],[7.94,.18,"a8e8bb"]]:
            piece(face.rotated_local(Vector3.RIGHT,PI/2),Vector3(0,band[1],0),Vector3(band[0],.12,band[0]),band[2],cylinder)
        for k in range(60):
            var tick := face.rotated_local(Vector3.BACK,k*TAU/60)
            piece(tick,Vector3(0,3.54,.28),Vector3(.19,.62,.1) if k%5==0 else Vector3(.075,.24,.1),"123c38")
        for hand in [[.94,2.38],[-1.05,3.22]]:
            piece(face.rotated_local(Vector3.BACK,hand[0]),Vector3(0,hand[1]*.43,.41),Vector3(.26,hand[1],.13),"162d31")
        piece(face,Vector3(0,0,.51),Vector3(.55,.55,.3),GOLD,ball)
        for side in [-1,1]:
            piece(face,Vector3(5*side,2,0),Vector3(.42,9,.42),GOLD)
    for i in range(7):
        var width := 9-i*1.08
        piece(clock,Vector3(0,42.8+i*.56,0),Vector3(width,.58,width),"41615c" if i%2 else GOLD)
    piece(clock,Vector3(0,48,0),Vector3(.48,6,.48),GOLD,cylinder)
    for i in range(31):
        var a := lerpf(-2.51,2.51,i/30.0)
        var thick := .12+.53*cos(a*.6)
        piece(clock,Vector3(1.33*sin(a),51.9-1.33*cos(a),0),Vector3.ONE*thick,GOLD,ball)
    art.flush()
    # Streets beyond the colonnade, in separate batches from the clock.
    for side in range(4):
        var frame := Transform3D(Basis(Vector3.UP,side*PI/2),Vector3.ZERO)
        for i in range(9):
            if side==0 and i>=4:
                continue
            if side==3 and i<2:
                continue
            var id := side*9+i
            hotel(frame.translated_local(Vector3((i-4)*10.7,0,-53-id%4)),8+id%3,14+(id*17)%14,id)
        art.flush()
    medina(tower)

func hotel(frame: Transform3D, width: float, height: int, id: int) -> void:
    var stone: String = ["9f8268","bfaa91","827067","c4ae88"][id%4]
    piece(frame,Vector3(0,height*.5,0),Vector3(width,height,8),stone)
    piece(frame,Vector3(0,height+.6,0),Vector3(width*.79,1.3,6.6),GLASS)
    for side in range(4):
        var f := frame.rotated_local(Vector3.UP,side*PI/2)
        var w := width if side%2==0 else 8.0
        var z := 4.0 if side%2==0 else width*.5
        for floor_id in range(9,height,2):
            piece(f,Vector3(0,floor_id,z+.03),Vector3(w*.91,1.4,.09),GLASS)
            if (id+floor_id+side)%3==0:
                piece(f,Vector3(w*((id+floor_id)%5-2)/6.0,floor_id,z+.1),Vector3(w*.12,1,.08),"ffd58e")
        for col in range(7):
            piece(f,Vector3((col-3)*w*.15,height*.5,z+.18),Vector3(.27,height,.37),stone)
        for y in [height-3,height]:
            piece(f,Vector3(0,y,z+.25),Vector3(w+.55,.35,.5),SAND)

func medina(tower: Mesh) -> void:
    var site := Transform3D(Basis.IDENTITY,Vector3(840,0,0))
    art.world._add_location_platform("Medina",Vector3(840,-.3,0),Color("e2d9c9"))
    piece(site,Vector3(0,4,-21),Vector3(79,8,14),SAND)
    art.world._solid(Vector3(840,4,-21),Vector3(79,8,14))
    for j in range(-6,7):
        var bay := site.translated_local(Vector3(j*6,0,-13.9))
        piece(bay,Vector3(0,2.5,0),Vector3(4,5,.23),"493a34")
        piece(bay,Vector3(0,5,0),Vector3(4,4,.26),"493a34",ball)
        for s in [-1,1]:
            piece(bay,Vector3(2.56*s,3.8,.21),Vector3(.58,7.6,.59),"fff0d4",cylinder)
            piece(bay,Vector3(s,2.4,.23),Vector3(1.72,4.69,.2),"936435")
            for h in [1,3.8]:
                piece(bay,Vector3(s,h,.38),Vector3(1.25,1.2,.09),GOLD)
        piece(bay,Vector3(0,8,0),Vector3(6,.46,1),"fff0d4")
        piece(bay,Vector3(0,8,-3),Vector3(2.8,2,2.8),"eee6da",art.dome)
    for x in [-32,-12,16,32]:
        piece(site,Vector3(x,0,-20),Vector3(.76,.87,.76),"",tower)
    piece(site,Vector3(3,10,-19),Vector3(11,5,11),"206347",cylinder)
    piece(site,Vector3(3,12,-19),Vector3(5.65,7,5.65),"13844e",art.dome)
    piece(site,Vector3(3,19,-19),Vector3(.2,4,.2),GOLD,cylinder)
    for y in [19.25,20,20.54]:
        piece(site,Vector3(3,y,-19),Vector3.ONE*.52,GOLD,ball)
    for j in range(-9,10):
        for axis in [0,1]:
            piece(site.rotated_local(Vector3.UP,axis*PI/2),Vector3(j*4,-.049,0),Vector3(.07,.012,81),"a89a87")
    var canopy := fabric()
    for s in [-1,1]:
        art.world._solid(Vector3(840+s*39,1,0),Vector3(1,3,82))
        art.world._solid(Vector3(840,1,s*39),Vector3(82,3,1))
        for x in [10,23,36]:
            for z in [-5,8,21,34]:
                var post := site.translated_local(Vector3(s*x,0,z))
                piece(post,Vector3(0,5,0),Vector3(.63,10,.63),"e9d8bd",cylinder)
                art.world._solid(post.origin+Vector3.UP*4,Vector3(.7,8,.7))
                for h in [.4,5.2,7.3]:
                    piece(post,Vector3(0,h,0),Vector3(.85,.34,.85),GOLD,cylinder)
                for k in range(8):
                    var arm := post.rotated_local(Vector3.UP,k*PI/4)
                    piece(arm.translated_local(Vector3(0,8.6,3)).rotated_local(Vector3.RIGHT,-.39),Vector3.ZERO,Vector3(.16,.18,6.5),"947657")
                piece(post,Vector3.ZERO,Vector3.ONE,"",canopy)
    for side in [1,2,3]:
        for i in range(-3,4):
            hotel(site.rotated_local(Vector3.UP,side*PI/2).translated_local(Vector3(11*i,0,-46)),10,14+abs(i)*2,abs(i))
    art.flush()
    art.hills(840)

func cloth_point(r: float, u: float) -> Vector3:
    var fold := absf(sin(u*PI*4))
    return Vector3((u-.5)*12.7*r,7.36+2.93*sqrt(r)-.32*r*fold,6.35*r)

func fabric() -> ArrayMesh:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for side in range(4):
        var rot := Basis(Vector3.UP,side*PI/2)
        for k in range(16):
            var u := k/16.0
            var v := (k+1)/16.0
            for j in range(8):
                var r := maxf(.028,j/8.0)
                var end := (j+1)/8.0
                var tint := Color("bd9554") if j==7 else Color("f6ead3" if k%4<2 else "e5d6be")
                art.world._quad(st,rot*cloth_point(r,u),rot*cloth_point(end,u),rot*cloth_point(end,v),rot*cloth_point(r,v),tint)
    st.generate_normals()
    var mat := StandardMaterial3D.new()
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    mat.vertex_color_use_as_albedo = true
    st.set_material(mat)
    return st.commit()
