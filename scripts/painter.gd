extends Node2D
## Rendering only. All distances are in the 1440 x 810 design space.
const GLADE = preload("res://art/glade.png")
const CHAMPIONS = preload("res://art/champions.png")
const TITLE = preload("res://art/LiberationSerif-Bold.ttf")
const UI = preload("res://art/NotoSans-Bold.ttf")
const INK = Color("09191df5")
const LINE = Color("90784d")
const GOLD = Color("ffdb92")
const WHITE = Color("f6f5e4")
const DULL = Color("a2bdb5")
const MINT = Color("64f9da")
const RED = Color("ff8268")
const LILAC = Color("eda4ff")
const RUNES = preload("res://art/runes.png")
const CHART = preload("res://art/chart.png")
const BRASS = Color("bd9256")
const OFFSET = Vector2(12288,9856)
const GOODS=preload("res://art/goods.png")
const OFFSET_MINI=Vector2(16,612)
const HOTKEYS=["M","S","H","A","P","","","O","Z","X","C","V"]
const ORDERS=["Move","Stop","Hold position","Attack","Patrol","","","Hero abilities"]
const ORDER_TIPS=["Move to a chosen point.","Cancel the current order.","Stay here and attack enemies in reach.","Attack a unit or advance toward a point.","Guard a route between here and a point.","","","Spend skill points or inspect ranks."]

var a
var g
var me
var t
var hover
var cursor
# UI-only memory by unit id: walk blend, last drawn time, hit count, latest attack and spell start, cast timer.
var stride={}

func _ready():
	a = get_parent()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func line(p,q,color,width=1.0):
	draw_line(p,q,color,width,true)

func disk(p,r,color):
	draw_circle(p,r,color,true,-1,true)

func ring(p,r,color,width=2.0):
	draw_arc(p,r,0,TAU,52,color,width,true)

func poly(points,color):
	draw_colored_polygon(PackedVector2Array(points),color)

