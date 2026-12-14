extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var a=load("res://Arena.tscn").instantiate()
	root.add_child(a)
	a.muted=true
	await process_frame
	a.drafting=false
	for id in 6:
		a.choose(id)
		a.started=true
		var g=a.game
		var hero=g.heroes[0]
		g.learn(hero,1)
		await process_frame
		await process_frame
		assert(a.stage.used>0 and a.stage.bust!=null)
		g.open_store(id)
		a.pointer=Vector2(1134,640)
		await process_frame
		await process_frame
		g.close_panel()
		g.mode=2
		await process_frame
		await process_frame
		g.close_panel()
		a.locked=false
		a.camera_center=g.camps[id].pos
		g.inspected=g.camps[id]
		await process_frame
		await process_frame
		g.inspected=g.minions[0]
		a.camera_center=g.inspected.pos
		await process_frame
		await process_frame
	# Draw a full 5v5 with human seats and with bots.
	for fill in [false,true]:
		a.heroes_per_team=5
		a.bots_fill_seats=fill
		a.reset()
		a.started=true
		a.locked=true
		assert(a.game.heroes.size()==10)
		for f in 4:
			await process_frame
		a.locked=false
		a.camera_center=a.game.team_heroes(1)[0].pos
		a.game.inspected=a.game.team_heroes(1)[2]
		await process_frame
		await process_frame
	print("Scene passed, ",a.stage.library.size()," parts")
	a.free()
	quit()
