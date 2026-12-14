extends RefCounted
## Align with the 64-unit terrain grid. Retain explored ground, never live enemy data.
const N = 384
var memory = PackedByteArray()
var mask = PackedByteArray()
var changed = true
var tex
var brushes = {}
var static_count=-1
var base=PackedByteArray()

func _init():
	memory.resize(N*N*4)
	var bg = Color8(4,10,25,221)
	var img = Image.create(N,N,false,Image.FORMAT_RGBA8)
	img.fill(bg)
	memory = img.get_data()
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

func reveal(p:Vector2, radius:int):
	var x = floori((p.x+14336)/64)
	var y = floori((p.y+12288)/64)
	if not brushes.has(radius):
		var rows = []
		var extent = ceili((radius+210)/64.0)
		for dy in range(-extent,extent+1):
			var row=PackedInt32Array()
			for dx in range(-extent,extent+1):
				var t=clampf((sqrt(dx*dx+dy*dy)*64-radius+210)/420.0,0,1)
				if t<1:
					row.append(dx)
					row.append(roundi(221*t*t*(3-2*t)))
			rows.append(row)
		brushes[radius]=rows
	var brush:Array = brushes[radius]
	var cached=not base.is_empty()
	var yy = y-floori(brush.size()*0.5)
	for raw in brush:
		var row:PackedInt32Array=raw
		if yy>=0 and yy<N:
			var offset = (yy*N+x)*4+3
			for k in range(0,row.size(),2):
				var xx:int=row[k]+x
				if xx<0 or xx>=N:
					continue
				var i:int=offset+4*row[k]
				var v:int=row[k+1]
				if v<mask[i]:
					mask[i]=v
				if v<100 and memory[i]>139:
					memory[i]=139
					if cached and base[i]>139:
						base[i]=139
		yy+=1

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
