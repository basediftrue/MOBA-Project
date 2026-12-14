extends SceneTree
const Rules=preload("res://scripts/rules.gd")
var failures=0
var checks=0
func check(value,desc):
	checks+=1
	if not value:
		failures+=1
		push_error(desc)

func _initialize():
	var g=Rules.new({"seed":51,"rival_enabled":false,"start_items":[]})
	var h=g.heroes[0]
	check(h.hp==550 and h.mana==451 and h.power==60 and h.speed==378 and h.gold==3000,"Brass Deacon")
	check(g.camps.size()==137 and g.towers.size()==114 and g.stores.size()==12,"Source counts")
	var reachable=0
	for creep in g.camps:
		if creep.accessible:
			reachable+=1
			check(g.nav.open_at(creep.pos) and g.nav.route(h.pos,creep.pos).size()>0,"Route "+creep.title)
	check(reachable==106,"Reachable")
	for table in [0,1,2,3,7,8]:
		var positive=0
		for k in range(1,101):
			if g.roll_drop(table,k)>=0:
				positive+=1
		check(positive==[42,59,80,100,0,0,0,68,52][table],"Drop table "+str(table))
	check(not g.learn(h,3) and h.points==1,"No early ultimate")
	check(g.learn(h,1) and h.speed==386 and h.points==0,"Aura and skill points")
	for k in 25:
		g.step(0.04)
	check(h.gold==3035 and g.minions.size()==28,"Initial waves and passive gold")
	var m=g.minions[0]
	var foe=g.minions[14]
	check(m.title=="Footman" and foe.title=="Ghoul" and foe.bounty==50 and foe.experience==396,"Wave composition")
	h.pos=m.pos
	check(g.aura_on(m),"Friendly aura reaches wave")
	h.pos=foe.pos+Vector2(1401,0)
	g.hit(m,foe,5000)
	check(h.xp==0 and h.gold==3035,"No XP outside range")
	foe=g.minions[15]
	h.pos=foe.pos+Vector2(1400,0)
	g.hit(m,foe,5000)
	check(h.xp==196 and h.tier==2 and h.gold==3035 and h.points==1,"Proximity XP without gold")
	g.hit(h,g.minions[16],5000)
	check(h.gold==3085 and h.tier==3 and h.xp==292,"Last-hit gold plus XP")
	g.hit(h,g.minions[16],5000)
	check(h.gold==3085,"Prevent duplicate bounty")
	g.open_store(0)
	check(not g.trade(g.ID.I007) and h.gold==3085,"No buying from lane")
	h.pos=g.SPAWN[0]
	check(not g.trade(g.ID.I000) and h.gold==3085 and h.slots[0]==-1,"No funds")
	check(g.trade(g.ID.I007) and h.gold==85,"Purchase")
	g.sell(0)
	check(h.gold==1585 and h.slots[0]==-1,"Half resale")
	h.gold=1000000
	for row in g.RECIPES:
		h.slots=[-1,-1,-1,-1,-1,-1]
		var scroll=-1
		for id in row[1]:
			if g.ITEMS[id][15]==2:
				scroll=id
			else:
				g.put(h,id)
		check(row[0] not in h.slots,"No free combination")
		for k in range(row[1].size()-1,6):
			g.put(h,g.ID.I00M)
		for i in 6:
			if scroll in g.STOCK[i]:
				g.open_store(i)
		var gold=h.gold
		check(g.trade(scroll) and row[0] in h.slots and h.gold==gold-g.ITEMS[scroll][8],"Complete from full inventory")
		h.slots=[-1,-1,-1,-1,-1,-1]
		g.trade(scroll)
		for id in row[1]:
			if id!=scroll:
				g.put(h,id)
		check(row[0] in h.slots and scroll not in h.slots,"Scroll can be bought first")
	h.slots=[-1,-1,-1,-1,-1,-1]
	g.derive(h)
	var base=h.strength
	g.put(h,g.ID.I000)
	check(h.strength==base+20,"Strength gain")
	g.inventory(0,true)
	check(h.strength==base and g.drops.size()==1,"Ground drop")
	h.pos=g.drops[0].pos
	g.request_item(h,g.drops[0])
	check(h.strength==base+20,"Pickup re-equips")
	for i in 5:
		g.put(h,g.ID.I00M)
	g.open_store(0)
	var before=h.gold
	check(not g.trade(g.ID.I007) and h.gold==before,"Full inventory no gold loss")
	h.hp=1
	g.inventory(1,false)
	check(h.hp==426 and h.slots[1]==-1,"Potion")
	g.xp_gain(h,5100)
	check(h.tier>=10 and g.learn(h,3),"Learn ultimate")
	h.mana=h.max_mana
	g.spawn_wave()
	check(g.minions[-1].title=="Ghoul" and g.minions[37].title=="Archer","Wave upgrade")
	# Bell of Judgment: damage, stun and a cooldown on a troop in the area.
	var struck=g.enemy_minions(0)[0]
	struck.delay=0
	struck.pos=h.pos+Vector2(150,0)
	struck.hp=100000
	struck.max_hp=100000
	g.update_sight()
	g.special(h)
	check(g.pending==3 and g.choose_target(struck.pos,null),"Aim Bell of Judgment")
	check(h.spell==g.BELL_CD[0] and h.mana==h.max_mana-g.BELL_COST[0] and struck.stun>0 and struck.hp<100000,"Bell of Judgment")
	# Censure marks: marked enemies take 20% more from the other side.
	struck.censure=1.0
	var before_hit=struck.hp
	g.hit(h,struck,100,true)
	check(before_hit-struck.hp==120,"Censure mark")
	# Last Rites detonates on a weakened enemy.
	struck.censure=0.0
	struck.hp=1000
	g.last_rites(h,struck,1)
	check(struck.hp==1000-313,"Last Rites execute")
	g.release_targets()
	g=Rules.new({"seed":8,"rival_enabled":false,"start_items":[]})
	h=g.heroes[0]
	var tower=g.defenses[1][1]
	h.pos=g.nav.snap(tower.pos-Vector2(350,0))
	g.tower_step(0.01)
	check(g.missiles.size()>0 and h.hp==h.max_hp,"Tower shot")
	g.tower_step(0.9)
	check(h.hp<h.max_hp,"Tower impact")
	g.elapsed=g.LIMIT-0.01
	g.step(0.05)
	check(g.winner>=0,"End")
	g.release_targets()
	print(checks," checks, ",failures," failures")
	quit(failures)