# Coordinates refer to the baseline. A tiny shadow keeps type legible on grass.
func label(txt,x,y,size=16,color=WHITE,align=0,font=UI):
	var s = str(txt)
	var w = font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var p = Vector2(round(x-w*(align+1)*0.5),round(y))
	draw_string(font,p+Vector2(0,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("041317dd"))
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func panel(x,y,w,h,border=LINE,fill=INK,cut=7):
	var pts = PackedVector2Array([Vector2(x+cut,y),Vector2(x+w-cut,y),Vector2(x+w,y+cut),
		Vector2(x+w,y+h-cut),Vector2(x+w-cut,y+h),Vector2(x+cut,y+h),Vector2(x,y+h-cut),
		Vector2(x,y+cut),Vector2(x+cut,y)])
	draw_colored_polygon(pts,fill)
	draw_polyline(pts,border,1.4,true)

func diamond(p,r,c):
	poly([p+Vector2(0,-r),p+Vector2(r*0.76,0),p+Vector2(0,r),p-Vector2(r*0.76,0)],c)

func bar(x,y,w,h,f,color):
	box(x-2,y-2,w+4,h+4,Color("041313ec"))
	box(x,y,w,h,Color("3b4041"))
	if f > 0:
		box(x,y,w*f,h,color)
		box(x,y,w*f,1,Color("ffffff66"))

func clock(seconds):
	var s = ceili(maxf(seconds,0.0))
	return "%02d:%02d" % [floori(s/60.0),s%60]

func projected(pos):
	return Vector2(720+(pos.x-a.camera_center.x)*a.zoom,315+(pos.y-a.camera_center.y)*a.zoom*0.8)

func onscreen(pos):
	var p = projected(pos)
	return p.x > -130 and p.x<1570 and p.y > -100 and p.y<830

func prepare():
	g = a.game
	me = g.player_hero()
	t = a.animation_time
	cursor = a.pointer
	request_world()


func request_world():
	a.stage.begin_frame(a.camera_center,a.zoom)
	if not a.drafting:
		for stall in g.stores:
			if g.visible_unit(stall) and onscreen(stall.pos):
				a.stage.place("shop"+str(stall.vendor),stall.pos,0.0,1.0,0,false)
		for core in g.cores:
			if g.visible_unit(core) and onscreen(core.pos):
				a.stage.place("core"+str(core.team),core.pos,0,2.55,1,core.flash>0)
		for tower in g.towers:
			if g.visible_unit(tower) and onscreen(tower.pos):
				a.stage.place("tower"+str(tower.team),tower.pos,0,0.86 if tower.quality==0 else 1.0,0,tower.flash>0)
		for c in g.camps:
			if g.visible_unit(c) and onscreen(c.pos):
				var yaw=0.45*sin(c.pos.x)+0.05*sin(t*2)
				var rival=g.nearest(c,g.heroes,680)
				if rival!=null:
					yaw=atan2(rival.pos.x-c.pos.x,rival.pos.y-c.pos.y)
				a.stage.place(c.kind,c.pos,yaw,2.14 if c.elite else 1.76,11*sin(PI*c.swing/0.25),c.flash>0)
		for m in g.minions:
			if g.visible_unit(m) and onscreen(m.pos):
				var yaw=atan2(m.heading.x,m.heading.y)
				a.stage.place("creep"+str(m.team),m.pos,yaw,3.4 if m.kind=="escort" else 2.1,4*abs(sin(t*10+m.pos.x)),m.flash>0)
		for d in g.drops:
			if d.life>0 and onscreen(d.pos) and g.lit(d.pos):
				var kind=1 if d.item in g.RARE else (2 if g.ITEMS[d.item][15]==1 else 0)
				a.stage.place("loot"+str(kind),d.pos,0.16*sin(2*t),1.3,5, false)
		for h in g.heroes:
			if g.visible_unit(h) and onscreen(h.pos):
				var yaw=atan2(h.heading.x,h.heading.y)
				if not a.started:
					yaw=0.46
				pose_hero(a.stage,h,yaw)
	a.stage.finish_frame()


# Hero figure: body, two arms and two legs. Sky Assist has its own idle, attack and cast poses.
func pose_hero(stage,h,yaw):
	if stage.has_model(h.choice):
		pose_model(stage,h,yaw)
		return
	if h.choice==0:
		pose_sky_assist(stage,h,yaw)
		return
	var swing=sin(h.swing*PI/0.22)
	var p=h.pos+Vector2(sin(yaw),cos(yaw))*swing*13
	var lift=8*abs(sin(t*11)) if h.walking else 2+2*sin(t*2.5)
	# Shift along the orthographic sight line to keep units visible at the forest edge.
	var walk=sin(t*11) if h.walking else 0
	var turn=yaw+0.26*swing+0.052*walk
	var body=p+Vector2(0,360)
	stage.place("hero"+str(h.choice),body,turn,2.18,lift+480,h.flash>0)
	for side in [-1,1]:
		var limb=str(h.choice)+str(side)
		var strike=swing*(-0.86 if side==1 else 0.37)
		var chant=sin(PI*h.cast_time/0.56)
		stage.place("arm"+limb,body,turn,2.18,lift+480+46*2.18,h.flash>0,side*walk*0.26+strike-0.91*chant)
		stage.place("leg"+limb,body,turn,2.18,lift+480+23*2.18,h.flash>0,-side*walk*0.63)
		if chant>0.02:
			stage.place("spark",p+Vector2(sin(yaw)*46+side*cos(yaw)*61,cos(yaw)*46-side*sin(yaw)*61),turn,chant,115+38*chant,false)

# Imported hero model: pick the animation from the game state. Attacks and spells play from their start.
func pose_model(stage,h,yaw):
	var memory=stride.get(h.id,[0.0,t,h.hits,-9.0,-9.0,0.0])
	var shot=t if h.hits!=memory[2] else memory[3]
	var spell=t if h.cast_time>memory[5] else memory[4]
	stride[h.id]=[0.0,t,h.hits,shot,spell,h.cast_time]
	var state="walk" if h.walking else "idle"
	var since=-1.0
	if t-shot<stage.model_time(h.choice,"attack") and shot>spell:
		state="attack"
		since=t-shot
	if t-spell<stage.model_time(h.choice,"cast") and spell>=shot:
		state="cast"
		since=t-spell
	if h.hp<=0:
		state="death"
	stage.place_model(h.id,h.choice,h.pos+Vector2(0,360),yaw,480,state,since)

# Smooth 0..1 bump over the span [a, b] of a 0..1 phase.
func bump(k,a,b):
	if k<=a or k>=b:
		return 0.0
	var f=sin(PI*(k-a)/(b-a))
	return f*f

# Sky Assist rig. A pose lists, by index:
# 0 turn, 1 lean, 2 lift, 3 chest twist, 4 head yaw, 5 head pitch,
# 6-9 staff arm (right, side -1): shoulder yaw, pitch, roll, elbow; 10-13 free arm (left): the same,
# 14 both hands on the staff, 15 stance, 16 knee bend, 17 staff pitch, 18 staff roll.
# Negative pitch raises a limb forward, negative elbow bends the forearm up, roll lifts an arm sideways.
const SKY_REST=[0.0,0.0,0.0, 0.0,0.0,0.05, 0.15,-0.25,-0.15,-0.95, 0.0,0.05,0.12,-0.25, 0.0,0.04,0.05, 0.02,0.0]
const SKY_WINDUP=[0.45,-0.04,0.0, 0.3,0.25,0.0, 0.35,-0.75,0.0,-1.3, -0.9,-1.55,0.0,-1.05, 1.0,0.1,0.18, 0.0,0.0]
const SKY_STRIKE=[-0.3,0.16,-5.0, -0.3,-0.15,0.12, 0.4,-1.15,0.0,-0.45, -0.2,-1.0,0.0,-0.25, 1.0,0.13,0.32, 0.0,0.0]
const SKY_FOLLOW=[-0.38,0.1,-3.0, -0.32,-0.2,0.1, 0.3,-0.8,0.0,-0.6, 0.1,-0.6,0.0,-0.5, 1.0,0.11,0.24, 0.0,0.0]
const SKY_SWEEP=[0.15,0.02,0.0, 0.18,0.1,0.05, 0.15,-0.3,-0.15,-0.9, -1.0,-1.25,0.0,-1.25, 0.0,0.06,0.1, 0.02,0.0]
const SKY_RAISE=[0.0,-0.08,6.0, 0.0,0.0,-0.3, 0.15,-0.45,-0.15,-0.95, -0.15,-2.9,0.3,-0.15, 0.0,0.06,0.0, -0.05,0.0]
const SKY_THRUST=[-0.16,0.13,-2.0, -0.2,-0.1,0.05, 0.15,-0.3,-0.15,-0.9, 0.15,-1.55,0.1,-0.05, 0.0,0.1,0.25, 0.05,0.0]
const SKY_SCRATCH=[-0.12,-0.02,0.0, -0.1,-0.25,0.2, 0.15,-0.25,-0.15,-0.95, -0.55,-2.55,0.15,-1.75, 0.0,0.03,0.05, 0.02,0.0]
const SKY_TAP=[0.05,0.0,1.5, 0.0,0.0,0.12, 0.15,-0.5,-0.15,-1.15, 0.0,0.05,0.12,-0.25, 0.0,0.04,0.1, -0.08,0.0]

func blend_pose(start,goal,w):
	var out=[]
	for i in 19:
		out.append(start[i]+(goal[i]-start[i])*w)
	return out

# Smoothly play keyed poses: keys is a list of [time, pose] in order, k the 0..1 progress.
func keyed_pose(keys,k):
	if k<=keys[0][0]:
		return keys[0][1]
	for i in keys.size()-1:
		var a=keys[i]
		var b=keys[i+1]
		if k<=b[0]:
			var f=(k-a[0])/(b[0]-a[0])
			return blend_pose(a[1],b[1],f*f*(3-2*f))
	return keys[keys.size()-1][1]

# 3 x 3 rotations stored row by row, built in the same yaw, pitch, roll order as stage.place().
func euler(yaw,pitch,roll):
	var cy=cos(yaw)
	var sy=sin(yaw)
	var cp=cos(pitch)
	var sp=sin(pitch)
	var cr=cos(roll)
	var sr=sin(roll)
	return [cy*cr+sy*sp*sr, -cy*sr+sy*sp*cr, sy*cp,
		cp*sr, cp*cr, -sp,
		-sy*cr+cy*sp*sr, sy*sr+cy*sp*cr, cy*cp]

func turn_by(m,n):
	var out=[]
	for r in 3:
		for c in 3:
			out.append(m[r*3]*n[c]+m[r*3+1]*n[3+c]+m[r*3+2]*n[6+c])
	return out

func turn_point(m,v):
	return [m[0]*v[0]+m[1]*v[1]+m[2]*v[2], m[3]*v[0]+m[4]*v[1]+m[5]*v[2], m[6]*v[0]+m[7]*v[1]+m[8]*v[2]]

# A bone: its rotation and the model-space position of its pivot, both from its parent.
func bone(parent,offset,yaw,pitch,roll):
	var shift=turn_point(parent[0],offset)
	return [turn_by(parent[0],euler(yaw,pitch,roll)),[parent[1][0]+shift[0],parent[1][1]+shift[1],parent[1][2]+shift[2]]]

func draw_bone(stage,key,b,body,top,size,flash):
	stage.place_basis(key,body+Vector2(b[1][0],b[1][2])*size,b[0],size,top+b[1][1]*size,flash)

# Sky Assist: breathing idle with a staff tap or a scratch of the head now and then, an eased walk,
# a two-handed diagonal staff swing for attacks and a sweep, raise and push of the free hand for spells.
func pose_sky_assist(stage,h,yaw):
	var flash=h.flash>0
	var clock=t+h.id*1.7
	var size=2.18
	# Memory: walk blend, last drawn time, hit count, latest attack and spell start, cast timer.
	var memory=stride.get(h.id,[0.0,t,h.hits,-9.0,-9.0,0.0])
	var dt=clampf(t-memory[1],0,0.1)
	var w=clampf(memory[0]+(dt if h.walking else -dt)*5,0,1)
	var shot=t if h.hits!=memory[2] else memory[3]
	var spell=t if h.cast_time>memory[5] else memory[4]
	stride[h.id]=[w,t,h.hits,shot,spell,h.cast_time]
	w=w*w*(3-2*w)
	var phase=t*10
	var step=sin(phase)*w
	var calm=1-w
	var breath=sin(clock*2.2)
	var pose=SKY_REST.duplicate()
	pose[0]=0.2*sin(clock*0.55)*calm+0.05*step
	pose[1]=0.09*w
	pose[2]=(2+1.5*breath)*calm+w*2.5*(1+cos(2*phase))
	pose[4]=0.25*sin(clock*0.37)*calm
	pose[7]+=0.03*breath*calm-0.12*step
	pose[11]+=0.03*breath*calm+0.35*step
	pose[13]-=0.2*w*maxf(0,step)
	pose[17]+=0.05*step
	# Idle variety: every nine seconds, alternate a staff tap and a scratch of the head.
	var cycle=fmod(clock,18.0)
	var fidget=bump(fmod(cycle,9.0)/9.0,0.6,0.85)*calm
	if fidget>0:
		pose=blend_pose(pose,SKY_SCRATCH if cycle>=9 else SKY_TAP,fidget)
	var since=t-shot
	var orb=0.0
	if since>=0 and since<0.6:
		var k=since/0.6
		var swing=keyed_pose([[0.0,SKY_WINDUP],[0.3,SKY_WINDUP],[0.48,SKY_STRIKE],[0.66,SKY_FOLLOW]],k)
		pose=blend_pose(pose,swing,clampf(minf(k/0.15,(1-k)/0.3),0,1))
		orb=bump(k,0.35,0.75)
	var cast=t-spell
	var palm=0.0
	if cast>=0 and cast<0.8:
		var k=cast/0.8
		var gesture=keyed_pose([[0.0,SKY_SWEEP],[0.2,SKY_SWEEP],[0.45,SKY_RAISE],[0.62,SKY_THRUST]],k)
		pose=blend_pose(pose,gesture,clampf(minf(k/0.12,(1-k)/0.25),0,1))
		palm=bump(k,0.25,0.8)
		orb=maxf(orb,0.5*palm)
	var turn=yaw+pose[0]
	var lean=pose[1]
	var knee=pose[16]
	var top=pose[2]+480-size*20*(1-cos(knee))
	var body=h.pos+Vector2(sin(turn),cos(turn))*12*lean/0.13+Vector2(0,360)
	var root=[euler(turn,0,0),[0,0,0]]
	var hips=bone(root,[0,46,0],0,lean*0.3,0)
	var chest=bone(hips,[0,4,0],pose[3],lean*0.7,0)
	draw_bone(stage,"sky_hips",hips,body,top,size,flash)
	draw_bone(stage,"sky_chest",chest,body,top,size,flash)
	draw_bone(stage,"sky_head",bone(chest,[0,22,0],pose[4],pose[5]-lean*0.6,0),body,top,size,flash)
	draw_bone(stage,"sky_cloak",bone(chest,[0,20,-8],0,-lean*0.9+0.14*w+0.04*sin(phase*2)*w+0.02*breath*calm,0),body,top,size,flash)
	var hands=[]
	var forearms=[]
	for side in [-1,1]:
		var j=6 if side==-1 else 10
		var upper=bone(chest,[side*15,18,0],pose[j],pose[j+1],pose[j+2])
		var fore=bone(upper,[side*2.5,-16,0],0,pose[j+3],0)
		draw_bone(stage,"sky_upper"+str(side),upper,body,top,size,flash)
		draw_bone(stage,"sky_fore"+str(side),fore,body,top,size,flash)
		hands.append(bone(fore,[0,-14.4,3.8],0,0,0)[1])
		forearms.append(fore)
		var swing=-side*step*0.45
		var thigh=bone(hips,[side*6,0,0],0,swing-knee*0.5,side*pose[15])
		var bend=knee+w*0.7*maxf(0,side*cos(phase))
		draw_bone(stage,"sky_thigh"+str(side),thigh,body,top,size,flash)
		draw_bone(stage,"sky_shin"+str(side),bone(thigh,[side*1,-20,1],0,bend,0),body,top,size,flash)
	# The staff stays upright in the right hand. With both hands on it, it runs from the right hand through the left.
	var grip=hands[0]
	var staff=euler(turn,pose[17],pose[18])
	var two=pose[14]
	if two>0.01:
		var dx=hands[1][0]-grip[0]
		var dy=hands[1][1]-grip[1]
		var dz=hands[1][2]-grip[2]
		var reach=maxf(sqrt(dx*dx+dy*dy+dz*dz),0.01)
		var lx=dx*cos(turn)-dz*sin(turn)
		var lz=dx*sin(turn)+dz*cos(turn)
		var roll=asin(clampf(-lx/reach,-1,1))
		var pitch=atan2(lz,dy)
		staff=euler(turn,pose[17]+(pitch-pose[17])*two,pose[18]+(roll-pose[18])*two)
	draw_bone(stage,"sky_staff",[staff,grip],body,top,size,flash)
	if orb>0.05:
		var head=turn_point(staff,[0,77,0])
		stage.place("spark",body+Vector2(grip[0]+head[0],grip[2]+head[2])*size,turn+clock*3,0.5+0.8*orb,top+(grip[1]+head[1])*size,false)
	if palm>0.05:
		var free=hands[1]
		stage.place("spark",body+Vector2(free[0],free[2])*size,clock*4,0.4+0.9*palm,top+free[1]*size+12,false)
		for i in 3:
			var angle=clock*5+i*TAU/3
			var ring=body+Vector2(cos(angle),sin(angle))*(60+40*palm)
			stage.place("spark",ring,angle,0.8*palm,top+70+90*palm+18*sin(angle*2),false)

func _draw():
	if a==null or a.game==null:
		return
	g=a.game
	me=g.player_hero()
	t=a.animation_time
	cursor=a.pointer
	if a.drafting:
		draft()
		return
	var z=a.zoom
	var p=a.world(cursor)
	hover=g.inspect_at(p,z) if cursor.y<596 else null
	var item=g.item_at(p,z)
	var src=a.world(Vector2.ZERO)+Vector2(14336,12288)
	draw_texture_rect_region(g.fog.texture(),Rect2(0,0,1440,596),Rect2(src.x/64,src.y/64,1440/(64*z),596/(51.2*z)),WHITE)
	var focus=me.focus
	for stall in g.stores:
		if g.visible_unit(stall) and onscreen(stall.pos):
			var pt=projected(stall.pos)
			if g.inspected==stall or hover==stall:
				ground_ring(pt,107*z,GOLD,2)
			var ty=pt.y-153*z
			if (z>=0.48 or hover==stall) and ty>61:
				var w=UI.get_string_size(stall.title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+17
				panel(pt.x-w*0.5,ty-18,w,23,GOLD if hover==stall else LINE,Color("0c1420e8"),3)
				label(stall.title,pt.x,ty,13,GOLD)
	if g.visible_unit(g.inspected) and onscreen(g.inspected.pos):
		ground_ring(projected(g.inspected.pos),92*z,Color("7aff62"),2.4)
	for u in g.towers+g.cores:
		if not onscreen(u.pos) or not g.visible_unit(u):
			continue
		var pt=projected(u.pos)
		var tint=g.team_color(u.team)
		if u.kind=="core" or u.hp<u.max_hp or hover==u or u==focus:
			var high=pt.y-248*z
			bar(pt.x-37,high,74,6,u.hp/u.max_hp,tint)
			if u.kind=="core":
				label("Keep   "+str(ceili(u.hp)),pt.x,high-7,14,WHITE)
		var radius=u.reach if u.kind=="tower" else g.CORE_ZONE
		if hover==u or focus==u or (u.team==1 and g.distance(u,me)<radius+65):
			ground_ring(pt,radius*z,Color(tint,0.57),1.7)
			ground_ring(pt,98*z,tint,2)
	for c in g.camps:
		if not onscreen(c.pos) or not g.visible_unit(c):
			continue
		var pt=projected(c.pos)
		if not g.living(c):
			continue
		var top=pt.y-(130 if c.elite else 99)*z
		if c==focus or c==hover or c==g.inspected:
			ground_ring(pt,74*z,GOLD,1.9)
			panel(pt.x-100,top-26,200,23,LINE,Color("0b0e16ed"),4)
			label(c.title+"   •   "+str(c.tier),pt.x,top-10,13,GOLD)
		bar(pt.x-23,top,46,4,c.hp/c.max_hp,Color("f7c44a"))
	for d in g.drops:
		if d.life>0 and onscreen(d.pos) and g.lit(d.pos):
			var pt=projected(d.pos)
			var tint=LILAC if d.item in g.RARE else GOLD
			ground_ring(pt,67*z,tint,1.8)
			line(pt,pt-Vector2(0,84+7*sin(t*4)),Color(tint,0.34),5)
			diamond(pt-Vector2(0,79+7*sin(t*4)),6,tint)
			var span=UI.get_string_size(g.ITEMS[d.item][0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+20
			panel(pt.x-span*0.5,pt.y+14,span,25,tint,Color("101017ee"),3)
			label(g.ITEMS[d.item][0],pt.x,pt.y+32,14,tint)
	for s in g.strikes:
		if not g.lit(s.pos):
			continue
		var pt=projected(s.pos)
		disk(pt,184*z,Color("ff2e2966"))
		ground_ring(pt,224*z,RED,3)
		ground_ring(pt,224*z*(1-s.time/1.15),WHITE,2)
	for m in g.minions:
		if g.visible_unit(m) and onscreen(m.pos):
			var pt=projected(m.pos)
			if g.aura_on(m):
				aura_visual(m,g.aura_source(m),z)
			var r=21 if m.kind=="escort" else 14
			bar(pt.x-r,pt.y-5*r*z,r*2,4,m.hp/m.max_hp,g.team_color(m.team))
			if hover==m or focus==m:
				ground_ring(pt,48*z,GOLD,1.5)
	for shot in g.missiles:
		if (onscreen(shot.target.pos) or onscreen(shot.pos)) and g.lit(shot.pos.lerp(shot.target.pos,1-shot.time/shot.total)):
			var f=1-shot.time/shot.total
			var b=projected(shot.pos)-Vector2(0,shot.get("lift",201)*z)
			var end=projected(shot.target.pos)-Vector2(0,46*z)
			var head=b.lerp(end,f)-Vector2(0,33*sin(PI*f))
			var tint=g.team_color(shot.source.team)
			line(head.lerp(b,0.27),head,Color(tint,0.62),5)
			disk(head,14,Color(tint,0.3))
			disk(head,8,tint)
			disk(head,4,WHITE)
	if g.living(me):
		if me.next<me.route.size() and me.walking:
			var origin=me.pos
			for i in range(me.next,min(me.route.size(),me.next+14)):
				var dest=me.route[i]
				if onscreen(origin):
					for j in range(40,int(origin.distance_to(dest)),70):
						disk(projected(origin+(dest-origin).normalized()*j),2,Color("ddff98c0"))
				origin=dest
		if Input.is_key_pressed(KEY_SHIFT) or me.channel>0:
			ground_ring(projected(me.pos),me.reach*z,Color(MINT,0.65),1.5)
	for h in g.heroes:
		if g.visible_unit(h) and onscreen(h.pos):
			var pt=projected(h.pos)
			var tint=Color("91ff47") if h.team==0 else RED
			if h.aura:
				aura_visual(h,h,z)
			if h!=me or g.inspected==null or g.inspected==me:
				ground_ring(pt,85*z,tint,2.4)
			if h.immune>0 or h.rage>0 or h==focus:
				ground_ring(pt,97*z,GOLD,2.4)
			if h.channel>0:
				draw_arc(pt,51,-PI*0.5,-PI*0.5+TAU*(1.0-h.channel/g.TELEPORT_TIME),45,MINT,4.0,true)

			var high=pt.y-166*z
			bar(pt.x-42,high,84,6,h.hp/h.max_hp,tint)
			bar(pt.x-42,high+8,84,4,h.mana/h.max_mana,Color("3987f3"))
			panel(pt.x-66,high-5,20,22,GOLD,INK,2)
			label(str(h.tier),pt.x-56,high+11,14,GOLD)
			label(h.title,pt.x,high-7,15,WHITE)
	for v in g.visuals:
		if onscreen(v.p) and g.lit(v.p) and (v.kind not in ["bolt","blink","arc"] or g.lit(v.q)):
			var pos=projected(v.p)
			var q=projected(v.q) if v.kind in ["bolt","blink","arc"] else v.q*z
			if v.kind in ["bolt","arc","number"]:
				pos.y-=42*z
				q.y-=42*z
			draw_fx({"kind":v.kind,"life":v.life,"total":v.total,"p":pos,"q":q,"color":v.color,"label":v.label})
	if not a.paused and g.winner<0:
		target_indicator()
	for i in 8:
		box(0,i*8,1440,8,Color(0.01,0.04,0.04,(8-i)*0.075))
	header()
	hud()
	if not a.started and g.notice_time<=0 and g.mode==0 and g.inspected==null and g.pending<0 and a.order==0:
		panel(436,512,568,52,BRASS,Color("0e1219e6"))
		label("O   Learn a skill      •      Click a shop      •      Right-click to move",720,542,14,GOLD)
	elif not g.living(me):
		panel(556,311,328,53)
		label("Reviving in %ds" % ceili(me.respawn),720,345,20,WHITE)
	elif g.notice_time>0:
		var w=maxf(368,UI.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+40)
		var ny=83 if g.pending<0 and me.channel<=0 and me.queued<0 and ((cursor.y>=595 and cursor.x>493) or (hover!=null and hover!=me)) else 536
		panel(720-w*0.5,ny,w,38,g.notice_color)
		label(g.notice,720,ny+25,15,g.notice_color)
	if a.paused:
		pause_menu()
	elif g.winner>=0:
		results()
	else:
		if (g.pending<0 and me.channel<=0) or cursor.y>=596:
			tooltip(item)

func ground_ring(p,r,col,width):
	var pts=[]
	for i in 41:
		pts.append(p+Vector2(cos(TAU*i/40.0)*r,sin(TAU*i/40.0)*r*0.8))
	draw_polyline(PackedVector2Array(pts),col,width,true)


func map_draw():
	var o=OFFSET_MINI
	var sc=0.3/32.0
	var rect=Rect2(o.x,o.y,204,184.8)
	draw_texture_rect(CHART,rect,false,WHITE)
	draw_texture_rect_region(g.fog.texture(),rect,Rect2(32,38,340,308),WHITE)
	for u in g.towers:
		if g.visible_unit(u):
			var pt=o+(u.pos+OFFSET)*sc
			box(pt.x-1.15,pt.y-1.15,2.3,2.3,Color("74caff") if u.team==0 else Color("ff5850"))
	for c in g.camps:
		if g.visible_unit(c):
			var pt=o+(c.pos+OFFSET)*sc
			if c.elite:
				diamond(pt,2.2,GOLD)
			else:
				disk(pt,1.5,Color("fff4bd"))
	for d in g.drops:
		if d.life>0 and g.lit(d.pos):
			diamond(o+(d.pos+OFFSET)*sc,3,GOLD)
	for u in g.cores:
		if g.visible_unit(u):
			diamond(o+(u.pos+OFFSET)*sc,5,g.team_color(u.team))
	for m in g.minions:
		if g.visible_unit(m):
			disk(o+(m.pos+OFFSET)*sc,1.35,g.team_color(m.team))
	for h in g.heroes:
		if g.visible_unit(h):
			var pt=o+(h.pos+OFFSET)*sc
			disk(pt,4,INK)
			disk(pt,3,Color("3bff41") if h.team==0 else RED)
			ring(pt,4,WHITE,1)
	var pt=o+(a.camera_center+OFFSET)*sc
	var half=Vector2(720,347)*(sc/a.zoom)
	var l=(pt-half).clamp(o,o+Vector2(204,184.8))
	var r=(pt+half).clamp(o,o+Vector2(204,184.8))
	draw_polyline(PackedVector2Array([l,Vector2(r.x,l.y),r,Vector2(l.x,r.y),l]),WHITE,1.2,true)

func draft():
	draw_texture_rect(GLADE,Rect2(0,0,1440,810),false,Color.WHITE)
	box(0,0,1440,810,Color("021217cb"))
	label("P R O J E C T   O P A",720,80,44,GOLD,0,TITLE)
	label("Alliance    vs    Horde",720,132,31,WHITE,0,TITLE)
	label("You lead the Alliance as "+g.NAMES[g.TEAM_HEROES[0]],720,166,16,DULL)
	for side in 2:
		var i=g.TEAM_HEROES[side]
		var x=[412,837][side]
		var chosen=side==0
		var color=g.TONES[i]
		panel(x,198,191,254,color if chosen else LINE,Color("16413b") if chosen else Color("0d2429f5"),11)
		if chosen:
			box(x+17,198,157,3,color)
		disk(Vector2(x+95,301),77,Color(color,0.105))
		portrait(i,Vector2(x+95,302),162)
		label(g.NAMES[i],x+95,405,23,color if chosen else WHITE,0,TITLE)
		label(g.TEAM_NAMES[side]+("    •    You" if chosen else "    •    Opponent"),x+95,431,14,DULL)
	label("VS",720,330,30,GOLD,0,TITLE)
	panel(280,474,880,138,LINE)
	var kit=g.HERO_INFO[me.choice]
	for j in 3:
		label(["TRAIT",g.skill_key(me,0)+"   "+g.SKILLS[me.choice],"V   "+g.SPECIALS[me.choice]][j],314,510+39*j,16,g.TONES[me.choice],-1)
		label(kit[j],512,510+39*j,16,WHITE,-1)
	panel(388,635,296,60,MINT if a.practice else LINE)
	label("T    Solo practice" if a.practice else "T    Horde bot match",536,673,19,MINT if a.practice else WHITE)
	panel(712,635,338,60,GOLD,Color("20534b") if Rect2(712,635,338,60).has_point(cursor) else Color("154438"))
	label("Enter arena     /     Enter",881,673,19,GOLD)
	label("Practice    •    G adds 50,000 gold    •    L adds a level    •    Rival disabled" if a.practice else "45 minutes    •    137 neutral placements    •    114 towers    •    One Horde bot",720,745,16,DULL)

func portrait(id,p,size):
	var region=Rect2((id%3)*512,floori(id/3.0)*512,512,512)
	draw_texture_rect_region(CHAMPIONS,Rect2(p.x-size*0.5,p.y-size*0.5,size,size),region,Color.WHITE)

func draw_fx(v):
	var f = 1.0-v.life/v.total
	var col = Color(v.color,1.0-f)
	match v.kind:
		"beam":
			line(v.p-Vector2(0,260),v.p,Color(GOLD,0.48*(1-f)),41)
			line(v.p-Vector2(0,260),v.p,col,11)
		"bolt":
			var p = v.p.lerp(v.q,minf(1,f*1.45))
			line(v.p.lerp(p,0.55),p,col,4)
			disk(p,5,v.color)
			disk(p,2,WHITE)
		"ring","prize":
			var r = (69 if v.kind=="prize" else v.q.x)*sqrt(f)
			disk(v.p,r,Color(v.color,0.19*(1-f)))
			ring(v.p,r,col,4.0)
			if v.kind=="prize":
				for i in 12:
					diamond(v.p+Vector2.from_angle(i*TAU/12)*f*103,8*(1-f),col)
		"number":
			label(v.label,v.p.x+9*f,v.p.y-41*f,17,col)
		"blink":
			line(v.p,v.q,col,9*(1-f))
			ring(v.p,31*(1-f),col,2)
		"arc":
			var last = v.p
			for i in range(1,7):
				var p = v.p.lerp(v.q,i/6.0)
				if i < 6:
					p += Vector2(6,-9)*(-1 if i%2==0 else 1)
				line(last,p,col,5)
				line(last,p,WHITE,1.4)
				last=p


func inset(x,y,w,h):
	box(x-2,y-2,w+4,h+4,Color("131318"))
	box(x-1,y-1,w+2,h+2,Color("af9061"))
	box(x,y,w,h,Color("0c1016"))
	box(x+3,y+3,w-6,h-6,Color("171c25"))

func frame(x,y,w,h):
	box(x,y,w,h,Color("101016"))
	box(x+1,y+1,w-2,h-2,Color("a69679"))
	box(x+2,y+3,w-4,h-5,Color("393e4d"))
	box(x+4,y+5,w-8,h-10,Color("67696c"))
	box(x+7,y+7,w-14,h-14,Color("222435"))
	box(x+8,y+8,w-16,h-16,BRASS)
	box(x+9,y+9,w-18,h-18,Color("0d1017"))
	for i in range(12):
		box(x+11,y+11+i*(h-22)/12,w-22,(h-22)/12+0.5,Color(0.084+i*0.002,0.098+i*0.002,0.129+i*0.002))
	for j in range(1,7):
		var xx=x+9+(w-18)*j/7.0
		line(Vector2(xx,y+4),Vector2(xx+2,y+7),Color("1017229c"),1.2)
	for x1 in [x+6,x+w-6]:
		for y1 in [y+6,y+h-6]:
			diamond(Vector2(x1,y1),6,Color("553921"))
			diamond(Vector2(x1,y1-1),4,Color("e7ba62"))
			disk(Vector2(x1-1,y1-2),1,WHITE)

func glyph(id,x,y,d):
	var k=313.5
	draw_texture_rect_region(RUNES,Rect2(x,y,d,d),Rect2((id%4)*k+5,floori(id/4.0)*k+5,k-10,k-10),WHITE)

func hdr_btn(x,w,txt):
	var hot=Rect2(x,4,w,32).has_point(cursor)
	panel(x,4,w,32,GOLD if hot else BRASS,Color("494a56") if hot else Color("242633"),4)
	box(x+6,6,w-12,1,Color("87837d"))
	label(txt,x+w/2,26,15,GOLD,0,TITLE)

func header():
	box(0,0,1440,40,Color("0c0f15f7"))
	box(0,38,1440,4,Color("5b5360"))
	box(0,39,1440,1,Color("ba9759"))
	hdr_btn(8,108,"Menu   F10")
	hdr_btn(123,107,"Sound off" if a.muted else "Sound on")
	diamond(Vector2(256,20),6,MINT)
	label(g.TEAM_NAMES[me.team]+"    /    "+me.title,274,26,15,WHITE,-1)
	for i in 2:
		var x=482+324*i
		var c=g.cores[i]
		if not g.visible_unit(c):
			label(g.TEAM_NAMES[i]+"     •     In fog",x+76,22,14,DULL)
			continue
		label(g.TEAM_NAMES[i]+"   "+str(ceili(c.hp)),x+76,19,13,WHITE)
		bar(x,25,152,6,c.hp/c.max_hp,Color("418af1") if i==0 else RED)
	var center=Vector2(720,22)
	for j in range(12):
		var v=Vector2.from_angle(j*PI/6)
		line(center+v*27,center+v*34,BRASS,4)
	disk(center,32,Color("302319"))
	ring(center,29,GOLD,2)
	# Sun by day, moon by night, like the Warcraft 3 clock.
	var night=g.is_night()
	disk(center,26,Color("101a38") if night else Color("254983"))
	diamond(center,21,Color("8fa8e8") if night else Color("ffba33"))
	disk(center,12,Color("c9d6ff") if night else GOLD)
	disk(center,8,Color("eef2ff") if night else Color("fff4b6"))
	panel(679,41,82,24,BRASS,Color("141822"),4)
	label(clock(g.LIMIT-g.elapsed),720,59,15,GOLD)
	box(987,5,442,29,Color("090d15"))
	disk(Vector2(1007,20),9,BRASS)
	disk(Vector2(1007,18),7,Color("ffd750"))
	label(str(me.gold),1023,26,16,GOLD,-1)
	label("O   Skills   "+str(me.points),1141,26,14,GOLD if me.points>0 else WHITE)
	label("K / D    %d / %d" % [g.stats.kills,g.stats.deaths],1250,26,14,WHITE)
	label("Practice" if a.practice else ("Wave  "+str(max(1,g.wave_count))),1372,26,14,GOLD)
	frame(8,53,76,81)
	portrait(me.choice,Vector2(46,87),54)
	bar(18,115,56,5,me.hp/me.max_hp,Color("64e435"))
	bar(18,122,56,4,me.mana/me.max_mana,Color("4085fa"))
	label("F1",25,79,12,GOLD)
	if not a.locked:
		panel(91,64,150,28,BRASS)
		label("F1    Follow hero",166,84,14,GOLD)

func slot_pos(i):
	return Vector2(933+(i%2)*62,630+floori(i/2.0)*55)

func button_pos(i):
	return Vector2(1120+(i%4)*75,613+floori(i/4.0)*62)

func index_at(p,bag):
	for i in range(6 if bag else 12):
		var off=p-(slot_pos(i) if bag else button_pos(i))
		if Rect2(-4,-4,57 if bag else 65,55 if bag else 61).has_point(off):
			return i
	return -1

func art(i,x,y,size):
	var cell=209.0
	draw_texture_rect_region(GOODS,Rect2(x,y,size,size),Rect2((i%6)*cell+3,floori(i/6.0)*cell+3,203,203),WHITE)

func face(u):
	var key=u.kind
	var width=94
	var aim=39
	if u.kind=="hero":
		key="hero"+str(u.choice)
		width=70 if u.choice==5 else 60
		aim=58
	elif u.kind in ["minion","escort"]:
		key="creep"+str(u.team)
		width=42
		aim=24
	elif u.kind=="shop":
		key="shop"+str(u.vendor)
		width=237
		aim=96
	elif u.kind in ["core","tower"]:
		key=u.kind+str(u.team)
		width=484 if u.kind=="tower" else 228
		aim=212 if u.kind=="tower" else 76
	elif u.kind=="spider":
		width=99
		aim=22
	inset(313,613,165,135)
	for i in 12:
		box(315,615+11*i,161,11,Color(0.055+i*0.009,0.084+i*0.015,0.145+i*0.023))
	disk(Vector2(396,680),61,Color("edd08718"))
	ring(Vector2(396,680),60,Color("ffdb9229"),1.5)
	var angle=0.3+0.12*sin(t*1.55)+0.11*sin(u.swing*11)
	var texture=a.stage.portrait(key,angle,aim+sin(t*2.8)*0.55,width)
	draw_texture_rect(texture,Rect2(315,615,161,131),false,WHITE)
	for i in 2:
		var y=754+i*21
		if u.kind=="shop" or (i==1 and u.kind!="hero"):
			label(("Merchant" if i==0 else g.TEAM_NAMES[u.team]) if u.kind=="shop" else ("Neutral hostile" if u.team==2 else g.TEAM_NAMES[u.team]),395,y+14,14,GOLD if u.team==2 else WHITE)
			continue
		var value=u.hp if i==0 else u.mana
		var full=u.max_hp if i==0 else u.max_mana
		bar(314,y,163,18,value/full,Color("398722") if i==0 else Color("2155bd"))
		box(314,y,163*value/full,6,Color("ffffff21"))
		label("%d / %d" % [ceili(value),full],395,y+15,14,WHITE)

func aura_visual(u,h,z):
	var center=projected(u.pos)
	var tint=GOLD if h.team==0 else RED
	if h.choice==1:
		tint=Color("7edbff")
	elif h.choice==3:
		tint=LILAC
	var radius=(103 if u.kind=="hero" else 55)*z
	ground_ring(center,radius,Color(tint,0.42),1.5)
	for i in 4:
		var angle=t*0.86+i*PI*0.5
		var p=center+Vector2(cos(angle),sin(angle)*0.8)*radius
		diamond(p,2.1+0.9*sin(t*3+i),tint)
		var b=angle+0.42
		line(p,center+Vector2(cos(b),sin(b)*0.8)*radius,Color(tint,0.65),1.8)

func talent_icon(i):
	return [[5,9,5,10,11,12][me.choice],[1,2,3,14,11,1][me.choice],[7,9,4,10,11,12][me.choice],[6,9,3,12,11,12][me.choice],2 if me.choice<2 else 0][i]

func unit_stats(u):
	label(u.title,696,632,22,GOLD,0,TITLE)
	var tags=["Damage","Armor","Speed","Strength","Agility","Intelligence"]
	var values=[]
	var icons=[4,3,1,0,1,2]
	var effect=""
	if u.kind=="hero":
		bar(515,640,362,18,minf(1,u.xp/g.need(u)),Color("7646ac"))
		label("Level %d   %s    •    %d / %d XP" % [u.tier,["Strength","Agility","Intelligence"][g.MAIN[u.choice]],u.xp,g.need(u)],696,654,13,WHITE)
		values=[u.power,u.armor,u.speed,u.strength,u.agility,u.intellect]
		if u.aura:
			effect=g.TALENTS[u.choice][1]+" "+str(u.ranks[1]) if u.ranks[1]>0 else "Item aura"
		if u.ward>0:
			effect="Spell ward    "+str(ceili(u.ward))+"s"
		if u.salve>0:
			effect="Nourishment    "+str(ceili(u.salve))+"s"
	else:
		var creep=u.team==2
		var army=u.kind in ["minion","escort"]
		var buff=army and g.aura_on(u)
		var lead=g.aura_source(u) if army else null
		var bonus=lead.aura_armor if buff else 0
		var dmg=roundi(u.power*(1+lead.aura_damage)) if buff else u.power
		var movement=roundi(u.speed*(1+lead.stride)) if buff else u.speed
		var subtitle="Level "+str(u.tier)+"   •   "+("Jungle" if creep else "Lane troop")
		if not army and not creep:
			subtitle="Defensive structure"
		label(subtitle,696,653,14,DULL)
		tags=["Damage","Armor","Speed","Range","Bounty","Experience"]
		values=[dmg,u.armor+bonus,movement if army else "—",u.reach,str(u.bounty)+" g",str(u.experience)+" XP"]
		icons=[4,3,1,12,6,2]
		if creep:
			effect=("Drop chance   "+str(u.odds)+"%") if u.accessible else "Sealed region"
		if buff:
			effect="Ally aura active"
	line(Vector2(691,668),Vector2(691,775),Color("5e5150"),1.4)
	for i in 6:
		var x=516 if i<3 else 705
		var y=664+36*(i%3)
		inset(x,y,29,29)
		glyph(icons[i],x+1,y+1,27)
		label(tags[i],x+36,y+20,13,GOLD if u.kind=="hero" and i==3+g.MAIN[u.choice] else WHITE,-1)
		label(str(values[i]),x+169,y+20,14,Color("a2ee86"),1)
	if u==me and me.ranks[1]>0 and me.choice in [0,5] and not g.owns(me,"I01R") and not g.owns(me,"I00R"):
		effect="Aura   +%d%% move   +%d%% attack speed" % [roundi(me.stride*100),roundi(me.haste*100)]
	if effect!="":
		diamond(Vector2(547,786),5,MINT)
		label(effect,696,791,13,MINT)
	elif u==me and me.points>0:
		label("O    Learn a skill    •    "+str(me.points)+" available",696,791,13,GOLD)
	else:
		label("F1    Return to hero" if u!=me else "",696,791,13,DULL)

func shop_stats():
	label(g.VENDORS[g.vendor],696,633,22,GOLD,0,TITLE)
	label("Choose a merchant     •     Right-click a slot to sell" if g.store_ready() else "Browsing only    •    Move closer to trade",696,656,13,MINT if g.store_ready() else RED)
	for i in 6:
		var x=511+(i%2)*186
		var y=668+floori(i/2.0)*40
		var active=g.vendor==i
		var hot=Rect2(x,y,179,34).has_point(cursor)
		panel(x,y,179,34,GOLD if active or hot else LINE,Color("4b3822") if active else Color("101923"),4)
		art([3,28,13,34,30,10][i],x+5,y+4,26)
		label(g.VENDORS[i],x+38,y+23,14,GOLD if active else WHITE,-1)

func skill_index(p):
	for i in 5:
		if Rect2(510,650+29*i,371,27).has_point(p):
			return i
	return -1

func skill_panel():
	label("Hero abilities",512,635,21,GOLD,-1,TITLE)
	label(str(me.points)+" available",878,634,15,MINT if me.points>0 else DULL,1)
	for j in 5:
		var i=g.ROWS[me.choice][j] if j<4 else 4
		var y=650+29*j
		var rank=me.ranks[i]
		var maximum=20 if i!=3 else (4 if me.choice==4 else 3)
		var locked=g.required(me,i)>me.tier
		var hot=skill_index(cursor)==j or index_at(cursor,false)==j
		box(511,y,371,27,Color("4a3724") if hot else Color("0d131e"))
		glyph(talent_icon(i),515,y+2,23)
		label(g.KEYS[j]+"   "+g.TALENTS[me.choice][i],547,y+19,13,WHITE if hot or not locked else DULL,-1)
		label("Max" if rank==maximum else ("Level "+str(g.required(me,i)) if locked else "Rank "+str(rank+1)),872,y+19,13,DULL if locked else GOLD,1)

func skill_tip(col):
	var i=g.ROWS[me.choice][col] if col<4 else 4
	var rank=me.ranks[i]
	var cap=20 if i!=3 else (4 if me.choice==4 else 3)
	var next_rank=min(cap,rank+1)
	var info=g.DETAILS[me.choice][i] if i<4 else "Gain 4 points in the primary attribute."
	var detail="Permanent" if i==4 else ("Passive" if g.passive(me,i) else g.skill_key(me,i))
	if me.choice==0 and i==0:
		var stats=g.EDICT[next_rank-1]
		detail+="    %d damage    •    %d mana    •    %ds cooldown" % stats
	elif i==1 and me.choice in [0,5]:
		var effect=g.ENDURANCE[next_rank-1]
		detail+="    +%d%% move    •    +%d%% attack speed    •    900 range" % [roundi(effect[0]*100),roundi(effect[1]*100)]
	elif i==2 and me.choice==0:
		detail+="    %d heal    •    %d damage    •    %d mana    •    %ds cooldown" % [100+70*next_rank,75+50*next_rank,65+10*next_rank,g.RITES_CD]
	elif i==3 and me.choice==0:
		detail+="    %d damage    •    %.2fs stun    •    %d mana    •    %ds cooldown" % [100*next_rank,1.0+0.25*next_rank,g.BELL_COST[next_rank-1],g.BELL_CD[next_rank-1]]
	elif i==3 and me.choice==5:
		detail="Passive    •    Revives on a fatal hit"
	elif i==4:
		detail+="    +"+str(4*next_rank)+" total"
	else:
		detail+="    •    "+str(rank)+" / "+str(cap)+" learned"
	panel(886,464,536,117,GOLD,Color("090e1af9"))
	label(g.TALENTS[me.choice][i]+"    •    Rank "+str(next_rank),903,493,17,GOLD,-1)
	label("Max" if rank>=cap else "Requires level "+str(g.required(me,i)),1404,493,14,RED if me.tier<g.required(me,i) else MINT,1)
	label(info,903,529,15,WHITE,-1)
	label(detail,903,558,14,Color("a2c9ff"),-1)

func hud():
	box(0,596,1440,214,Color("23242f"))
	box(0,595,1440,2,BRASS)
	for i in range(36):
		box(i*40,597,38,6,Color("706962") if i%2==0 else Color("59545a"))
	frame(3,599,230,211)
	map_draw()
	frame(233,599,64,211)
	for i in 3:
		var y=626+i*54
		var hot=Rect2(244,y,42,39).has_point(cursor)
		panel(244,y,42,39,GOLD if hot else BRASS,Color("353343"),3)
		label(["+","–","F1"][i],265,y+26,18,GOLD,0,TITLE)
	frame(297,599,197,211)
	var selected=g.inspected if g.visible_unit(g.inspected) else me
	face(selected)
	frame(494,599,404,211)
	if g.mode==1:
		shop_stats()
	elif g.mode==2:
		skill_panel()
	else:
		unit_stats(selected)
	frame(898,599,188,211)
	var bag=selected if selected.kind=="hero" else me
	label("Inventory" if bag==me else bag.title+" gear",992,623,18,GOLD,0,TITLE)
	for i in 6:
		var p=slot_pos(i)
		var id=bag.slots[i]
		inset(p.x,p.y,49,49)
		if id>=0:
			art(g.ITEMS[id][1],p.x+1,p.y+1,47)
			if bag==me and g.ITEMS[id][16] in g.TELEPORT_ITEMS and me.tele_cd>0:
				box(p.x,p.y,49,49,Color("030916b0"))
				label(str(ceili(me.tele_cd)),p.x+24,p.y+31,19,WHITE)
			if id==g.aimed_item:
				draw_rect(Rect2(p.x-2,p.y-2,53,53),MINT,false,2.0)
			if g.ITEMS[id][15]==2:
				diamond(p+Vector2(40,9),6,GOLD)
		else:
			diamond(p+Vector2(24.5,24.5),15,Color("2a303d"))
			diamond(p+Vector2(24.5,24.5),11,Color("171b23"))
			label(str([7,8,4,5,1,2][i]),p.x+24,p.y+30,13,Color("7e889f"))
		if i==index_at(cursor,true):
			draw_rect(Rect2(p.x-1,p.y-1,51,51),GOLD,false,2.0)
	frame(1086,599,351,211)
	var hot=index_at(cursor,false)
	for i in 12:
		var p=button_pos(i)
		inset(p.x,p.y,56,54)
		var key=HOTKEYS[i]
		var badge=""
		var disabled=false
		if g.mode>0 and i==11:
			glyph(8,p.x+1,p.y+1,52)
			key="Back"
		elif g.mode==1:
			if i>=g.STOCK[g.vendor].size():
				continue
			var id=g.STOCK[g.vendor][i]
			var d=g.ITEMS[id]
			art(d[1],p.x+1,p.y+1,52)
			if d[15]==2:
				var row=g.recipe_for(id)
				if row.size()>0:
					art(g.ITEMS[row[0]][1],p.x+30,p.y+1,22)
			key=""
			badge=str(d[8])
			disabled=me.gold<d[8] or not g.store_ready()
		elif g.mode==2:
			if i>=5:
				continue
			var id=g.ROWS[me.choice][i] if i<4 else 4
			glyph(talent_icon(id),p.x+1,p.y+1,52)
			key=g.KEYS[i]
			var cap=20 if id!=3 else (4 if me.choice==4 else 3)
			badge="Max" if me.ranks[id]>=cap else ("Lv "+str(g.required(me,id)) if g.required(me,id)>me.tier else "+"+str(me.ranks[id]+1))
			disabled=g.required(me,id)>me.tier or me.points<=0 or me.ranks[id]>=cap
		elif selected!=me:
			if i==0:
				portrait(me.choice,p+Vector2(27,26),50)
				key="F1"
			else:
				continue
		elif i<8:
			if i in [5,6]:
				continue
			order_icon(i,p)
			if i==7 and me.points>0:
				badge=str(me.points)
		else:
			var id=g.ROWS[me.choice][i-8]
			if me.ranks[id]==0:
				continue
			glyph(talent_icon(id),p.x+1,p.y+1,52)
			badge=str(me.ranks[id])
			var remaining=g.cooldown(me,id)
			if remaining>0:
				box(p.x,p.y,55,53,Color("030916c0"))
				label(str(ceili(remaining)),p.x+27,p.y+36,21,WHITE)
			elif not g.passive(me,id) and me.mana<g.ability_cost(me,id):
				box(p.x,p.y,55,53,Color("070c275e"))
				box(p.x+2,p.y+50,30,2,Color("66a9ff"))
			if g.pending==id:
				draw_rect(Rect2(p.x-2,p.y-2,60,58),MINT,false,2.4)
		if disabled:
			box(p.x,p.y,55,53,Color("0607169e"))
		if i==hot or (a.order==1 and i==0) or (a.order==2 and i==3) or (a.order==3 and i==4) or (i==7 and me.points>0 and g.mode==0 and selected==me):
			draw_rect(Rect2(p.x-1,p.y-1,58,56),GOLD,false,2.0)
		if key!="":
			box(p.x,p.y,9+len(key)*7,16,Color("101216e8"))
			label(key,p.x+4,p.y+13,12,GOLD,-1)
		if badge!="":
			box(p.x+47-7*len(badge),p.y+37,8+7*len(badge),17,Color("070a0cf2"))
			label(badge,p.x+51,p.y+50,12,RED if disabled and g.mode==1 else GOLD,1)

# Keep the command positions fixed as the hero learns new ranks.
func order_icon(i,p):
	var c=p+Vector2(27,27)
	var tone=[Color("69d7ab"),Color("ff745b"),Color("efc35e"),Color("fa8360"),Color("62c8f2"),GOLD,GOLD,GOLD][i]
	box(p.x+1,p.y+1,53,51,Color("0d1522"))
	for j in range(7,0,-1):
		disk(c,3.6*j,Color(tone,0.043))
	var ink=Color("0c1626")
	if i==0:
		for off in [8,-4]:
			var a1=c+Vector2(-14,off+7)
			var a2=c+Vector2(0,off-5)
			var a3=c+Vector2(14,off+7)
			line(a1,a2,ink,9)
			line(a2,a3,ink,9)
			line(a1,a2,tone,5)
			line(a2,a3,tone,5)
	elif i==1:
		var pts=[]
		for j in 8:
			pts.append(c+Vector2.from_angle((j+0.5)*PI/4)*18)
		poly(pts,tone)
		box(c.x-11,c.y-3,22,6,ink)
	elif i==2:
		poly([c+Vector2(-16,-10),c+Vector2(0,-16),c+Vector2(16,-10),c+Vector2(13,7),c+Vector2(0,18),c+Vector2(-13,7)],tone)
		poly([c+Vector2(-12,-7),c+Vector2(0,-12),c+Vector2(12,-7),c+Vector2(9,5),c+Vector2(0,13),c+Vector2(-9,5)],ink)
		box(c.x-3,c.y-8,6,17,GOLD)
	elif i==3:
		glyph(4,p.x+1,p.y+1,52)
	elif i==4:
		for side in [-1,1]:
			var angle=PI if side==1 else 0
			draw_arc(c,14,angle+0.24,angle+2.74,20,tone,3.6,true)
			poly([c+Vector2(18,2)*side,c+Vector2(7,6)*side,c+Vector2(15,12)*side],tone)
	else:
		box(c.x-6,c.y-17,12,34,ink)
		box(c.x-17,c.y-6,34,12,ink)
		box(c.x-4,c.y-15,8,30,tone)
		box(c.x-15,c.y-4,30,8,tone)

func target_indicator():
	var aim=g.pending
	if me.channel>0 and g.valid_port(me.port):
		var dest=projected(me.port.pos)
		ground_ring(dest,(140+12*sin(8*t))*a.zoom,LILAC,2)
		ground_ring(dest,108*a.zoom,MINT,2)
		for j in 6:
			var pt=dest+Vector2.from_angle(t*2+j*PI/3)*53
			line(pt,pt-Vector2(0,44+22*sin(j+t*6)),Color("bdeaff99"),2)
		panel(525,80,390,51,LILAC)
		label("Teleporting to "+me.port.title+"    •    %.1fs" % me.channel,720,103,15,WHITE)
		bar(544,113,352,7,1-me.channel/g.TELEPORT_TIME,LILAC)
	elif aim>=0:
		panel(405,72,630,52,GOLD)
		label(g.cast_name(me,aim),720,93,16,GOLD)
		label(g.prompt(me,aim)+"    •    Right-click or Esc to cancel",720,114,14,WHITE)
		var distance=g.cast_range(me,aim)
		if distance>0:
			ground_ring(projected(me.pos),distance*a.zoom,Color("8eeeff96"),1.7)
		if cursor.y>43 and cursor.y<595:
			var ok=g.target_ok(me,aim,hover)
			var tint=MINT if ok else RED
			ring(cursor,12,tint,1.7)
			for j in 4:
				var v=Vector2.from_angle(j*PI*0.5)
				line(cursor+v*7,cursor+v*18,tint,1.7)
			if hover!=null:
				ground_ring(projected(hover.pos),a.zoom*(125 if hover.kind in ["tower","core"] else 78),tint,2.6)
	elif a.order>0:
		panel(488,78,464,35,GOLD)
		label(["","Move","Attack","Patrol"][a.order]+"    •    Choose a destination    •    Esc cancels",720,101,15,GOLD)
	elif me.queued>=0:
		panel(526,77,388,34,LINE)
		label("Moving into range    •    "+(g.TALENTS[me.choice][me.queued] if me.queued<4 else "Staff of Fire"),720,100,15,MINT)

func pan_camera(dt,direction):
	if a.drafting or a.paused or a.game.winner>=0:
		return
	var p=a.pointer
	var edge=Vector2.ZERO
	if p.x>=0 and p.x<1440 and p.y>=0 and p.y<810:
		edge=Vector2(-1 if p.x<13 else (1 if p.x>=1427 else 0),-1 if p.y<11 else (1 if p.y>=799 else 0))
		if a.drag_map:
			a.locked=false
			a.camera_center=(p.clamp(Vector2(16,612),Vector2(220,796))-OFFSET_MINI)*(32.0/0.3)-OFFSET
			edge=Vector2.ZERO
	var scroll=(direction+edge).normalized()
	if scroll.length()>0:
		a.locked=false
		a.camera_center=a.camera_center+scroll*1220*minf(0.06,dt)/a.zoom
	if a.game.camera_jump:
		a.game.camera_jump=false
		a.locked=true
	if not a.locked:
		var border=Vector2(720/a.zoom,348/a.zoom)
		a.camera_center=a.camera_center.clamp(Vector2(-12288,-9856)+border,Vector2(9472,9856)-border)

func item_card(id,buying):
	var d=g.ITEMS[id]
	var row=g.recipe_for(id)
	var h=122+row.size()*8
	if row.size()>0:
		h+=36+row[1].size()*23
	var y=584-h
	panel(869,y,552,h,GOLD,Color("090e1af9"))
	art(d[1],884,y+15,49)
	label(d[0],946,y+35,18,GOLD,-1,TITLE)
	var price="Cost   "+str(d[8])+" gold" if buying else ("Sell   "+str(floori(d[8]*0.5))+" gold" if g.mode==1 else "Inventory")
	label(price,946,y+58,14,RED if buying and d[8]>me.gold else WHITE,-1)
	var line1=d[7]
	if row.size()>0:
		line1=g.ITEMS[row[0]][7]
	label(line1,886,y+86,12 if len(line1)>60 else 14,WHITE,-1)
	if row.size()>0:
		label("Required components",886,y+115,15,GOLD,-1)
		var line_idx=0
		for req in row[1]:
			if req==id:
				continue
			var have=req in me.slots
			var baseline=y+141+line_idx*23
			art(g.ITEMS[req][1],887,baseline-15,18)
			label(g.ITEMS[req][0],916,baseline,13,MINT if have else WHITE,-1)
			label("Owned" if have else g.merchant_for(req),1399,baseline,13,MINT if have else GOLD,1)
			line_idx+=1
	label(("Click to buy the scroll    •    Combines once all parts are held" if row.size()>0 else "Click to purchase") if buying else ("Right-click to sell" if g.mode==1 else "Left-click to use    •    Right-click to drop"),886,584-13,13,DULL,-1)

func tooltip(item):
	if g.mode==2 and skill_index(cursor)>=0:
		skill_tip(skill_index(cursor))
		return
	var bag=index_at(cursor,true)
	var cmd=index_at(cursor,false)
	if bag>=0:
		var owner=g.inspected if g.inspected!=null and g.inspected.kind=="hero" else me
		if owner.slots[bag]>=0:
			item_card(owner.slots[bag],false)
		return
	if cmd>=0:
		if g.mode==1:
			if cmd<g.STOCK[g.vendor].size():
				item_card(g.STOCK[g.vendor][cmd],true)
			return
		if g.mode==2 and cmd<5:
			skill_tip(cmd)
			return
		if g.mode==0 and (g.inspected==null or g.inspected==me):
			if cmd>=8:
				var skill=g.ROWS[me.choice][cmd-8]
				if me.ranks[skill]<=0:
					return
				var name=g.TALENTS[me.choice][skill]
				var cost="Passive" if g.passive(me,skill) else str(g.ability_cost(me,skill))+" mana"
				var accent=LILAC if not g.passive(me,skill) and me.mana<g.ability_cost(me,skill) else GOLD
				tip(900,505,name+" ("+HOTKEYS[cmd]+")    •    "+cost,g.DETAILS[me.choice][skill],accent)
			elif cmd not in [5,6]:
				tip(900,505,ORDERS[cmd]+" ("+HOTKEYS[cmd]+")",ORDER_TIPS[cmd],GOLD)
		return
	if cursor.y>=595 or cursor.y<42:
		return
	if item!=null:
		tip(900,505,g.ITEMS[item.item][0],g.ITEMS[item.item][7],GOLD)
	elif hover!=null and hover!=me and hover!=g.inspected:
		var desc="Left-click to inspect    •    Right-click to attack"
		if hover.kind=="shop":
			desc="Left-click to browse this shop"
		elif hover.team==0:
			desc="Left-click to inspect this ally"
		tip(900,505,hover.title,desc,GOLD)

func tip(x,y,heading,detail,accent):
	var w = maxf(285,maxf(UI.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x,UI.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+40)
	x = clampf(x,10,1430-w)
	panel(x,y,w,70,accent,Color("08191bfa"))
	label(heading,x+17,y+26,17,accent,-1)
	label(detail,x+17,y+52,15,WHITE,-1)

func shade():
	box(0,0,1440,810,Color("020d12be"))


func button(y,caption):
	var hot = Rect2(601,y,238,51).has_point(cursor)
	panel(601,y,238,51,GOLD,Color("215147") if hot else Color("143833"),9)
	label(caption,720,y+33,18,WHITE)

func pause_menu():
	shade()
	panel(455,250,530,309,GOLD)
	label("Practice paused" if a.practice else "Hunt paused",720,315,38,GOLD,0,TITLE)
	label("Next wave in %ds    •    %d camps cleared" % [ceili(g.next_wave),me.clears],720,356,17,DULL)
	button(376,"Resume   /   Esc")
	button(442,"New match   /   R")
	label("T   Horde bot match      •      C   Matchup" if a.practice else "T   Solo practice      •      C   Matchup",720,531,14,DULL)

func results():
	shade()
	panel(383,154,674,490,GOLD,Color("0a1b1efa"),22)
	label(["Victory","Defeat","Draw"][g.winner],720,225,47,[MINT,RED,GOLD][g.winner],0,TITLE)
	var reason = "Keep destroyed"
	if g.cores[0].hp>0 and g.cores[1].hp>0:
		reason = "Time limit   •   Higher keep health wins"
		if g.cores[0].hp==g.cores[1].hp:
			reason = "Time limit   •   Equal keep health and clears" if g.winner==2 else "Time limit   •   Camp clears broke the tie"
	label(reason,720,265,17,WHITE)
	line(Vector2(430,289),Vector2(1010,289),LINE)
	var s = g.stats
	var rows = [["Keep HP    /    Alliance vs Horde","%d    /    %d" % [g.cores[0].hp,g.cores[1].hp]],
		["Camp clears    /    Alliance vs Horde","%d    /    %d" % [g.team_clears(0),g.team_clears(1)]],
		["Time in boss fights","%.1f seconds" % s.boss_time],
		["Elite drops    /    Rolls","%d    /    %d" % [s.attempts-s.misses,s.attempts]],
		["Kills    /    Deaths","%d    /    %d" % [s.kills,s.deaths]]]
	for i in rows.size():
		label(rows[i][0],440,327+i*40,17,DULL,-1)
		label(rows[i][1],1000,327+i*40,18,WHITE,1)
	button(538,"Hunt again   /   R")
	label("C    Matchup screen",720,620,15,DULL)

# Shared across native and offline players. Inputs use logical viewport coordinates.
func action(i):
	var game=a.game
	var player=game.player_hero()
	if game.mode>0:
		if i==11:
			game.close_panel()
		elif game.mode==1 and i<game.STOCK[game.vendor].size():
			if game.trade(game.STOCK[game.vendor][i]):
				a.started=true
		elif game.mode==2 and i<5:
			game.order("learn",{"skill":game.ROWS[player.choice][i] if i<4 else 4})
		return
	if game.inspected!=null and game.inspected!=player:
		if i==0:
			hotkey("f1")
		return
	if i>=8:
		var skill=game.ROWS[player.choice][i-8]
		if player.ranks[skill]>0 and not game.passive(player,skill):
			a.order=0
			if game.begin_cast(skill) and game.pending<0:
				a.started=true
		return
	if i in [5,6]:
		return
	game.cancel_aim()
	if i==0:
		a.order=1
	elif i==1 or i==2:
		a.order=0
		game.order("stop",{"hold":i==2})
	elif i==3:
		a.order=2
	elif i==4:
		a.order=3
	elif i==7:
		hotkey("o")

func hotkey(code):
	var game=a.game
	var player=game.player_hero()
	if code=="escape":
		if game.pending>=0 or a.order>0:
			game.cancel_aim()
		elif game.mode!=0 or game.inspected!=null:
			game.close_panel()
		elif player.queued>=0 or player.channel>0:
			game.order("stop")
		else:
			return false
		a.order=0
		game.notice_time=0
		return true
	if code=="f1":
		game.close_panel()
		game.cancel_aim()
		a.locked=true
		a.order=0
	elif code=="k" or code=="o":
		var active=game.mode==2
		game.close_panel()
		game.cancel_aim()
		if not active:
			game.mode=2
		a.order=0
	elif code=="l" and a.practice:
		game.xp_gain(player,game.need(player))
	elif code=="g" and a.practice:
		player.gold+=50000
		game.tell("Practice    •    +50000 gold")
	elif code=="r" and game.mode==1 and game.vendor==0:
		action(1)
	elif game.mode==2 and code in ["z","x","c","v","b"]:
		action({"z":0,"x":1,"c":2,"v":3,"b":4}[code])
	elif code in ["z","x","c","v"]:
		var col={"z":0,"x":1,"c":2,"v":3}[code]
		var id=game.ROWS[player.choice][col]
		if player.ranks[id]>0 and not game.passive(player,id):
			game.close_panel()
			action(col+8)
	elif code in ["m","s","h","a","p"]:
		game.close_panel()
		action({"m":0,"s":1,"h":2,"a":3,"p":4}[code])
	else:
		return false
	return true

func issue(p,mini):
	var point=(p-OFFSET_MINI)*(32.0/0.3)-OFFSET if mini else a.world(p)
	g.close_panel()
	a.started=true
	if a.order==3:
		g.patrol_to(point)
	elif a.order==1 or mini:
		g.order("move",{"to":point,"attack":a.order==2})
		g.fx("ring",g.nav.snap(point),Vector2(85,0),RED if a.order==2 else MINT,0.42)
	else:
		g.manual_move(point,a.zoom,a.order==2)
	a.order=0

func bag_action(slot,right):
	var game=a.game
	if game.inspected!=null and game.inspected.kind=="hero" and not game.is_player(game.inspected):
		return
	a.order=0
	if game.mode==1 and right:
		game.sell(slot)
	else:
		game.inventory(slot,right)

func click(p,right):
	a.pointer=p
	g=a.game
	me=g.player_hero()
	if a.drafting:
		if Rect2(388,635,296,60).has_point(p):
			a.practice=not a.practice
			a.reset()
		elif Rect2(712,635,338,60).has_point(p):
			a.drafting=false
		return
	if a.game.winner>=0:
		if Rect2(601,538,238,51).has_point(p):
			a.reset()
		return
	if a.paused:
		if Rect2(601,442,238,51).has_point(p):
			a.reset()
		else:
			a.paused=false
		return
	if right and (a.order>0 or g.pending>=0):
		hotkey("escape")
		return
	if p.y<=42:
		if p.x<=120:
			a.paused=true
		elif p.x<=234:
			a.muted=not a.muted
		elif p.x>=1085 and p.x<1190:
			hotkey("o")
		return
	if Rect2(8,53,76,81).has_point(p):
		hotkey("f1")
		return
	if Rect2(298,602,195,206).has_point(p):
		if g.inspected!=null:
			a.locked=false
			a.camera_center=g.inspected.pos
		else:
			a.locked=true
		return
	if p.y>=596:
		if g.mode==2 and skill_index(p)>=0:
			action(skill_index(p))
			return
		if g.mode==1:
			for i in 6:
				if Rect2(511+(i%2)*186,668+floori(i/2.0)*40,179,34).has_point(p):
					g.open_store(i)
					return
		if Rect2(16,612,204,185).has_point(p):
			var point=(p-OFFSET_MINI)*(32.0/0.3)-OFFSET
			if right or a.order>0:
				issue(p,true)
			else:
				a.locked=false
				a.drag_map=true
				a.camera_center=point
			return
		if Rect2(240,623,50,162).has_point(p):
			var idx=int((p.y-623)/54)
			if idx<=1:
				a.zoom=clampf(a.zoom+(0.06 if idx==0 else -0.06),0.32,0.94)
			else:
				hotkey("f1")
			return
		var slot=index_at(p,true)
		var cmd=index_at(p,false)
		if slot>=0:
			bag_action(slot,right)
		elif cmd>=0 and not right:
			action(cmd)
		return
	if p.x<0 or p.x>1440:
		return
	var point=a.world(p)
	if g.pending>=0:
		if g.choose_target(point,g.inspect_at(point,a.zoom)):
			a.started=true
	elif not right and a.order==0:
		g.select(point,a.zoom)
	else:
		issue(p,false)
