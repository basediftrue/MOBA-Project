extends SceneTree
var a
var count=0
var failures=0
func check(ok,msg):
	count+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize():
	call_deferred("run")
func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	a._input(e)
func run():
	a=load("res://Arena.tscn").instantiate()
	root.add_child(a)
	a.muted=true
	key(KEY_T)
	key(KEY_ENTER)
	var ui=a.get_node("Battlefield")
	var g=a.game
	var h=g.heroes[0]
	check(h.slots==[g.ID.I01D,g.ID.stel,-1,-1,-1,-1] and h.strength==30,"Starts with Medallion of Courage and Staff of Teleportation")
	# The rest of this test buys its own staff, so start from an empty bag.
	h.slots=[-1,-1,-1,-1,-1,-1]
	g.derive(h)
	ui.prepare()
	check(a.practice and not g.rival_enabled,"Practice mode")
	key(KEY_TAB)
	key(KEY_B)
	key(KEY_F)
	key(KEY_V)
	check(not a.started and g.pending==-1 and g.mode==0,"Removed commands")
	key(KEY_O)
	key(KEY_Z)
	check(h.ranks[1]==1 and h.points==0,"Z learns Endurance Aura")
	key(KEY_L)
	key(KEY_O)
	ui.click(Vector2(1211,640),false)
	check(h.ranks[0]==1,"Second training cell learns Holy Edict")
	key(KEY_X)
	check(g.pending==0,"X chooses Holy Edict")
	ui.click(Vector2(887,408),false)
	check(g.pending==0 and h.burst==0,"Empty ground retains unit cursor")
	key(KEY_ESCAPE)
	check(g.pending<0 and not a.paused,"Escape cancels targeting")
	ui.click(Vector2(374,280),false)
	check(g.mode==1 and g.inspected.kind=="shop","Click Market")
	ui.click(Vector2(1215,633),false)
	check(h.slots[0]==g.ID.stel and h.gold==2850,"Staff purchase")
	key(KEY_F1)
	for i in 12:
		a._physics_process(0.04)
	var pos=a.camera_center
	a.pointer=Vector2(1438,398)
	ui.pan_camera(0.05,Vector2.ZERO)
	check(not a.locked and a.camera_center.x>pos.x,"Edge pan")
	pos=a.camera_center
	a.pointer=Vector2(620,321)
	ui.pan_camera(0.05,Vector2.ZERO)
	check(pos==a.camera_center,"No pan in field")
	key(KEY_KP_7)
	check(g.pending==4,"Inventory shortcut aims staff")
	var tower=g.defenses[0][1]
	a.camera_center=tower.pos
	ui.click(Vector2(720,278),false)
	check(h.port==tower and h.channel==4,"Teleport to friendly tower")
	for i in 99:
		a._physics_process(0.04)
	check(h.pos==g.SPAWN[0] and h.channel>0,"Wait four seconds")
	a._physics_process(0.04)
	check(g.distance(h,tower)<400 and h.channel==0 and h.tele_cd==15 and g.nav.open_at(h.pos),"Safe landing")
	key(KEY_KP_7)
	check(g.pending==-1,"Staff cooldown")
	h.tele_cd=0
	var m=g.minions[0]
	a.camera_center=m.pos
	ui.click(Vector2(720,302),false)
	check(g.inspected==m,"Inspect troop")
	key(KEY_F1)
	ui.click(Vector2(945,646),false)
	check(g.pending==4,"Click to aim staff")
	ui.click(Vector2(720,302),false)
	check(h.port==m and h.channel==4,"Friendly mobile target")
	key(KEY_S)
	check(h.port==null and h.channel==0 and h.tele_cd==0,"Stop cancels channel")
	key(KEY_M)
	check(a.order==1,"Move command")
	key(KEY_ESCAPE)
	key(KEY_A)
	check(a.order==2,"Attack command")
	key(KEY_ESCAPE)
	key(KEY_P)
	ui.click(Vector2(575,313),false)
	check(h.patrol.size()==2 and h.attack_move,"Patrol command")
	key(KEY_H)
	check(h.hold and h.patrol.size()==0,"Hold position")
	key(KEY_ESCAPE)
	check(a.paused,"Pause")
	key(KEY_T)
	check(a.game.rival_enabled and not a.started,"Rival mode")
	key(KEY_G)
	key(KEY_L)
	check(a.game.heroes[0].tier==1 and a.game.heroes[0].gold==3000,"No practice grants in rival mode")
	print(count," native control checks, ",failures," failures")
	a.free()
	quit(failures)
