extends RefCounted

var world
var batches := {}
var arch: ArrayMesh
var unit := BoxMesh.new()
var shaft := CylinderMesh.new()
var dome := SphereMesh.new()
var stone: Texture2D
var cloth: Texture2D

func build(root) -> void:
    world = root
    arch = world._arch_mesh()
    shaft.radial_segments = 20
    shaft.rings = 1
    dome.is_hemisphere = true
    dome.radius = 1
    dome.height = 1
    dome.radial_segments = 32
    dome.rings = 10
    stone = texture(false)
    cloth = texture(true)
    for node in world.get_children():
        if not node is MeshInstance3D or not node.material_override is StandardMaterial3D:
            continue
        var mat: StandardMaterial3D = node.material_override
        var label := str(node.name)
        if label == "Kaaba":
            mat.albedo_texture = cloth
            mat.uv1_scale = Vector3(12,9,1)
            mat.albedo_color = Color("25242a")
        elif label in ["Courtyard","Miqat path","Miqat ground","Sa'i marble corridor"]:
            mat.albedo_texture = stone
            mat.uv1_scale = Vector3(node.mesh.size.x / 3.2,node.mesh.size.z / 3.2,1)
            mat.roughness = 0.39
            mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    for side in range(4):
        var rot := Basis(Vector3.UP, side*PI/2)
        arcade(Transform3D(rot,rot * Vector3(0,0,-39)),10,7.8,2)
    for side in [-1,1]:
        arcade(Transform3D(Basis.IDENTITY, Vector3(-140+side*17,0,-8)),4,6,1)
        arcade(Transform3D(Basis(Vector3.UP,-side*PI/2),Vector3(-140+side*14,0,6)),4,6,1)
    var gate := Transform3D(Basis.IDENTITY,Vector3(-140,0,-8))
    part(gate,unit,Vector3(0,5,0),Vector3(12,0.65,3),"956844")
    part(gate,unit,Vector3(0,5.46,0),Vector3(12.4,0.26,3.3),"e6d3ad")
    part(gate,shaft,Vector3(0,5.9,0),Vector3(7,0.35,7),"937546")
    part(gate,dome,Vector3(0,6.18,0),Vector3(3.35,3.1,3.35),"527870")
    part(gate,shaft,Vector3(0,9.7,0),Vector3(0.13,0.6,0.13),"cd9947")
    for x in [-5.0,5.0]:
        for band in [0.26,3.65,5.86,9.0,11.8]:
            part(gate,shaft,Vector3(x,band,0),Vector3(1.95,0.14,1.95),"b38b51")
        part(gate,shaft,Vector3(x,6.9,0),Vector3(1.52,2.4,1.52),"f2dfba")
        part(gate,shaft,Vector3(x,10.45,0),Vector3(1.1,1.48,1.1),"d6bc92")
        part(gate,dome,Vector3(x,11.96,0),Vector3(0.85,1.32,0.85),"527870")
        part(gate,shaft,Vector3(x,13.7,0),Vector3(0.1,0.6,0.1),"cd9947")
    flush()
    towers()
    kiswah()
    landmarks()
    stations()
    forecourt()
    mina()
    arafat()
    for x in [-140,0,140,280,420,560]:
        hills(float(x))

func arcade(frame: Transform3D, count: int, width: float, levels: int) -> void:
    var span := count*width
    for level in range(levels):
        var y := level*7.0
        part(frame,unit,Vector3(0,y+3.45,-4),Vector3(span,7,0.5),"55483c")
        part(frame,unit,Vector3(0,y+6.78,-1.7),Vector3(span+0.6,0.62,5.2),"ecdcc1")
        part(frame,unit,Vector3(0,y+6.39,0.46),Vector3(span+0.6,0.19,0.48),"966637")
        part(frame,unit,Vector3(0,y+7.13,0.32),Vector3(span+0.76,0.14,1.28),"bc9453")
        for i in range(count+1):
            var x := width*i-span/2
            if level == 0:
                world._solid(frame*Vector3(x,2.9,0),Vector3(1.1,5.8,1.1))
            part(frame,shaft,Vector3(x,y+1.85,0),Vector3(0.96,1.85,0.96),"ecdfc8")
            for h in [0.28,3.52]:
                part(frame,unit,Vector3(x,y+h,0),Vector3(1.38,0.55,1.38),"d8be97")
            for h in [0.63,3.18,3.84]:
                part(frame,shaft,Vector3(x,y+h,0),Vector3(1.26,0.085,1.26),"ae7d41")
            if i == count:
                continue
            x += width/2
            part(frame,arch,Vector3(x,y+3.6,0),Vector3(width/2,2.75,1.55),"")
            part(frame,arch,Vector3(x,y+3.6,-2.8),Vector3(width/2,2.75,1),"")
            part(frame,unit,Vector3(x,y+2.18,-3.66),Vector3(width*0.62,4.41,0.28),"153631")
            for j in range(-2,3):
                part(frame,unit,Vector3(x+j*width*0.105,y+2.26,-3.48),Vector3(0.064,4.4,0.12),"9d7644")
            for h in [1.3,3.6,4.38]:
                part(frame,unit,Vector3(x,y+h,-3.47),Vector3(width*0.62,0.08,0.12),"9d7644")
            if level == levels-1:
                for j in range(6):
                    part(frame,unit,Vector3(x+width*(j-2.5)/6,y+7.56,0),Vector3(width/12,0.84,0.55),"e4d2b2")

