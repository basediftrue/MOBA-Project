extends Node2D
## Select Arena in the Scene dock. Change the values below in the Inspector.
## Press F5 to play, then F8 to stop and try a different set of numbers.

@export_group("Jungle")
@export_range(3.0,90.0,1.0) var boss_respawn_seconds: float = 48
@export_group("Match")
@export var enable_rival: bool = true
## Heroes on each side. Only the first hero on your team is yours.
@export_range(1,5,1) var heroes_per_team: int = 1
## On: bots play the other seats (demo and testing). Off: the other seats
## stand still until online play can give them orders.
@export var bots_fill_seats: bool = true
@export_range(6.0,90.0,1.0) var wave_interval_seconds: float = 45
## How far heroes see. The original map uses 1800. Trees still block sight.
@export_range(600,1800,50) var hero_sight: int = 1800
## Zero gives a fresh random sequence. Any other value repeats it.
@export var random_seed: int = 0

const Rules = preload("res://scripts/rules.gd")
const Audio = preload("res://scripts/sound.gd")
var game
var sound
var started = false
var paused = false
var pointer = Vector2(-1,-1)
var animation_time = 0.0
var muted = false
var practice = false
var chosen = 0
var drafting = true
var zoom = 0.54
var locked=true
var order=0
var stage = preload("res://scripts/scene3d.gd").new()
var camera_center = Vector2(-7360,16)
var drag_map = false

func _ready():
	$MapPreview.hide()
	add_child(stage)
	sound = Audio.new()
	add_child(sound)
	reset()

func reset():
	if game != null:
		game.release_targets()
	drag_map = false
	locked=true
	order=0
	camera_center = Vector2(-7360,16)
	game = Rules.new({"selected":chosen,
		"elite_respawn":boss_respawn_seconds, "wave_interval":wave_interval_seconds,
		"seed":random_seed, "rival_enabled":enable_rival and not practice,
		"team_size":heroes_per_team, "bots":bots_fill_seats, "hero_sight":hero_sight})
	paused = false
	started = false
	animation_time = 0.0

func _exit_tree():
	if game != null:
		game.release_targets()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_MOUSE_EXIT]:
		drag_map=false
		pointer=Vector2(-1,-1)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and game != null and game.winner == -1:
		paused = true

func movement():
	if not Input.is_key_pressed(KEY_SHIFT):
		return Vector2.ZERO
	return Vector2.ZERO if not (
		Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S)
		or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D)) else Vector2(
		int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized()

func _physics_process(dt):
	if game.winner >= 0 or paused or drafting:
		return
	animation_time += dt
	if not started:
		game.notice_time-=dt
	game.move_vector = movement()
	if game.move_vector != Vector2.ZERO:
		started = true
	if started:
		game.step(dt)
		for effect in game.sounds:
			if not muted:
				sound.play_effect(effect)
		game.sounds.clear()

func _process(_dt):
	pointer = get_local_mouse_position()
	if not drafting and not paused and get_window().has_focus():
		$Battlefield.pan_camera(_dt,Input.get_vector("ui_left","ui_right","ui_up","ui_down"))
	if locked:
		camera_center = game.player_hero().pos
	$Battlefield.prepare()
	$Battlefield.queue_redraw()

func world(p):
	return camera_center+Vector2((p.x-720)/zoom,(p.y-315)/(zoom*0.8))

func choose(which):
	chosen = which
	reset()

func _input(event):
	if game == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if drafting:
			if event.keycode==KEY_T:
				practice=not practice
				reset()
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
				drafting=false
			return
		if event.keycode==KEY_F11:
			var full = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		if paused or game.winner>=0:
			if event.keycode==KEY_C:
				drafting=true
				reset()
			elif event.keycode==KEY_T:
				practice=not practice
				reset()
			elif event.keycode==KEY_R:
				reset()
			elif event.keycode in [KEY_F10,KEY_ESCAPE]:
				paused=false
			return
		if event.keycode==KEY_ESCAPE:
			if not $Battlefield.hotkey("escape"):
				paused=true
			return
		if event.keycode==KEY_F10:
			paused=true
			return
		if event.shift_pressed and event.keycode in [KEY_W,KEY_A,KEY_S,KEY_D]:
			return
		if game.mode==2 and event.keycode>=KEY_1 and event.keycode<=KEY_5:
			$Battlefield.action(event.keycode-KEY_1)
			return
		var slot=[KEY_KP_7,KEY_KP_8,KEY_KP_4,KEY_KP_5,KEY_KP_1,KEY_KP_2].find(event.keycode)
		if slot>=0:
			$Battlefield.bag_action(slot,false)
			return
		var code="f1" if event.keycode==KEY_F1 else OS.get_keycode_string(event.keycode).to_lower()
		$Battlefield.hotkey(code)
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		drag_map=false
	if event is InputEventMouseButton and event.pressed and not drafting:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			zoom=minf(0.94,zoom+0.06)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			zoom=maxf(0.32,zoom-0.06)

	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		$Battlefield.click(get_local_mouse_position(),event.button_index==MOUSE_BUTTON_RIGHT)
