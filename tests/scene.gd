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
	print("Scene passed, ",a.stage.library.size()," parts")
	a.free()
	quit()