# Each repeating material and mesh pair needs one batch per facade.
    flush()

func part(frame: Transform3D, mesh: Mesh, pos: Vector3, dimensions: Vector3, color: String) -> void:
    var key := str(mesh.get_instance_id())+color
    if not batches.has(key):
        batches[key] = [mesh,color,[]]
    batches[key][2].append(frame * Transform3D(Basis.from_scale(dimensions),pos))

func flush() -> void:
    for group in batches.values():
        var node := MultiMeshInstance3D.new()
        var multi := MultiMesh.new()
        multi.transform_format = MultiMesh.TRANSFORM_3D
        multi.mesh = group[0]
        multi.instance_count = group[2].size()
        for i in range(multi.instance_count):
            multi.set_instance_transform(i,group[2][i])
        node.multimesh = multi
        if group[1] != "":
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(group[1])
            mat.roughness = 0.72
            if group[1] in ["e7b652","ab772c"]:
                mat.metallic = .44
                mat.roughness = .37
            if group[1]=="a8e8bb":
                mat.emission_enabled = true
                mat.emission = Color("7cd599")
                mat.emission_energy_multiplier = .48
            if group[1] == "23eb80":
                mat.emission_enabled = true
                mat.emission = Color("1dfd83")
            if group[1] == "ffd58e":
                mat.emission_enabled = true
                mat.emission = Color("ffaf48")
                mat.emission_energy_multiplier = .7
            if group[1] == "337479":
                mat.roughness = .15
                mat.metallic = .32
            node.material_override = mat
        world.add_child(node)
    batches.clear()

func texture(fabric: bool) -> Texture2D:
    var noise := FastNoiseLite.new()
    noise.frequency = 0.026
    var img := Image.create(256,256,false,Image.FORMAT_RGB8)
    for y in range(256):
        for x in range(256):
            var n := noise.get_noise_2d(x,y)
            var k := 0.96 + 0.055*n
            if fabric:
                var pattern := cos((x+y)*TAU/64.0)*cos((x-y)*TAU/64.0)
                k = 0.67+0.1*n+0.13*(y%2)+0.16*smoothstep(0.48,0.6,pattern)
            else:
                k -= 0.14 * exp(-absf(n+0.15)*42)
                k -= 0.03*((x/128+y/128)%2)
                if x%128 == 0 or y%128 == 0:
                    k *= 0.64
            img.set_pixel(x,y,Color(k,k,k))
    img.generate_mipmaps()
    return ImageTexture.create_from_image(img)

func hills(center: float) -> void:
    var terrain := SurfaceTool.new()
    terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
    var noise := FastNoiseLite.new()
    noise.frequency = .054
    noise.seed = 4127+int(center)
    var points := PackedVector3Array()
    var cols := 192
    var rows := 8
    for i in range(cols):
        var a := TAU*i/cols
        var ray := Vector3(cos(a),0,sin(a))
        var peak := 13.0+noise.get_noise_2d(ray.x*61,ray.z*61)*13.0
        var start := 59.0 if center==0 else 41.0
        for j in range(rows+1):
            var u := float(j)/rows
            var grit := noise.get_noise_3d(ray.x*214,ray.z*214,u*72)
            var run := lerpf(start,69.0,u)+grit*1.6*sin(PI*u)
            var height := -2.0+u*(peak+2.0)+grit*2.7
            points.append(ray*run+Vector3.UP*height)
    for i in range(cols):
        for j in range(rows):
            var k := i*(rows+1)+j
            var m := ((i+1)%cols)*(rows+1)+j
            var rock := noise.get_noise_2d(points[k].x*4,points[k].z*4)
            var shade := Color("92664e").lerp(Color("e5c4a0"),.32+rock*.35+j*.045)
            world._quad(terrain,points[k],points[m],points[m+1],points[k+1],shade)
    terrain.generate_normals()
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    terrain.set_material(mat)
    var node := MeshInstance3D.new()
    node.mesh = terrain.commit()
    node.position.x = center
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.visibility_range_end = 88
    world.add_child(node)

