extends SceneTree
const Rules=preload("res://scripts/rules.gd")
func _initialize():
	var failures=0
	for id in 6:
		var g=Rules.new({"selected":id,"seed":71,"rival_enabled":false})
		var h=g.heroes[0]
		g.learn(h,0)
		g.open_store(0)
		g.trade(g.ID.I007)
		g.close_panel()
		var camp=null
		for c in g.camps:
			if c.code=="nogr":
				camp=c
				break
		g.command(h,camp.pos)
		var engaged=false
		for f in 2200:
			if not g.living(camp) or not g.living(h):
				break
			if not engaged and g.visible_unit(camp):
				g.command(h,camp.pos,camp)
				engaged=true
			if h.burst<=0 and g.distance(h,camp)<=h.reach:
				g.burst(h,camp)
			g.step(0.04)
			g.sounds.clear()
			if not g.nav.open_at(h.pos):
				failures+=1
		if g.living(camp) or h.clears<1 or not g.living(h):
			failures+=1
		print(h.title," ",h.clears," clears, ",int(h.hp)," HP, level ",h.tier," at ",int(g.elapsed),"s")
		g.release_targets()
	print("Opening failures ",failures)
	quit(failures)
