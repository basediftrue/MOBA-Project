extends Node3D
## Camera and GPU batches. The mesh file contains coloured triangles in world units.
var library = {}
var pool = []
var used = 0
var camera = Camera3D.new()
var substrate = StandardMaterial3D.new()
var bright = StandardMaterial3D.new()
# Hand-painted look for Sky Assist: a soft brushed texture multiplied over the vertex colours.
const PAINTED = ["pose0"]
var painted = StandardMaterial3D.new()
var painted_bright = StandardMaterial3D.new()

# Imported, rigged hero models by hero choice. Heroes not listed here use the baked meshes in arena.bin.
# clips: the model's animation for each game state; hide: props of the model to leave out; scale: model units to world units.
const HERO_MODELS = {
	0: {"scene":"res://art/heroes/mage/Mage.glb","scale":88.0,"hide":["1H_Wand","Spellbook","Spellbook_open"],
		"clips":{"idle":"Idle","walk":"Walking_A","attack":"Spellcast_Shoot","cast":"Spellcast_Raise","death":"Death_A"},
		"loops":["idle","walk"],"rates":{"cast":1.8}},
}
var models = {}
var clip_lengths = {}
var model_used = {}
var shine = DirectionalLight3D.new()

func has_model(choice):
	return HERO_MODELS.has(choice)

func make_model(choice,world):
	var data = HERO_MODELS[choice]
	var figure = load(data.scene).instantiate()
	for name in data.hide:
		var prop = figure.find_child(name,true,false)
		if prop != null:
			prop.visible = false
	var player = figure.find_children("*","AnimationPlayer",true,false)[0]
	for state in data.loops:
		player.get_animation(data.clips[state]).loop_mode = Animation.LOOP_LINEAR
	for mesh in figure.find_children("*","MeshInstance3D",true,false):
		mesh.layers = 2
	world.add_child(figure)
	return {"node":figure,"player":player,"clip":"","since":-1.0}

# Draw an imported hero. state is idle, walk, attack, cast or death; since is how long ago a one-shot state began.
# Seconds a state's animation lasts at its playback rate.
func model_time(choice,state):
	var data = HERO_MODELS[choice]
	var rate = data.rates.get(state,1.0)
	if not clip_lengths.has(data.clips[state]):
		var figure = load(data.scene).instantiate()
		var player = figure.find_children("*","AnimationPlayer",true,false)[0]
		for key in data.clips:
			clip_lengths[data.clips[key]] = player.get_animation(data.clips[key]).length
		figure.free()
	return clip_lengths[data.clips[state]]/rate

func place_model(id,choice,p,yaw,lift,state,since):
	if not models.has(id):
		models[id] = make_model(choice,self)
	var m = models[id]
	var data = HERO_MODELS[choice]
	model_used[id] = true
	m.node.visible = true
	m.node.transform = Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*data.scale),Vector3(p.x,1.7+lift,p.y))
	var clip = data.clips[state]
	var player = m.player
	if clip != m.clip or (since >= 0 and since < m.since):
		player.play(clip,0.15 if m.clip != "" else 0.0)
		if since > 0:
			player.seek(since*data.rates.get(state,1.0),true)
		m.clip = clip
	player.speed_scale = data.rates.get(state,1.0)
	m.since = since

func brushwork(size):
	# Original procedural texture: layered value noise, diagonal brush strokes and a faint cloth weave.
	var noise = FastNoiseLite.new()
	noise.seed = 1907
	noise.frequency = 0.09
	noise.fractal_octaves = 3
	var strokes = FastNoiseLite.new()
	strokes.seed = 77
	strokes.frequency = 0.05
	var image = Image.create(size,size,false,Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			var blot = noise.get_noise_2d(x,y)
			var brush = strokes.get_noise_2d(x*0.35+y*0.9,y*0.35-x*0.9)
			var weave = 0.025*sin(x*1.9)*sin(y*1.9)
			var v = 0.93+0.11*blot+0.07*brush+weave
			image.set_pixel(x,y,Color(v*1.02,v,v*0.97))
	return ImageTexture.create_from_image(image)

func _ready():
	for material in [substrate,bright]:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	bright.albedo_color = Color(1.5,1.32,1.32)
	var texture = brushwork(64)
	for material in [painted,painted_bright]:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.albedo_texture = texture
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE/26.0
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	painted.albedo_color = Color(1.04,1.04,1.04)
	painted_bright.albedo_color = Color(1.56,1.37,1.37)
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
	# Imported models are lit; the baked map meshes are unshaded and ignore the light.
	shine.light_cull_mask = 2
	shine.rotation = Vector3(-0.9,0.6,0)
	shine.light_energy = 1.1
	add_child(shine)
	var air = Environment.new()
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.72,0.74,0.82)
	air.ambient_light_energy = 0.75
	camera.environment = air
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.near = 0.2
	camera.far = 8000
	add_child(camera)
	camera.current = true
	begin_frame(Vector2(-7360,16),0.54)