# Each pair of heights defines a ledge, a taper or a vertical course.
func towers() -> void:
    var levels := [
        [0,2.1,0],[4.4,2.1,2],[4.7,1.75,0],[13.2,1.75,1],
        [13.5,2.1,2],[13.8,2.18,0],[14.5,1.35,0],[17.8,1.35,1],
        [18.1,1.51,0],[18.6,2.15,2],[18.72,2.24,0],[18.94,2.24,1],
        [19.0,1.12,0],[23.25,1.12,1],[23.55,1.29,0],[24.1,1.8,2],
        [24.2,1.92,0],[24.4,1.92,1],[24.46,.86,0],[27.64,.86,1],
        [28.13,1.35,2],[28.33,1.42,0],[28.42,.65,0],[30.4,.65,1],
        [30.61,.91,2],[30.83,.91,3],[31.25,.78,3],[31.65,.53,3],
        [32.08,.12,2],[33.48,.04,2],[33.73,0,2]]
    var colors := [Color("eae1ca"),Color("c4b397"),Color("c69d59"),Color("33665d")]
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in range(levels.size()-1):
        var low: Array = levels[j]
        var high: Array = levels[j+1]
        for k in range(32):
            var a := Vector3.BACK.rotated(Vector3.UP,k*TAU/32)
            var b := Vector3.BACK.rotated(Vector3.UP,(k+1)*TAU/32)
            var shade: Color = colors[low[2]]
            if k%4==0 and low[2]==1:
                shade = shade.darkened(.17)
            world._quad(st,a*low[1]+Vector3.UP*low[0],a*high[1]+Vector3.UP*high[0],
                b*high[1]+Vector3.UP*high[0],b*low[1]+Vector3.UP*low[0],shade)
    st.generate_normals()
    var finish := StandardMaterial3D.new()
    finish.vertex_color_use_as_albedo = true
    finish.cull_mode = BaseMaterial3D.CULL_DISABLED
    st.set_material(finish)
    var tower := st.commit()
    preload("res://scripts/cities.gd").new().build(self,tower)
    for x in [-40,40]:
        for z in [-40,40]:
            var origin := Transform3D(Basis.IDENTITY,Vector3(x,0,z))
            part(origin,tower,Vector3.ZERO,Vector3.ONE,"")
            for level in [[18.94,2.09],[24.4,1.78],[28.33,1.33]]:
                var base: float = level[0]
                var radius: float = level[1]
                for i in range(20):
                    var door := origin*Transform3D(Basis(Vector3.UP,i*TAU/20),Vector3.ZERO)
                    part(door,unit,Vector3(0,base+.43,radius),Vector3(.108,.86,.106),"e5c998")
                    part(door,unit,Vector3(0,base+.88,radius),Vector3(radius*.322,.11,.14),"ac8760")
            for j in range(8):
                var panel := origin*Transform3D(Basis(Vector3.UP,j*TAU/8),Vector3.ZERO)
                part(panel,unit,Vector3(0,16.3,1.346),Vector3(.49,2.39,.06),"305554")
                part(panel,unit,Vector3(0,21.37,1.115),Vector3(.34,2.68,.06),"305554")
                part(panel,unit,Vector3(0,26.24,.863),Vector3(.27,1.65,.056),"305554")
    flush()

func roof_point(edge: int, u: float, v: float) -> Vector3:
    var inset := 1.0-.945*v
    var ridge := pow(absf(u),5.0)*.20*(1.0-v)
    var y := 2.45 + 1.15*v + 1.26*v*v + ridge + .025*cos(u*PI*6)*(1.0-v)
    return Vector3(3.43*u*inset,y,3.43*inset).rotated(Vector3.UP,edge*PI/2)

