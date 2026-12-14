extends SceneTree
# Warcraft 3 style vision and collision: trees block line of sight, sight
# ranges change between day and night, and lane troops do not stack.
const Rules=preload("res://scripts/rules.gd")
const FogGrid=preload("res://scripts/fog.gd")
var failures=0
var count=0

func check(ok,label):
	count+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func cell_center(x,y):
	return Vector2(x*64-14336+32,y*64-12288+32)

func _initialize():
	var fog=FogGrid.new()
	var walk=FileAccess.get_file_as_bytes("res://art/walk.bin")
	check(fog.sight.size()==384*384,"Tree sight map loaded")
	# Find open ground with a solid tree wall to the east and open ground past it.
	var found=null
	for y in range(20,364):
		for x in range(20,360):
			if walk[y*384+x] and fog.sight[y*384+x+3]==1 and fog.sight[y*384+x+4]==1:
				var past=x+5
				while past<x+16 and fog.sight[y*384+past]==1:
					past+=1
				if past<x+16 and fog.sight[y*384+past]==0:
					found=[x,y,past]
					break
		if found!=null:
			break
	check(found!=null,"A forest edge exists to test against")
	if found!=null:
		var eye=cell_center(found[0],found[1])
		fog.begin(0)
		fog.reveal(eye,1800)
		var tree=cell_center(found[0]+3,found[1])
		var behind=cell_center(found[2]+1,found[1])
		check(fog.sample(tree)<100,"The first tree is visible")
		check(fog.sample(behind)>=100,"Ground behind the trees stays hidden")
		check(fog.blocks_sight(tree) and not fog.blocks_sight(eye),"Trees block sight and open ground does not")
	# Open water and fields never block sight.
	var blocked_walkable=0
	for i in walk.size():
		if walk[i] and fog.sight[i]==1:
			blocked_walkable+=1
	check(blocked_walkable==0,"No walkable cell blocks sight")

	# Day and night.
	var g=Rules.new({"seed":9,"rival_enabled":false})
	check(g.hour()>=6.0 and g.hour()<7.0,"Matches start at dawn")
	check(not g.is_night(),"Dawn is daytime")
	var minion={"kind":"minion"}
	var tower={"kind":"tower"}
	check(g.sight_of(minion)==1400 and g.sight_of(tower)==1600 and g.sight_of(g.player_hero())==1800,"Day sight ranges")
	g.elapsed=(18.5-g.dawn)*g.DAY_LENGTH/24.0
	check(g.is_night() and g.sight_of(minion)==800 and g.sight_of(tower)==900 and g.sight_of(g.player_hero())==1800,"Night sight ranges, heroes keep 1800")
	g.elapsed=(30.5-g.dawn)*g.DAY_LENGTH/24.0
	check(not g.is_night(),"The next morning")
	g.release_targets()
	var dim=Rules.new({"seed":9,"hero_sight":1200})
	check(dim.sight_of(dim.player_hero())==1200,"Hero sight can be lowered")
	dim.release_targets()

	# Collision: troops spread out instead of stacking.
	g=Rules.new({"seed":4,"rival_enabled":false})
	g.send_unit(0,0,"minion",420,17,0)
	g.send_unit(0,0,"minion",420,17,0)
	g.send_unit(0,0,"minion",420,17,0)
	var a=g.minions[0]
	var b=g.minions[1]
	var c=g.minions[2]
	b.pos=a.pos
	c.pos=a.pos+Vector2(5,0)
	g.separate()
	g.separate()
	g.separate()
	check(a.pos.distance_to(b.pos)>=50 and a.pos.distance_to(c.pos)>=50 and b.pos.distance_to(c.pos)>=50,"Stacked troops push apart")
	check(g.nav.open_at(a.pos) and g.nav.open_at(b.pos) and g.nav.open_at(c.pos),"Pushed troops stay on open ground")
	var anchor=g.minions[0]
	var walker=g.minions[1]
	anchor.braced=true
	walker.braced=false
	walker.pos=anchor.pos+Vector2(20,0)
	var start=anchor.pos
	g.separate()
	check(anchor.pos.distance_to(start)<walker.pos.distance_to(start+Vector2(20,0)),"An attacking troop holds its spot")
	var h=g.player_hero()
	var spot=h.pos
	walker.pos=h.pos+Vector2(10,0)
	g.separate()
	check(h.pos==spot and walker.pos.distance_to(h.pos)>20,"Heroes are not shoved by troops")
	g.release_targets()

	# A full minute and a half of waves never leaves troops inside each other.
	g=Rules.new({"seed":4})
	for f in 2700:
		g.step(1.0/30)
		g.sounds.clear()
	var close=0
	for m in g.minions:
		for o in g.minions:
			if m.id<o.id and m.delay<=0 and o.delay<=0 and m.pos.distance_to(o.pos)<40:
				close+=1
	check(close==0 and g.minions.size()>10,"Troops never overlap in a real match")
	g.release_targets()

	# Forests are solid: no one-cell crack between trees to walk or see through.
	walk=FileAccess.get_file_as_bytes("res://art/walk.bin")
	var cracks=0
	for y in range(1,383):
		for x in range(1,383):
			if walk[y*384+x]:
				if fog.sight[y*384+x-1]==1 and fog.sight[y*384+x+1]==1:
					cracks+=1
				if fog.sight[(y-1)*384+x]==1 and fog.sight[(y+1)*384+x]==1:
					cracks+=1
	check(cracks==0,"No walkable crack between trees")
	# Two trees touching at the corners block sight diagonally.
	var seal=FogGrid.new()
	seal.sight=PackedByteArray()
	seal.sight.resize(384*384)
	seal.sight[200*384+201]=1
	seal.sight[201*384+200]=1
	seal.begin(0)
	seal.reveal(cell_center(200,200),600)
	check(seal.sample(cell_center(203,203))>=100 and seal.sample(cell_center(197,197))<100,"Corner-to-corner trees seal a diagonal")
	# Every neutral camp is reachable from the Alliance base.
	g=Rules.new({"seed":4,"rival_enabled":false})
	var home=g.nav.snap(g.HOME[0])
	var cut=0
	for row in g.CAMP_SPOTS:
		var camp=Vector2(row[1],row[2])
		if g.nav.open_at(camp) and g.nav.route(home,camp).is_empty():
			cut+=1
	check(cut==0,"Every open camp spot can still be reached")
	# Waves keep marching: no troop stands idle for three seconds.
	var last={}
	var still={}
	var stalled=0
	for f in 30*240:
		g.step(1.0/30)
		g.sounds.clear()
		for m in g.minions:
			if m.delay>0 or not g.living(m):
				continue
			if last.get(m.id,m.pos).distance_to(m.pos)<1.0 and not m.braced:
				still[m.id]=still.get(m.id,0)+1
				if still[m.id]==90:
					stalled+=1
			else:
				still[m.id]=0
			last[m.id]=m.pos
	check(stalled==0,"Lane troops never stall in the lane")
	g.release_targets()

	print(count," sight and collision checks, ",failures," failures")
	quit(failures)
