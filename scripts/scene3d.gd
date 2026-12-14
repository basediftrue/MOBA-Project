extends Node3D
## Camera and GPU batches. The mesh file contains coloured triangles in world units.
var library = {}
var pool = []
var used = 0
var camera = Camera3D.new()
var substrate = StandardMaterial3D.new()
var bright = StandardMaterial3D.new()

func _ready():
	for material in [substrate,bright]:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	bright.albedo_color = Color(1.5,1.32,1.32)
	var file = FileAccess.open("res://art/arena.bin",FileAccess.READ)
	for part in file.get_32():
		var key = file.get_buffer(24).get_string_from_ascii().strip_edges()
		var count = file.get_32()
		var data = file.get_buffer(count*40)
		var vertices = PackedVector3Array()
		var shades = PackedColorArray()
		vertices.resize(count*3)
		shades.resize(count*3)
		for i in count:
			var off = i*40
			var tint = Color8(data[off+36],data[off+37],data[off+38])
			for v in 3:
				var index = off+v*12
				vertices[3*i+v] = Vector3(data.decode_float(index),data.decode_float(index+4),data.decode_float(index+8))
				shades[3*i+v] = tint
		var arrays = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = shades
		var geometry = ArrayMesh.new()
		geometry.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		library[key] = geometry
		if key.begins_with("land_"):
			var tile = MeshInstance3D.new()
			tile.mesh = geometry
			tile.material_override = substrate
			add_child(tile)
	file.close()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.near = 0.2
	camera.far = 8000
	add_child(camera)
	camera.current = true
	begin_frame(Vector2(-7360,16),0.54)

func begin_frame(center,zoom):
	used = 0
	var target = Vector3(center.x,0,center.y+90.0/(zoom*0.8))
	camera.size = 1440.0/zoom
	camera.transform = Transform3D(Basis(Vector3(1,0,0),Vector3(0,0.6,-0.8),Vector3(0,0.8,0.6)),target+Vector3(0,2800,2100))

func place(key,p,yaw,size,lift,flash,pitch=0.0):
	if used==pool.size():
		var actor = MeshInstance3D.new()
		add_child(actor)
		pool.append(actor)
	var actor = pool[used]
	used+=1
	actor.visible = true
	actor.mesh = library[key]
	actor.material_override = bright if flash else substrate
	actor.transform = Transform3D((Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)).scaled(Vector3.ONE*size),Vector3(p.x,1.7+lift,p.y))

func finish_frame():
	for i in range(used,pool.size()):
		pool[i].visible = false

# Dedicated close-up camera. Shares mesh resources, isolates the portrait's world.
var bust
var closeup
var figures=[]
func portrait(key,angle,aim,width):
	if bust==null:
		bust=SubViewport.new()
		bust.size=Vector2i(324,264)
		bust.own_world_3d=true
		bust.transparent_bg=true
		bust.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		add_child(bust)
		closeup=Camera3D.new()
		closeup.projection=Camera3D.PROJECTION_ORTHOGONAL
		closeup.keep_aspect=Camera3D.KEEP_WIDTH
		closeup.far=3000
		bust.add_child(closeup)
		closeup.current=true
		for i in 3:
			var actor=MeshInstance3D.new()
			actor.material_override=substrate
			bust.add_child(actor)
			figures.append(actor)
	closeup.size=width
	closeup.position=Vector3(0,aim,1000)
	for i in 3:
		var actor=figures[i]
		actor.visible=i==0 or key.begins_with("hero")
		if actor.visible:
			var id=key if i==0 else "arm"+key.right(1)+("-1" if i==1 else "1")
			actor.mesh=library[id]
			actor.transform=Transform3D(Basis(Vector3.UP,angle),Vector3(0,0 if i==0 else 46,0))
	return bust.get_texture()