func tent_roof() -> ArrayMesh:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for edge in range(4):
        for i in range(24):
            var u := i/12.0-1.0
            var next := (i+1)/12.0-1.0
            for j in range(6):
                var v := j/6.0
                var up := (j+1)/6.0
                var color := Color("f5f0e2") if i%6!=0 else Color("e1d9c9")
                world._quad(st,roof_point(edge,u,v),roof_point(edge,next,v),roof_point(edge,next,up),roof_point(edge,u,up),color)
            var a := roof_point(edge,u,0)
            var b := roof_point(edge,next,0)
            world._quad(st,a,b,Vector3(b.x,2.27,b.z),Vector3(a.x,2.27,a.z),Color("eae4d7"))
    st.generate_normals()
    var cloth_mat := StandardMaterial3D.new()
    cloth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    cloth_mat.vertex_color_use_as_albedo = true
    cloth_mat.roughness = .93
    st.set_material(cloth_mat)
    return st.commit()

func mina() -> void:
    var roof := tent_roof()
    for row in range(4):
        for col in range(7):
            var at := Vector3(112+col*9,0,-14+row*10)
            var frame := Transform3D(Basis.IDENTITY,at)
            part(frame,roof,Vector3.ZERO,Vector3.ONE,"")
            part(frame,shaft,Vector3(0,4.91,0),Vector3(.58,.12,.58),"d6caae")
            part(frame,shaft,Vector3(0,5.21,0),Vector3(.067,.27,.067),"887459")
            part(frame,unit,Vector3(0,1.22,-3),Vector3(6.2,2.56,.09),"ddd3b9")
            world._solid(at+Vector3(0,1.18,-3),Vector3(6.2,2.48,.13))
            part(frame,unit,Vector3(0,-.013,0),Vector3(6.16,.045,6.1),"456662")
            for side in [-1,1]:
                part(frame,unit,Vector3(3.06*side,1.21,0),Vector3(.10,2.56,6.1),"ede7da")
                world._solid(at+Vector3(3.06*side,1.18,0),Vector3(.13,2.48,6.1))
                part(frame,unit,Vector3(2.07*side,1.21,3),Vector3(2.02,2.54,.09),"ede7da")
                world._solid(at+Vector3(2.07*side,1.18,3),Vector3(2.02,2.48,.13))
                part(frame,unit,Vector3(2.07*side,.19,3.064),Vector3(2.03,.43,.04),"456662")
                part(frame,unit,Vector3(2.07*side,1.41,3.063),Vector3(1.32,.81,.04),"655f52")
                for i in range(5):
                    part(frame,unit,Vector3(2.07*side,1.08+i*.16,3.10),Vector3(1.38,.05,.06),"d6caae")
                for x in [1.052,3.09]:
                    part(frame,shaft,Vector3(x*side,1.21,3.13),Vector3(.086,1.27,.086),"887459")
                for i in range(3):
                    var z := -1.95+i*1.78
                    part(frame,unit,Vector3(1.83*side,.064,z),Vector3(1.98,.14,1.21),"c7ad82")
                    part(frame,unit,Vector3(2.47*side,.176,z),Vector3(.45,.105,.76),"ede7da")
            part(frame,unit,Vector3(0,2.27,3.12),Vector3(2.15,.36,.15),"456662")
            part(frame,unit,Vector3(0,2.12,3.23),Vector3(2.13,.032,.06),"c7ad82")
            if row == 3:
                var sign := Label3D.new()
                sign.text = "MINA   /   %02d" % (col+1)
                sign.font_size = 44
                sign.pixel_size = .0054
                sign.position = at+Vector3(0,2.29,3.212)
                world.add_child(sign)
    flush()

