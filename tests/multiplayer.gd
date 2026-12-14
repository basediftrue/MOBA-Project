extends SceneTree
# Groundwork for online play: unit ids, team rosters, player orders and
# repeatable matches. No networking is tested here because none exists yet.
const Rules=preload("res://scripts/rules.gd")
var failures=0
var count=0

func check(ok,label):
	count+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func all_units(g):
	return g.heroes+g.minions+g.camps+g.towers+g.cores+g.stores

func unique_ids(g):
	var seen={}
	for u in all_units(g):
		if u.id<=0 or seen.has(u.id):
			return false
		seen[u.id]=true
	return true

func snapshot(g):
	var text=""
	for h in g.heroes:
		text+="%d %.2f %.2f %.1f %d %d %d;" % [h.id,h.pos.x,h.pos.y,h.hp,h.gold,h.tier,h.clears]
	text+="%.1f %.1f %d %d" % [g.cores[0].hp,g.cores[1].hp,g.minions.size(),g.drops.size()]
	return text

# Plays a seeded match with the same orders at the same moments.
func scripted(seed,size,bots=true):
	var g=Rules.new({"seed":seed,"team_size":size,"bots":bots})
	var foe=g.team_heroes(1)[size-1]
	for f in 1500:
		if f==40:
			g.order("move",{"to":Vector2(-3000,-1500)})
			g.order("move",{"to":Vector2(2500,800),"attack":true},foe)
		if f==300:
			g.order("stop",{"hold":true})
		if f==320:
			g.order("move",{"to":Vector2(-1200,600),"attack":true})
		g.step(0.05)
		g.sounds.clear()
	var result=snapshot(g)
	g.release_targets()
	return result

