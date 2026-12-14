extends SceneTree
const Rules=preload("res://scripts/rules.gd")
var count=0
var failures=0
func check(ok,desc):
	count+=1
	if not ok:
		failures+=1
		push_error(desc)
func _initialize():
	var g=Rules.new({"start_items":[],"rival_enabled":false,"seed":71})
	var h=g.heroes[0]
	var camp
	for c in g.camps:
		if c.code=="nogr" and not g.visible_unit(c):
			camp=c
			break
	check(camp!=null,"Unscouted Ogre")
	var loot=g.ground_item(camp.pos,g.ID.I007)
	check(g.fog.sample(camp.pos)>180 and g.item_at(loot.pos,0.54)==null,"Hidden loot")
	check(g.inspect_at(camp.pos,0.54)==null and g.pick_target(camp.pos)==null,"No enemy intel through fog")
	g.spawn_wave()
	var ally=g.minions[0]
	var original=ally.pos
	ally.pos=camp.pos+Vector2(0,490)
	g.update_sight()
	check(g.lit(camp.pos) and g.inspect_at(camp.pos,0.54)==camp and g.item_at(loot.pos,0.54)==loot,"Share vision")
	g.select(camp.pos,0.54)
	ally.pos=original
	g.update_sight()
	check(g.fog.sample(camp.pos)==139 and g.inspected==null and not g.lit(camp.pos),"Dim explored terrain without live intel")
	g.learn(h,0)
	h.pos=camp.pos+Vector2(0,1140)
	g.update_sight()
	check(g.begin_cast(0),"Learned unit spell")
	var mana=h.mana
	check(not g.choose_target(ally.pos,ally) and g.pending==0 and h.mana==mana,"No mana on invalid target")
	check(g.choose_target(camp.pos,camp) and h.queued==0 and h.mana==mana,"Move into cast range first")
	g.halt(h)
	check(h.queued==-1 and h.mana==mana,"Stop queued spell")
	h.pos=camp.pos+Vector2(0,425)
	g.update_sight()
	var hp=camp.hp
	g.begin_cast(0)
	g.choose_target(camp.pos,camp)
	check(h.burst>0 and camp.hp<hp and h.mana==mana-50,"Apply only on selection")
	h.mana=10
	h.burst=0
	check(not g.begin_cast(0) and g.pending<0,"Mana gate")
	check(not g.begin_cast(2),"Unlearned utility is inert")
	g.put(h,g.ID.stel)
	g.inventory(0,false)
	check(not g.choose_target(camp.pos,camp),"No hostile teleport")
	check(not g.choose_target(h.pos,h),"No teleport to self")
	check(g.choose_target(ally.pos,ally),"Teleport to allied wave")
	var start=h.pos
	ally.hp=0
	g.hero_step(h,0.1)
	check(h.pos==start and h.channel==0 and h.tele_cd==0,"Losing target cancels")
	var tower=g.defenses[0][2]
	g.inventory(0,false)
	g.choose_target(tower.pos,tower)
	g.inventory(0,true)
	g.hero_step(h,0.1)
	check(h.channel==0 and h.pos==start,"Losing staff cancels")
	g.release_targets()
	# A wave duels at the lane edge then leaves its route and destroys a tower.
	g=Rules.new({"start_items":[],"rival_enabled":false,"seed":5})
	g.spawn_wave()
	var attacker=g.minions[0]
	var foe=g.minions[14]
	var post=g.defenses[1][1]
	g.minions=[attacker,foe]
	g.defenses[1]=[post]
	post.pos=Vector2(-7000,0)
	post.hp=300
	attacker.pos=Vector2(-7700,0)
	attacker.power=1000
	attacker.interval=0.3
	foe.pos=attacker.pos+Vector2(70,0)
	foe.hp=1
	g.wave_step(0.04)
	check(foe.hp==0 and post.hp==300,"Finish the wave before the tower")
	var valid=true
	for i in 120:
		attacker.attack=maxf(0,attacker.attack-0.04)
		g.wave_step(0.04)
		valid=valid and g.nav.open_at(attacker.pos)
		if post.hp==0:
			break
	check(post.hp==0 and valid,"Reach and damage a tower away from the route")
	g.release_targets()
	for id in 6:
		g=Rules.new({"selected":id,"rival_enabled":false,"start_items":[]})
		h=g.heroes[0]
		check(g.skill_key(h,3)=="V" and g.ROWS[id].size()==4,"Ultimate slot")
		for skill in [0,1,2,3]:
			check(not g.begin_cast(skill),"Invisible before learning")
		h.tier=10
		h.points=5
		h.mana=5000
		for i in 4:
			g.learn(h,i)
		g.spawn_wave()
		var unit=g.enemy_minions(0)[0]
		check(unit.team==1 and unit.delay==0,"Use a spawned enemy after wave upgrades")
		unit.pos=h.pos+Vector2(200,0)
		unit.hp=100000
		g.update_sight()
		for skill in [0,2,3]:
			if g.passive(h,skill):
				check(not g.begin_cast(skill),"Passive cannot be activated")
				continue
			var ok=g.begin_cast(skill)
			if g.pending>=0:
				ok=g.choose_target(unit.pos,unit)
			check(ok and g.cooldown(h,skill)>0,"Hero "+str(id)+" slot "+str(skill))
		g.release_targets()
	print(count," fog, staff, siege and hero checks, ",failures," failures")
	quit(failures)