func arafat() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var noise := FastNoiseLite.new()
    noise.frequency = .19
    var points := PackedVector3Array()
    for z in range(33):
        for x in range(49):
            var dx := x-24.0
            var dz := z-16.0
            var r := Vector2(dx/24.0,dz/16.0).length()
            var h := 10.4*pow(maxf(0,1-r),1.2) + (1-smoothstep(.72,1.05,r))*noise.get_noise_2d(x,z)*3.3-.22
            h = lerpf(9.8,h,smoothstep(.06,.18,r))
            points.append(Vector3(dx+.26*sin(z*3+x*5),h,dz+.23*cos(z*5+x*4)))
    for z in range(32):
        for x in range(48):
            var k := x+49*z
            var tint := Color("85614c").lerp(Color("d6b98a"),.47+.22*sin(k*2.7)+.23*noise.get_noise_2d(x,z))
            world._quad(st,points[k],points[k+1],points[k+50],points[k+49],tint)
    st.generate_normals()
    var rock := StandardMaterial3D.new()
    rock.vertex_color_use_as_albedo = true
    rock.roughness = 1
    rock.cull_mode = BaseMaterial3D.CULL_DISABLED
    st.set_material(rock)
    var hill := MeshInstance3D.new()
    hill.name = "Mount Arafat"
    hill.mesh = st.commit()
    hill.position = Vector3(280,0,-24)
    world.add_child(hill)
    hill.create_trimesh_collision()
    for j in range(3):
        var width := 3.2-.68*j
        part(Transform3D.IDENTITY,unit,Vector3(280,9.87+j*.28,-24),Vector3(width,.29,width),"d9d4c4")
    part(Transform3D.IDENTITY,unit,Vector3(280,12.61,-24),Vector3(1.07,4.1,1.07),"eeeae0")
    flush()

# Reusable raised geometric borders. No lettering is simulated.
func rosette(frame: Transform3D, x: float, y: float, z: float, radius: float, tint: String) -> void:
    var origin := frame*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
    for j in range(8):
        var spin := origin*Transform3D(Basis(Vector3.BACK,j*PI/4),Vector3.ZERO)
        part(spin,unit,Vector3(0,radius*.73,0),Vector3(radius*.17,radius*.64,.016),tint)
        part(spin,unit,Vector3(0,radius*.96,0),Vector3(radius*.81,radius*.105,.018),tint)
    part(origin*Transform3D(Basis(Vector3.BACK,PI/4),Vector3.ZERO),unit,Vector3.ZERO,Vector3(radius*.64,radius*.64,.03),tint)

