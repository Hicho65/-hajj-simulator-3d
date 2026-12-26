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
    noise.frequency = 0.046
    for i in range(96):
        var a := TAU*i/96.0
        var b := TAU*(i+1)/96.0
        var p := Vector3(cos(a),0,sin(a))
        var q := Vector3(cos(b),0,sin(b))
        var h := Vector3.UP*(13+noise.get_noise_2d(p.x*62+center,p.z*62)*15)
        var j := Vector3.UP*(13+noise.get_noise_2d(q.x*62+center,q.z*62)*15)
        var shade := Color("987059").lerp(Color("c79c76"),0.5+0.4*sin(i*1.77))
        world._quad(terrain,p*50-Vector3.UP*4,q*50-Vector3.UP*4,q*64+j,p*64+h,shade)
    terrain.generate_normals()
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    terrain.set_material(mat)
    var node := MeshInstance3D.new()
    node.mesh = terrain.commit()
    node.position.x = center
    world.add_child(node)