func begin_frame(center,zoom):
	used = 0
	model_used = {}
	var target = Vector3(center.x,0,center.y+90.0/(zoom*0.8))
	camera.size = 1440.0/zoom
	camera.transform = Transform3D(Basis(Vector3(1,0,0),Vector3(0,0.6,-0.8),Vector3(0,0.8,0.6)),target+Vector3(0,2800,2100))

func place(key,p,yaw,size,lift,flash,pitch=0.0,roll=0.0):
	if used==pool.size():
		var actor = MeshInstance3D.new()
		add_child(actor)
		pool.append(actor)
	var actor = pool[used]
	used+=1
	actor.visible = true
	actor.mesh = library[key]
	if key in PAINTED or key.begins_with("sky_"):
		actor.material_override = painted_bright if flash else painted
	else:
		actor.material_override = bright if flash else substrate
	actor.transform = Transform3D((Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,roll)).scaled(Vector3.ONE*size),Vector3(p.x,1.7+lift,p.y))

# Place a mesh with a full rotation, given as a 3 x 3 matrix stored row by row.
func place_basis(key,p,m,size,lift,flash):
	place(key,p,0.0,size,lift,flash)
	var actor = pool[used-1]
	var turn = Basis(Vector3(m[0],m[3],m[6]),Vector3(m[1],m[4],m[7]),Vector3(m[2],m[5],m[8]))
	actor.transform = Transform3D(turn.scaled(Vector3.ONE*size),Vector3(p.x,1.7+lift,p.y))

func finish_frame():
	for i in range(used,pool.size()):
		pool[i].visible = false
	for id in models:
		if not model_used.has(id):
			models[id].node.visible = false

# Dedicated close-up camera. Shares mesh resources, isolates the portrait's world.
var bust
var closeup
var figures=[]
var busts={}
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
		closeup.environment=camera.environment
		var lamp=DirectionalLight3D.new()
		lamp.light_cull_mask=2
		lamp.rotation=Vector3(-0.5,0.5,0)
		bust.add_child(lamp)
		for i in 3:
			var actor=MeshInstance3D.new()
			actor.material_override=substrate
			bust.add_child(actor)
			figures.append(actor)
	closeup.size=width
	closeup.position=Vector3(0,aim,1000)
	# An imported hero plays its idle in the portrait, at the same size as the baked figures.
	var choice=int(key.right(1)) if key.begins_with("hero") else -1
	for c in busts:
		busts[c].node.visible=c==choice
	if has_model(choice):
		if not busts.has(choice):
			busts[choice]=make_model(choice,bust)
			busts[choice].player.play(HERO_MODELS[choice].clips.idle)
		busts[choice].node.transform=Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*HERO_MODELS[choice].scale/2.18),Vector3.ZERO)
		for actor in figures:
			actor.visible=false
		return bust.get_texture()
	# A hero with a baked rest pose (pose0 and so on) is drawn whole.
	var whole=key.begins_with("hero") and library.has("pose"+key.right(1))
	for i in 3:
		var actor=figures[i]
		actor.visible=i==0 or (key.begins_with("hero") and not whole)
		if actor.visible:
			var id=key if i==0 else "arm"+key.right(1)+("-1" if i==1 else "1")
			if whole:
				id="pose"+key.right(1)
			actor.mesh=library[id]
			actor.material_override=painted if id in PAINTED else substrate
			actor.transform=Transform3D(Basis(Vector3.UP,angle),Vector3(0,0 if i==0 else 46,0))
	return bust.get_texture()