func kiswah() -> void:
    var gold := "e7b652"
    var border := "ab772c"
    var silk := "16161a"
    for side in range(4):
        var frame := Transform3D(Basis(Vector3.UP,side*PI/2),Vector3.ZERO)
        for h in [5.24,5.31,5.72,5.79]:
            part(frame,unit,Vector3(0,h,3.776),Vector3(7.56,.036,.042),gold)
        for i in range(6):
            var x := (i-2.5)*1.24
            part(frame,unit,Vector3(x,5.51,3.766),Vector3(1.02,.29,.036),border)
            part(frame,unit,Vector3(x,5.51,3.788),Vector3(.94,.206,.026),silk)
            for k in range(5):
                var tile := frame*Transform3D(Basis(Vector3.BACK,PI/4),Vector3(x+(k-2)*.173,5.51,3.81))
                part(tile,unit,Vector3.ZERO,Vector3(.097,.097,.022),gold)
            if i<5:
                rosette(frame,x+.62,5.51,3.804,.098,gold)
        for i in range(48):
            var x := (i-23.5)*.156
            for signum_x in [-1,1]:
                var filigree := frame*Transform3D(Basis(Vector3.BACK,.74*signum_x),Vector3(x,5.51,3.833))
                part(filigree,unit,Vector3.ZERO,Vector3(.017,.33,.016),gold)
        part(frame,unit,Vector3(0,7.56,3.65),Vector3(7.5,.14,.21),silk)
        part(frame,unit,Vector3(0,7.54,3.46),Vector3(7,.09,.19),"eadccc")
        for x in [-2.49,-1.25,1.25,2.49]:
            rosette(frame,x,4.81,3.783,.148,border)
        for x in [-3.61,3.61]:
            for y in [1.65,2.38,3.11,3.84,4.57]:
                part(frame*Transform3D(Basis(Vector3.BACK,PI/4),Vector3(x,y,3.77)),unit,Vector3.ZERO,Vector3(.143,.143,.024),gold)
    var door := Transform3D(Basis.IDENTITY,Vector3(-1.74,0,3.78))
    part(door,unit,Vector3(0,3.0,.02),Vector3(2.04,3.92,.082),silk)
    for s in [-1,1]:
        var x: float = .31*s
        part(door,unit,Vector3(x,2.45,.094),Vector3(.61,2.24,.088),border)
        part(door,unit,Vector3(x,2.45,.15),Vector3(.517,2.14,.043),gold)
        for y in [1.73,2.44,3.15]:
            part(door,unit,Vector3(x,y,.18),Vector3(.427,.593,.018),border)
            rosette(door,x,y,.21,.168,gold)
        for dx in [.69,.77,.94]:
            part(door,unit,Vector3(s*dx,3.0,.085),Vector3(.031,3.81,.035),gold)
        for j in range(11):
            var y := 1.33+j*.308
            part(door*Transform3D(Basis(Vector3.BACK,PI/4),Vector3(.852*s,y,.093)),unit,Vector3.ZERO,Vector3(.079,.079,.03),gold)
    for y in [1.14,1.27,3.66,3.75,4.52,4.79,4.89]:
        part(door,unit,Vector3(0,y,.10),Vector3(1.92,.043,.04),gold)
    rosette(door,0,4.123,.111,.31,gold)
    for s in [-1,1]:
        rosette(door,s*.54,4.123,.111,.135,gold)
    # The two folds of the Sitara part over the lower half of the door.
    for sign_x in [-1,1]:
        for row in range(12):
            var y := 1.36+.198*row
            var gap := maxf(.009,(3.29-y)*.218)
            var half := (.68-gap)*.5
            var x: float = sign_x*(gap+half)
            part(door,unit,Vector3(x,y,.256),Vector3(half*2,.203,.044),silk)
            part(door,unit,Vector3(x,y+.083,.287),Vector3(half*2,.018,.014),gold)
            for k in range(3):
                var detail := door*Transform3D(Basis(Vector3.BACK,PI/4),Vector3(x+half*(k-1)*.62,y,.288))
                part(detail,unit,Vector3.ZERO,Vector3(.054,.054,.014),gold)
            part(door,unit,Vector3(sign_x*gap,y,.292),Vector3(.038,.21,.019),gold)
        rosette(door,.411*sign_x,2.92,.32,.201,gold)
    for row in range(4):
        for j in range(4):
            part(door,unit,Vector3((j-1.5)*.5,.38+row*.262,.067),Vector3(.485,.245,.097),"454441")
    part(Transform3D.IDENTITY,unit,Vector3(0,7.505,0),Vector3(6.82,.017,6.82),"cbb596")
    part(Transform3D.IDENTITY,unit,Vector3(4.29,7.625,0),Vector3(1.63,.133,.294),gold)
    for z in [-.15,.15]:
        part(Transform3D.IDENTITY,unit,Vector3(4.29,7.724,z),Vector3(1.63,.176,.039),gold)
    part(Transform3D.IDENTITY,unit,Vector3(5.066,7.486,0),Vector3(.081,.29,.298),border)
    flush()

func forecourt() -> void:
    var gate := Transform3D(Basis.IDENTITY,Vector3(-140,0,0))
    for side in [-1,1]:
        for z in [-12,0,12]:
            part(gate,shaft,Vector3(7.5*side,.17,z),Vector3(2.58,.2,2.58),"ac8760")
            part(gate,shaft,Vector3(7.5*side,.38,z),Vector3(2.71,.064,2.71),"e5c998")
            part(gate,shaft,Vector3(7.5*side,.453,z),Vector3(2.41,.016,2.41),"516134")
            world._solid(gate.origin+Vector3(7.5*side,.22,z),Vector3(2,.5,2))
        for z in [-5.7,6.0]:
            var x: float = side*7.5
            part(gate,unit,Vector3(x,.12,z),Vector3(3.21,.32,6.44),"956844")
            part(gate,unit,Vector3(x,.30,z),Vector3(3.42,.12,6.64),"e6d3ad")
            part(gate,unit,Vector3(x,.379,z),Vector3(3.07,.052,6.28),"337479")
            world._solid(gate.origin+Vector3(x,.2,z),Vector3(3.42,.42,6.64))
            for dz in [-2.98,2.98]:
                for dx in [-1.46,1.46]:
                    var at := Vector3(x+dx,0,z+dz)
                    for h in [.46,1.05,1.5]:
                        part(gate,shaft,at+Vector3.UP*h,Vector3(.33,.047,.33),"805432")
                    part(gate,shaft,at+Vector3.UP*.76,Vector3(.16,.30,.16),"805432")
                    part(gate,shaft,at+Vector3.UP*1.27,Vector3(.226,.205,.226),"ffd58e")
                    part(gate,dome,at+Vector3.UP*1.526,Vector3(.165,.173,.165),"805432")
        for z in [-12.0,0.0,12.0]:
            var x: float = side*4.32
            for i in range(16):
                var center := Vector3(x,.006,z+(i-8)*.72)
                var frame := gate*Transform3D(Basis(Vector3.UP,PI/4),center)
                part(frame,unit,Vector3.ZERO,Vector3(.278,.012,.278),"40716a")
                part(frame,unit,Vector3(0,.009,0),Vector3(.171,.014,.171),"e6d3ad")
    flush()

