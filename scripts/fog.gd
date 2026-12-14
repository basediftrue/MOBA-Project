extends RefCounted
## Align with the 64-unit terrain grid. Retain explored ground, never live enemy data.
## Trees from art/sight.bin block line of sight. tools/web/fog.js must match.
const N = 384
var memory = PackedByteArray()
var mask = PackedByteArray()
var changed = true
var tex
var brushes = {}
var static_count=-1
var base=PackedByteArray()
var sight=FileAccess.get_file_as_bytes("res://art/sight.bin")
var seen=PackedByteArray()

func _init():
	memory.resize(N*N*4)
	var bg = Color8(4,10,25,221)
	var img = Image.create(N,N,false,Image.FORMAT_RGBA8)
	img.fill(bg)
	memory = img.get_data()
	# Forests are known ground: they show dimmed under fog from the start
	# instead of black, as on the original map.
	if sight.size()==N*N:
		for i in N*N:
			if sight[i]==1:
				memory[i*4+3]=139
	mask = memory.duplicate()

func begin(count:int):
	changed = true
	if count==static_count:
		mask=base.duplicate()
		return false
	static_count=count
	mask=memory.duplicate()
	base=PackedByteArray()
	return true

func freeze():
	base=mask.duplicate()

# Each brush lists the cells around a viewer, nearest first. Every cell names a
# parent: the next cell back toward the viewer on a straight line. A cell is in
# sight only if its parent is in sight and is not a tree, so trees cast shadows
# the way they do in Warcraft 3. The viewer's own cell never blocks. Sight
# reaches two trees deep so the forest edge shows, but never out the far side.
# seen: 0 hidden, 1 open, 2 first tree, 3 second tree (blocks).
func brush_for(radius:int) -> PackedInt32Array:
	if brushes.has(radius):
		return brushes[radius]
	var extent = ceili((radius+210)/64.0)
	var cells = []
	for dy in range(-extent,extent+1):
		for dx in range(-extent,extent+1):
			var t=clampf((sqrt(dx*dx+dy*dy)*64-radius+210)/420.0,0,1)
			if t<1:
				cells.append([maxi(absi(dx),absi(dy)),dx*dx+dy*dy,dx,dy,roundi(221*t*t*(3-2*t))])
	cells.sort_custom(func(a,b): return a[0]<b[0] or (a[0]==b[0] and (a[1]<b[1] or (a[1]==b[1] and (a[3]<b[3] or (a[3]==b[3] and a[2]<b[2]))))))
	var index = {}
	for k in cells.size():
		index[Vector2i(cells[k][2],cells[k][3])]=k
	var data = PackedInt32Array()
	for c in cells:
		var d:int=c[0]
		var parent=-1
		if d>0:
			parent=index[Vector2i(roundi(c[2]*(d-1)/float(d)),roundi(c[3]*(d-1)/float(d)))]
		data.append_array([c[2],c[3],c[4],parent])
	brushes[radius]=data
	return data

func reveal(p:Vector2, radius:int):
	var x = floori((p.x+14336)/64)
	var y = floori((p.y+12288)/64)
	var data = brush_for(radius)
	var n:int = data.size()/4
	if seen.size()<n:
		seen.resize(n)
	var cached=not base.is_empty()
	for k in n:
		var o:int=k*4
		var par:int=data[o+3]
		var ps:int=seen[par] if par>=0 else 1
		if ps==0 or ps==3:
			seen[k]=0
			continue
		var xx:int=x+data[o]
		var yy:int=y+data[o+1]
		if xx<0 or xx>=N or yy<0 or yy>=N:
			seen[k]=0
			continue
		var cell:int=yy*N+xx
		# A diagonal step between two trees that touch at the corners is sealed.
		if par>=0 and sight.size()==N*N:
			var px:int=data[par*4]
			var py:int=data[par*4+1]
			if px!=data[o] and py!=data[o+1] and sight[(y+py)*N+xx]==1 and sight[yy*N+x+px]==1:
				seen[k]=0
				continue
		if par>=0 and sight.size()==N*N and sight[cell]==1:
			seen[k]=3 if ps==2 else 2
		elif ps==2:
			seen[k]=0
			continue
		else:
			seen[k]=1
		var i:int=cell*4+3
		var v:int=data[o+2]
		if v<mask[i]:
			mask[i]=v
		if v<100 and memory[i]>139:
			memory[i]=139
			if cached and base[i]>139:
				base[i]=139

func blocks_sight(p:Vector2):
	var x=floori((p.x+14336)/64)
	var y=floori((p.y+12288)/64)
	return x>=0 and y>=0 and x<N and y<N and sight.size()==N*N and sight[y*N+x]==1

func sample(p:Vector2):
	var x=floori((p.x+14336)/64)
	var y=floori((p.y+12288)/64)
	if x<0 or y<0 or x>=N or y>=N:
		return 221
	return mask[(y*N+x)*4+3]

func texture():
	if changed:
		var img=Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,mask)
		if tex==null:
			tex=ImageTexture.create_from_image(img)
		else:
			tex.update(img)
		changed=false
	return tex
