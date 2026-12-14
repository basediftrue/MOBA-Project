extends RefCounted
## Terrain cells are 64 world units, each covering four 32-unit source samples.
const ORIGIN = Vector2(-14336,-12288)
const SIZE = 384
var cells = FileAccess.get_file_as_bytes("res://art/walk.bin")
var grid = AStarGrid2D.new()

func _init():
	grid.region = Rect2i(0,0,SIZE,SIZE)
	grid.cell_size = Vector2(64,64)
	grid.offset = ORIGIN+Vector2(32,32)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for i in range(cells.size()):
		if not cells[i]:
			grid.set_point_solid(Vector2i(i%SIZE,floori(float(i)/SIZE)))

func cell(p):
	return Vector2i(((p-ORIGIN)/64.0).floor())

func open_at(p):
	var v=cell(p)
	return v.x>=0 and v.x<SIZE and v.y>=0 and v.y<SIZE and cells[v.y*SIZE+v.x]>0

func snap(p):
	if open_at(p):
		return p
	var v=cell(p.clamp(Vector2(-12288,-9856),Vector2(9472,9856)))
	for r in range(0,220):
		for i in range(-r,r+1):
			for d in [Vector2i(i,-r),Vector2i(i,r),Vector2i(r,i),Vector2i(-r,i)]:
				var n=v+d
				if grid.is_in_boundsv(n) and not grid.is_point_solid(n):
					return grid.get_point_position(n)
	return Vector2.ZERO

func route(p,dest):
	var end = snap(dest)
	var nodes = grid.get_point_path(cell(snap(p)),cell(end))
	var result = []
	for i in range(1,nodes.size()-1):
		if nodes[i]-nodes[i-1]!=nodes[i+1]-nodes[i]:
			result.append(nodes[i])
	result.append(end)
	return result