func stations() -> void:
    # Shelves, folded textiles and a marked mat next to the first learning stops.
    var frame := Transform3D(Basis.IDENTITY,Vector3(-135.12,0,4.76))
    for h in [.18,.52,.86]:
        part(frame,unit,Vector3(0,h,0),Vector3(.82,.08,1.96),"805432")
        for z in [-.48,.48]:
            for j in range(3):
                part(frame,unit,Vector3(0,h+.075+.061*j,z),Vector3(.69,.055,.72),"f3ecde")
                part(frame,unit,Vector3(-.351,h+.075+.061*j,z+.168),Vector3(.014,.054,.049),"bc9453")
    for z in [-.92,.92]:
        for x in [-.34,.34]:
            part(frame,unit,Vector3(x,.46,z),Vector3(.07,.96,.08),"805432")
    world._solid(frame.origin+Vector3.UP*.54,Vector3(.82,1.08,1.96))
    for pos in [Vector3(-142,0,0),Vector3(7,0,16)]:
        var mat := Transform3D(Basis.IDENTITY,pos)
        part(mat,unit,Vector3(0,.01,0),Vector3(1.05,.021,1.8),"1c574e")
        for side in [-1,1]:
            part(mat,unit,Vector3(.453*side,.025,0),Vector3(.028,.01,1.66),"bc9453")
            part(mat,unit,Vector3(0,.026,.81*side),Vector3(.928,.01,.03),"bc9453")
            for j in range(20):
                part(mat,unit,Vector3(j*.05-.475,.013,.933*side),Vector3(.032,.009,.071),"e6d3ad")
    flush()
    # Zamzam dispensers face the approach from the courtyard.
    var stand := Transform3D(Basis(Vector3.UP,PI),Vector3(12,0,22.58))
    part(stand,unit,Vector3(0,.23,0),Vector3(3.4,.51,.86),"d7c3a4")
    for i in range(4):
        var x := (i-1.5)*.8
        part(stand,shaft,Vector3(x,.87,0),Vector3(.58,.385,.58),"d6b985")
        for h in [.51,1.21,1.29]:
            part(stand,shaft,Vector3(x,h,0),Vector3(.63,.034,.63),"a27744")
        part(stand,unit,Vector3(x,.66,.36),Vector3(.07,.084,.2),"eee7da")
        part(stand,unit,Vector3(x,.72,.397),Vector3(.047,.09,.06),"40716a")
    world._solid(Vector3(12,.68,22.58),Vector3(3.4,1.36,.86))
    flush()
    # Recessed basins, with a continuous rim around each marker.
    for j in range(3):
        var basin := Transform3D(Basis.IDENTITY,Vector3(world.JAMARAT_X-12+12*j,0,0))
        part(basin,shaft,Vector3(0,.18,0),Vector3(6.88,.20,4.5),"74665b")
        for i in range(36):
            var edge := basin*Transform3D(Basis.from_scale(Vector3(1.53,1,1)),Vector3.ZERO)*Transform3D(Basis(Vector3.UP,i*TAU/36),Vector3.ZERO)
            part(edge,unit,Vector3(0,.365,2.18),Vector3(.39,.73,.147),"c8bda7")
            part(edge,unit,Vector3(0,.748,2.18),Vector3(.40,.092,.22),"e9dec6")
        for row in range(10):
            part(basin,unit,Vector3(0,.4*row+.38,0),Vector3(4.61,.023,.592),"a49b88")
            for col in range(5):
                part(basin,unit,Vector3(-2.12+col*.91+.39*(row%2),.4*row+.18,0),Vector3(.018,.39,.592),"a49b88")
        part(basin,unit,Vector3(0,4,0),Vector3(4.76,.126,.69),"d0c8b5")
    flush()