func _initialize():
	# The default match is still one player against one rival.
	var g=Rules.new({"seed":12})
	check(g.heroes.size()==2 and g.team_size==1,"Default match is 1v1")
	check(g.player_hero()==g.heroes[0] and g.is_player(g.heroes[0]) and not g.is_player(g.heroes[1]),"Player hero found by id")
	check(not g.heroes[0].bot and g.heroes[1].bot and g.heroes[1].title=="Chieftain","Horde seat is a bot")
	check(unique_ids(g),"Every unit has its own id")
	check(g.find_unit(g.heroes[1].id)==g.heroes[1] and g.find_unit(g.towers[3].id)==g.towers[3] and g.find_unit(0)==null,"Units are found by id")
	var d=g.ground_item(g.heroes[0].pos,g.ID.I007)
	check(d.id>0 and g.find_drop(d.id)==d,"Ground items have ids")
	g.release_targets()

	# Five heroes a side. Seat 0 of team 0 is the player and the rest are bots.
	g=Rules.new({"seed":5,"team_size":5})
	check(g.team_heroes(0)[4].choice==0 and g.team_heroes(1)[2].choice==5,"Bots play their side's hero")
	var kits=true
	for h in g.heroes:
		if g.ID.I01D not in h.slots or g.ID.stel not in h.slots:
			kits=false
	check(kits,"Every hero starts with a Medallion of Courage and a Staff of Teleportation")
	check(g.heroes.size()==10 and g.team_heroes(0).size()==5 and g.team_heroes(1).size()==5,"Ten heroes in a 5v5")
	var humans=0
	for h in g.heroes:
		if not h.bot:
			humans+=1
		if not g.nav.open_at(h.pos):
			failures+=1
			print("FAIL hero starts on blocked ground")
	check(humans==1 and g.is_player(g.team_heroes(0)[0]),"One human seat")
	check(g.enemy_heroes(0).size()==5 and g.enemy_heroes(1).size()==5,"Enemy rosters")
	check(unique_ids(g),"Unique ids in a 5v5")
	var starts=[]
	for h in g.heroes:
		starts.append(h.pos)
	var travelled=[]
	for h in g.heroes:
		travelled.append(0.0)
	for f in 3000:
		g.step(0.05)
		g.sounds.clear()
		for i in g.heroes.size():
			travelled[i]=maxf(travelled[i],g.heroes[i].pos.distance_to(starts[i]))
	var moved=[0,0]
	for i in g.heroes.size():
		var h=g.heroes[i]
		if h.bot and travelled[i]>2000:
			moved[h.team]+=1
		if g.living(h) and not g.nav.open_at(h.pos):
			failures+=1
			print("FAIL hero on blocked ground")
	check(moved[0]==4 and moved[1]==5,"Bots on both teams take part")
	check(g.minions.size()>0 and g.elapsed>=149,"A 5v5 match runs for two and a half minutes")
	check(unique_ids(g),"Ids stay unique as troops spawn and die")
	g.release_targets()

	var cap=Rules.new({"seed":5,"team_size":9})
	check(cap.heroes.size()==10,"Team size is capped at five")
	cap.release_targets()

	# Human seats only: the setup early online matches will use.
	g=Rules.new({"seed":3,"team_size":5,"bots":false})
	var bots_left=0
	for h in g.heroes:
		if h.bot:
			bots_left+=1
	check(bots_left==0 and g.heroes.size()==10,"A 5v5 with no bots")
	var sides=true
	for h in g.heroes:
		if h.choice!=g.TEAM_HEROES[h.team]:
			sides=false
	check(sides and g.TEAM_HEROES==[0,5],"Alliance plays Sky Assist and Horde plays Chieftain")
	check(g.team_heroes(1)[0].title=="Chieftain" and g.TEAM_NAMES[1]=="Horde","Horde names")
	check(g.is_player(g.heroes[0]) and not g.is_player(g.team_heroes(1)[0]),"Only one seat is this computer")
	var still=[]
	for h in g.heroes:
		still.append(h.pos)
	for f in 200:
		g.step(0.05)
	var idle=true
	for i in g.heroes.size():
		if g.heroes[i].pos.distance_to(still[i])>1:
			idle=false
	check(idle,"Human heroes wait for orders")
	var rival=g.team_heroes(1)[1]
	check(g.order("learn",{"skill":0},rival) and rival.ranks[0]==1,"An enemy human learns a skill by order")
	check(g.order("move",{"to":Vector2(3000,0)},rival) and rival.goal==Vector2(3000,0),"An enemy human moves by order")
	for f in 60:
		g.step(0.05)
	check(rival.pos.distance_to(still[6])>200,"Ordered enemy hero walks")
	g.release_targets()

	# Orders are plain data that name units by id.
	g=Rules.new({"seed":7,"rival_enabled":false})
	var me=g.player_hero()
	var tower=g.towers[0]
	for t in g.towers:
		if t.team==1:
			tower=t
			break
	check(g.order("move",{"to":tower.pos,"target":tower.id}),"Attack order applied")
	var last=g.orders[g.orders.size()-1]
	check(last.kind=="move" and last.hero==me.id and last.target==tower.id,"Order is recorded with ids")
	check(me.focus==tower and me.chase,"Order targets the unit by id")
	g.order("stop",{"hold":true})
	check(me.hold and me.focus==null,"Hold order")
	g.order("stop",{"hold":false})
	check(not me.hold and me.attack>=0.3,"Stop order")
	check(not g.apply_order({"kind":"move","hero":99999,"to":Vector2.ZERO}),"Unknown hero is refused")
	check(not g.order("dance",{}),"Unknown order is refused")
	check(not g.order("cast",{"skill":1}),"Passive skills cannot be cast by order")
	me.pos=g.nav.snap(Vector2(-1000,0))
	var far=null
	for s in g.stores:
		if s.team==0 and g.distance(me,s)>1200:
			far=s
	if far!=null:
		var gold=me.gold
		check(not g.order("buy",{"item":g.STOCK[far.vendor][0],"shop":far.id}) and me.gold==gold,"A distant shop refuses a buy order")
	var ally=Rules.new({"seed":7,"team_size":3,"rival_enabled":false})
	var seat=ally.team_heroes(0)[2]
	ally.order("move",{"to":Vector2(-5000,900)},seat)
	check(seat.goal==Vector2(-5000,900),"Any seat can be given orders")
	ally.release_targets()
	g.release_targets()

	# Timing from the original map: ranged attacks fly at 900 units a second
	# and the staff recharges in 15 seconds.
	g=Rules.new({"seed":2,"rival_enabled":false})
	me=g.player_hero()
	var mark=g.towers[0]
	for t in g.towers:
		if t.team==1:
			mark=t
	# Unit settings must replace the defaults. A Godot merge() keeps old
	# values unless told to overwrite, which once left heroes with 0 range.
	check(me.reach==550 and g.team_heroes(1)[0].reach==150 and g.cores[0].reach==830,"Attack ranges come from the data")
	check(mark.armor>0 and mark.bounty>0 and g.camps[0].bounty>0 and g.heroes[0].bounty==2350,"Armor and bounties come from the data")
	var hp=mark.hp
	g.auto_attack(me,mark)
	var shot=g.missiles[g.missiles.size()-1]
	check(shot.source.id==me.id and mark.hp==hp and is_equal_approx(shot.time,g.distance(me,mark)/900.0),"Sky Assist fires a missile at 900 speed")
	var flight=0.0
	while shot.time>0 and flight<30:
		g.step(0.05)
		flight+=0.05
	check(mark.hp<hp,"The missile lands and deals damage")
	check(g.TELEPORT_CD==15.0,"Staff of Teleportation recharges in 15 seconds")
	g.release_targets()

	# Same seed and same orders give the same match. Online play and replays
	# both depend on this.
	check(scripted(31,1)==scripted(31,1),"Seeded 1v1 repeats exactly")
	check(scripted(31,5)==scripted(31,5),"Seeded 5v5 bot match repeats exactly")
	check(scripted(31,5,false)==scripted(31,5,false),"Seeded 5v5 human match repeats exactly")

	print(count," multiplayer groundwork checks, ",failures," failures")
	quit(failures)