func landmarks() -> void:
    # Silver surround at the start corner, facing the radial approach.
    var corner := Transform3D(Basis(Vector3.UP,-PI/4),Vector3(-3.75,.97,3.75))
    var oval := SphereMesh.new()
    oval.radial_segments = 24
    oval.rings = 12
    for ring in [[.53,.71,.18,.0,"c4cad2"],[.421,.59,.154,.052,"72777b"],[.349,.51,.14,.08,"eae7dd"],[.234,.324,.09,.121,"271e20"]]:
        part(corner,oval,Vector3(0,0,ring[3]),Vector3(ring[0],ring[1],ring[2]),ring[4])
    # Low semicircular wall of the Hijr, leaving gaps by both corners.
    for i in range(27):
        var a := (i-13)*.11
        var wall := Transform3D(Basis(Vector3.UP,-a),Vector3.ZERO)
        wall.origin = Vector3(4.68+3.55*cos(a),0,3.55*sin(a))
        part(wall,unit,Vector3(0,.42,0),Vector3(.46,.86,.406),"d9cfba")
        part(wall,unit,Vector3(0,.87,0),Vector3(.54,.075,.42),"f6ebd8")
        if i in [3,13,23]:
            part(wall,shaft,Vector3(0,1.22,0),Vector3(.078,.34,.078),"e7b652")
            part(wall,shaft,Vector3(0,1.73,0),Vector3(.226,.22,.226),"23eb80")
            for h in [1.49,1.97]:
                part(wall,shaft,Vector3(0,h,0),Vector3(.29,.042,.29),"e7b652")
            for j in range(6):
                var bar := wall.rotated_local(Vector3.UP,j*TAU/6)
                part(bar,unit,Vector3(0,1.73,.115),Vector3(.032,.467,.031),"e7b652")
            part(wall,dome,Vector3(0,2.01,0),Vector3(.144,.16,.144),"e7b652")
        if i%2==0:
            world._solid(wall.origin+Vector3.UP*.43,Vector3(.78,.89,.78))
    var maqam := Transform3D(Basis.IDENTITY,Vector3(-1.3,0,7.37))
    part(maqam,shaft,Vector3(0,.139,0),Vector3(1.17,.155,1.17),"d4b776")
    part(maqam,shaft,Vector3(0,.99,0),Vector3(.79,.81,.79),"514230")
    for j in range(32):
        var face := maqam*Transform3D(Basis(Vector3.UP,j*TAU/32),Vector3.ZERO)
        part(face,unit,Vector3(0,1.04,.42),Vector3(.032 if j%4 else .081,1.44,.05),"e7b652")
    for j in range(14):
        part(maqam,shaft,Vector3(0,.375+.104*j,0),Vector3(.9,.011,.9),"ab772c")
    for y in [.34,1.76,1.86]:
        part(maqam,shaft,Vector3(0,y,0),Vector3(1.01,.04,1.01),"e7b652")
    part(maqam,dome,Vector3(0,1.89,0),Vector3(.47,.44,.47),"e7b652")
    world._solid(maqam.origin+Vector3.UP,Vector3(1,2.3,1))
    flush()
    # Coffered ceiling and paired green light strips in the shortened Mas'a.
    var hall := Transform3D(Basis.IDENTITY,Vector3(0,0,34))
    part(hall,unit,Vector3(0,6.08,0),Vector3(39,.25,9.82),"dcd1bb")
    for side in [-1,1]:
        part(hall,unit,Vector3(0,5.81,side*4.62),Vector3(39,.36,.61),"c4b59c")
        for i in range(10):
            var x := -17.55+i*3.9
            part(hall,unit,Vector3(x,5.9,side*2.35),Vector3(3.58,.124,3.91),"957d5a")
            part(hall,unit,Vector3(x,5.824,side*2.35),Vector3(3.45,.077,3.8),"f0e2c6")
            part(hall,shaft,Vector3(x,5.72,side*2.35),Vector3(.62,.088,.62),"ffd58e")
        for i in range(5):
            var x := -16+i*8
            part(hall,shaft,Vector3(x,4.92,side*5.2),Vector3(.47,.78,.47),"e9dfcf")
            for h in [.3,4.22,5.57]:
                part(hall,shaft,Vector3(x,h,side*5.2),Vector3(.73,.097,.73),"bc9959")
        part(hall,unit,Vector3(0,5.69,side*.36),Vector3(8,.12,.17),"23eb80")
        for x in [-4,4]:
            part(hall,unit,Vector3(x,5.54,side*2.39),Vector3(.184,.12,4.48),"23eb80")
    flush()
