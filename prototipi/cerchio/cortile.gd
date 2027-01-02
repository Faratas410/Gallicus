extends Node2D

const Rules = preload("res://duello.gd")
const C := Vector2(640, 369)
const S := Vector2(1.09, 0.755)
const INK := Color("33212a")
const PAPER := Color("fff0cb")
const BLUE := Color("3dd1ca")
const RED := Color("ff754e")
const MOVE_POSE_MIN := 0.12
var _player_step := Vector2.ZERO
var _rival_step := Vector2.ZERO
var _player_stride := 0.0
var _rival_stride := 0.0
var _inherited_ready := Vector2.ZERO
var game = Rules.new()
var clock := 0.0
var paused := false
var pending_push := false
var pending_dodge := false
var pending_crow := false
var song_flash := 0.0
var toss_time := 0.0
var toss_from := Vector2.ZERO
const GOLD := Color("ffce54")
const VIOLET := Color("e6a4ff")
const MUTED := Color("b89f96")
const TIPS := ["Attiralo al bordo, scarta al segnale!", "Scarta di lato, spingi quando frena!", "Finta, poi due attacchi: cambia direzione!", "Carica a uncino: evita la curva dorata!", "Si sposta di lato: aspetta il segnale!", "Due attacchi: il secondo curva!"]
var particles := []
var shake := 0.0
var sounds := {}
signal audio_started(kind: String)
const SOUND_KEYS := ["push","slide","smash","block","scratch","rush","lock","point","feint","cheer","breath","sing","coin","lost","fondo_mulino","fondo_porto","passo_terra_a","passo_terra_b","passo_legno_a","passo_legno_b","scelta","rivincita"]
var voices := {}
var ambience := {}
var ambience_gain := {"fondo_mulino":0.0,"fondo_porto":0.0}
var ambience_target := ""
var step_distance := 0.0
var step_time := 0.0
var step_next := false
var choice_last := -1.0
var muted := false
var pad := false
var font := SystemFont.new()
var cheer_until := 0.0
const Book = preload("res://albo.gd")
var album_path := "user://mulino.cfg"
var floor_art: Node2D
var calm := false # Session only, never saved.
# Visual-only elapsed time on the planted recovery pose.
var _me_settle := 1.0
var _rival_settle := 1.0
const SETTLE_TIME := 0.18
const ART_ME = preload("res://art/player.png")
const ART_BRUNO = preload("res://art/bruno.png")
const ART_MILL = preload("res://art/mulino.png")
const Roster = preload("res://roster.gd")
var roster := {} # Stage int -> validated art; missing means procedural.
var porto: Texture2D = null
# Exact order of authored poses, no interpolated motion.
enum Pose { IDLE, RUN_A, RUN_B, WINDUP, CHARGE, DODGE, RECOIL, SING, WIN }
# Screen px per source px, one value per character.
const ME_PX := 0.30
const BRUNO_PX := 0.37
# Measured original atlas regions and planted foot pivots, absolute sheet pixels.
const ME_RECTS := [
	Rect2(28,35,355,351),
	Rect2(443,68,375,317),
	Rect2(865,60,359,325),
	Rect2(30,479,350,298),
	Rect2(429,510,416,269),
	Rect2(865,452,327,327),
	Rect2(33,856,330,355),
	Rect2(429,851,321,360),
	Rect2(845,846,375,367)]
const ME_FEET := [
	Vector2(228,380),
	Vector2(646,379),
	Vector2(995,379),
	Vector2(202,771),
	Vector2(593,773),
	Vector2(1087,773),
	Vector2(224,1205),
	Vector2(624,1205),
	Vector2(1046,1207)]
const BRUNO_RECTS := [
	Rect2(26,30,352,361),
	Rect2(435,68,388,321),
	Rect2(850,67,382,319),
	Rect2(14,468,372,314),
	Rect2(418,496,415,283),
	Rect2(842,456,381,326),
	Rect2(27,847,355,376),
	Rect2(424,853,367,370),
	Rect2(844,847,387,376)]
const BRUNO_FEET := [
	Vector2(239,385),
	Vector2(689,383),
	Vector2(1116,380),
	Vector2(200,776),
	Vector2(583,773),
	Vector2(1085,776),
	Vector2(229,1217),
	Vector2(630,1217),
	Vector2(1046,1217)]

func _ready() -> void:
	game.book.load_from(album_path)
	var art: Dictionary = Roster.load_all()
	roster = art.rivals
	porto = art.porto
	font.font_names = PackedStringArray(["Segoe UI", "Arial"])
	font.font_weight = 800
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	floor_art = Node2D.new()
	floor_art.z_index = -1
	add_child(floor_art)
	floor_art.draw.connect(_yard)
	game.effect.connect(_effect)
	for kind: String in SOUND_KEYS:
		var stream := load("res://audio/cerchio/"+kind+".wav") as AudioStreamWAV
		if stream == null:
			push_error("Missing original Sound cue: "+kind)
			continue
		if kind.begins_with("fondo_"):
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = 528000 if kind=="fondo_mulino" else 672000
		else:
			stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
		sounds[kind] = stream
	for kind in ["fondo_mulino","fondo_porto"]:
		if sounds.has(kind):
			var player := AudioStreamPlayer.new()
			player.stream = sounds[kind]
			player.volume_db = -80.0
			add_child(player)
			ambience[kind] = player
	_update_ambience(0.0)

func _reset_steps() -> void:
	step_distance = 0.0
	step_time = 0.0
	step_next = false

func _apply_audio_state() -> void:
	for player in voices.values():
		if is_instance_valid(player):
			if muted:
				player.stop()
				player.queue_free()
			else:
				player.stream_paused = paused
	if muted:
		voices.clear()
		_reset_steps()
	for kind in ambience:
		var player: AudioStreamPlayer = ambience[kind]
		player.stream_paused = paused
		player.volume_db = -80.0 if muted else linear_to_db(maxf(0.0001,ambience_gain[kind]))

func _update_ambience(dt: float) -> void:
	var target := "fondo_porto" if game.harbor else "fondo_mulino"
	if target != ambience_target:
		ambience_target = target
		if ambience.has(target) and not ambience[target].playing:
			ambience[target].play()
			audio_started.emit(target)
	for kind in ambience:
		var player: AudioStreamPlayer = ambience[kind]
		var goal := 1.0 if kind == target else 0.0
		ambience_gain[kind] = move_toward(float(ambience_gain[kind]),goal,dt/0.2)
		player.volume_db = -80.0 if muted else linear_to_db(maxf(0.0001,ambience_gain[kind]))
		if kind != target and ambience_gain[kind] <= 0.0 and player.playing:
			player.stop()

func _choice_audio() -> void:
	if clock-choice_last >= 0.1:
		choice_last = clock
		_play("scelta",1,0)

func _walk_audio(dt: float, dir: Vector2, before: Vector2, was_walk: bool) -> void:
	if muted or not was_walk or game.phase!=Rules.Phase.PLAY or game.move!=Rules.Move.WALK or dir.is_zero_approx() or game.impulse.length_squared()>1.0:
		_reset_steps()
		return
	var distance: float = (game.player-before).dot(dir.normalized())
	if distance <= 0.0 or distance > Rules.RUN*dt+0.1:
		_reset_steps()
		return
	step_distance += distance
	step_time += dt
	if step_distance >= 50.0 and step_time >= 0.242:
		step_distance = 0.0
		step_time = 0.0
		if voices.has("lock") and is_instance_valid(voices["lock"]) and voices["lock"].playing:
			return
		_play(("passo_legno_" if game.harbor else "passo_terra_")+("b" if step_next else "a"),1,0)
		step_next = not step_next

func _effect(kind: String, at: Vector2, direction: Vector2) -> void:
	if kind in ["sing","smash","point"]:
		cheer_until = clock + (1.45 if kind=="point" else 0.58)
	if kind=="point":
		_play("cheer",1,0)
	if kind == "sing":
		song_flash = 0.48
	if kind == "coin" and game.bet == Rules.Bet.OPEN:
		toss_time = 0.42
		toss_from = screen(at) - Vector2(0,66)
	if not muted:
		_play(kind,1,0)
	if kind == "smash" or kind == "point":
		shake = 0.12
	if kind == "push":
		return
	var origin := screen(at)
	if kind == "smash":
		origin = screen(game.player.lerp(game.rival,0.5)) - Vector2(0,16)
	var burst := kind in ["smash","point"]
	for i in (20 if burst else 7):
		var v := direction.rotated(randf_range(-1.6,1.6)) * randf_range(45,305)
		particles.append([origin,v * (1 if burst else -0.5),randf_range(0.17,0.43),burst])

func _play(kind: String, pitch: float, volume: float) -> void:
	if muted or paused or not sounds.has(kind): return
	if kind=="lock":
		for key in ["passo_terra_a","passo_terra_b","passo_legno_a","passo_legno_b"]:
			if voices.has(key) and is_instance_valid(voices[key]):
				voices[key].stop()
				voices[key].queue_free()
				voices.erase(key)
	# One voice per named source; a new genuine event replaces that source only.
	if voices.has(kind) and is_instance_valid(voices[kind]):
		voices[kind].stop()
		voices[kind].queue_free()
	var sound := AudioStreamPlayer.new()
	sound.stream = sounds[kind]
	sound.pitch_scale = pitch
	sound.volume_db = volume
	add_child(sound)
	voices[kind] = sound
	sound.finished.connect(func():
		if voices.get(kind)==sound: voices.erase(kind)
		sound.queue_free())
	sound.play()
	audio_started.emit(kind)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and game.phase == Rules.Phase.PLAY:
		paused = true
		_apply_audio_state()
		pending_dodge = false
		pending_push = false
		pending_crow = false

func _input(e: InputEvent) -> void:
	var key := 0
	if e is InputEventKey and e.pressed and not e.echo:
		key = e.keycode
		pad = false
	elif e is InputEventJoypadButton and e.pressed:
		pad = true
		if paused and e.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			key = KEY_M if e.button_index == JOY_BUTTON_LEFT_SHOULDER else KEY_N
		else:
			key = {JOY_BUTTON_A:KEY_J, JOY_BUTTON_B:KEY_K, JOY_BUTTON_START:KEY_ESCAPE, JOY_BUTTON_Y:KEY_R, JOY_BUTTON_X:KEY_L, JOY_BUTTON_DPAD_RIGHT:KEY_2, JOY_BUTTON_DPAD_LEFT:KEY_1, JOY_BUTTON_DPAD_UP:KEY_3, JOY_BUTTON_RIGHT_SHOULDER:KEY_F, JOY_BUTTON_LEFT_SHOULDER:KEY_Q, JOY_BUTTON_DPAD_DOWN:KEY_4, JOY_BUTTON_BACK:KEY_E}.get(e.button_index,0)
	else:
		return
	if key == KEY_M:
		muted = not muted
		_apply_audio_state()
		return
	if key == KEY_N:
		calm = not calm
		return
	if key == KEY_ESCAPE or key == KEY_P:
		paused = not paused
		_apply_audio_state()
		pending_dodge = false
		pending_push = false
		pending_crow = false
		return
	if paused:
		return
	if game.phase==Rules.Phase.READY:
		if key==KEY_Q:
			if game.coins > 0:
				game.promise = (game.promise+1)%Rules.TERMS.size()
				_choice_audio()
			return
		if key==KEY_E and not game.practice:
			var old_style: int = game.book.style
			game.book.cycle()
			if old_style != game.book.style: _choice_audio()
			return
	if key == KEY_F:
		game.buy_stride()
		return
	if key in [KEY_R,KEY_1,KEY_2,KEY_3,KEY_4] or (game.phase == Rules.Phase.END and key in [KEY_ENTER,KEY_SPACE,KEY_J]):
		var next_from_end: bool = game.phase==Rules.Phase.END and key in [KEY_R,KEY_ENTER,KEY_SPACE,KEY_J]
		var inherited := _read_direction()
		match key:
			KEY_1,KEY_2: game.start_day(key==KEY_2)
			KEY_4:
				if not game.start_port(): return
			KEY_3: game.start_day(true,Rules.Rival.MORO)
			KEY_R:
				if game.phase==Rules.Phase.END: game.next_match()
				else: game.restart()
			_: game.next_match()
		_inherited_ready = inherited
		for axis_index in 2:
			if absf(_inherited_ready[axis_index]) < 0.18:
				_inherited_ready[axis_index] = 0.0
		_player_step = Vector2.ZERO
		_rival_step = Vector2.ZERO
		_player_stride = 0.0
		_rival_stride = 0.0
		floor_art.queue_redraw()
		_reset_steps()
		_update_ambience(0.0)
		if next_from_end and game.phase==Rules.Phase.READY: _play("rivincita",1,0)
		cheer_until = 0
		particles.clear()
		shake = 0
		song_flash = 0
		toss_time = 0
		pending_dodge = false
		pending_push = false
		pending_crow = false
		return
	if key == KEY_L:
		pending_crow = true
	if key in [KEY_J,KEY_SPACE]:
		pending_push = true
	if key in [KEY_K,KEY_SHIFT]:
		pending_dodge = true

func held(a: int,b: int) -> int:
	return int(Input.is_key_pressed(a) or Input.is_key_pressed(b))

func _read_direction() -> Vector2:
	var dir := Vector2(held(KEY_D,KEY_RIGHT)-held(KEY_A,KEY_LEFT),held(KEY_S,KEY_DOWN)-held(KEY_W,KEY_UP))
	var devices := Input.get_connected_joypads()
	if not devices.is_empty():
		var id := devices[0]
		var stick := Vector2(Input.get_joy_axis(id,JOY_AXIS_LEFT_X),Input.get_joy_axis(id,JOY_AXIS_LEFT_Y))
		if stick.length() > 0.23:
			dir = stick
			pad = true
	return dir


func _ready_direction(dir: Vector2) -> Vector2:
	# Quarantena solo per le componenti tenute durante la conferma.
	# Un asse nuovo, il verso opposto o un gesto distinto restano utilizzabili subito.
	for axis_index in 2:
		if is_zero_approx(_inherited_ready[axis_index]):
			continue
		if absf(dir[axis_index]) < 0.18 or signf(dir[axis_index]) != signf(_inherited_ready[axis_index]):
			_inherited_ready[axis_index] = 0.0
		else:
			dir[axis_index] = 0.0
	return Vector2.ZERO if dir.length_squared() <= 0.23 * 0.23 else dir


func _physics_process(dt: float) -> void:
	if paused:
		return
	clock += dt
	var dir := _read_direction()
	if game.phase == Rules.Phase.READY:
		dir = _ready_direction(dir)

	song_flash = maxf(0.0,song_flash-dt)
	toss_time = maxf(0.0,toss_time-dt)
	var before: Vector2 = game.player
	var rival_before: Vector2 = game.rival
	var was_walk: bool = game.phase==Rules.Phase.PLAY and game.move==Rules.Move.WALK and game.impulse.length_squared()<=1.0
	var was_recover: bool = game.phase==Rules.Phase.PLAY and game.move==Rules.Move.RECOVER
	var was_brake: bool = game.phase==Rules.Phase.PLAY and game.ai==Rules.Ai.BRAKE
	game.step(dt,dir,pending_push,pending_dodge,pending_crow)
	_player_step = game.player-before if game.phase==Rules.Phase.PLAY and game.move==Rules.Move.WALK and not dir.is_zero_approx() else Vector2.ZERO
	_rival_step = game.rival-rival_before if game.phase==Rules.Phase.PLAY and game.ai in [Rules.Ai.SEEK,Rules.Ai.RETREAT] and game.grace <= 0.0 else Vector2.ZERO
	_player_stride = fmod(_player_stride+_player_step.length(),28.0) if _player_step.length() > MOVE_POSE_MIN else 0.0
	_rival_stride = fmod(_rival_stride+_rival_step.length(),28.0) if _rival_step.length() > MOVE_POSE_MIN else 0.0
	_me_settle = (_me_settle+dt if was_recover else 0.0) if game.phase==Rules.Phase.PLAY and game.move==Rules.Move.RECOVER else 1.0
	_rival_settle = (_rival_settle+dt if was_brake else 0.0) if game.phase==Rules.Phase.PLAY and game.ai==Rules.Ai.BRAKE else 1.0
	_walk_audio(dt,dir,before,was_walk)
	_update_ambience(dt)
	pending_push = false
	pending_dodge = false
	pending_crow = false
	shake = maxf(0,shake-dt)
	for p in particles:
		p[0] += p[1]*dt
		p[1].y += 330*dt
		p[2] -= dt
	while not particles.is_empty() and particles[0][2] <= 0:
		particles.pop_front()

func _process(_delta: float) -> void:
	queue_redraw()

func screen(p: Vector2) -> Vector2:
	return C + p*S

func _yard() -> void:
	var d := floor_art
	var rng := RandomNumberGenerator.new()
	rng.seed = 923
	d.draw_rect(Rect2(-4,-4,1288,728),Color("205064") if game.harbor else Color("b26b43"))
	var plate: Texture2D = porto if game.harbor else ART_MILL
	if plate != null:
		d.draw_texture_rect(plate,Rect2(-4,-4,1288,728),false)
		d.draw_set_transform(C,0,S)
		d.draw_circle(Vector2.ZERO,Rules.RADIUS,Color("fff1cb"),false,7,true)
		d.draw_circle(Vector2.ZERO,Rules.RADIUS+9,Color("fff1cb",0.52),false,2,true)
		d.draw_circle(Vector2.ZERO,68,Color("ffedc2",0.38),false,4,true)
		for side in [-1,1]:
			d.draw_line(Vector2(side*130,-48),Vector2(side*130,48),Color("fff1cb",0.58),5)
		d.draw_set_transform(Vector2.ZERO)
		return
	if game.harbor:
		for i in 145:
			var p := Vector2(rng.randf_range(0,1280),rng.randf_range(56,655))
			d.draw_line(p,p+Vector2(24,0),Color("8fded5",0.34),2)
		for j in 17:
			var y := 62+j*36
			var w := sqrt(maxf(0,1-pow((y+18-369)/323.0,2)))*493
			d.draw_rect(Rect2(640-w,y,w*2,36),Color("995538"))
			d.draw_rect(Rect2(640-w,y,w*2,34),Color("deaa70") if j%2 else Color("e7b679"))
			for x in [645-w,635+w]:
				d.draw_circle(Vector2(x,y+17),4,INK)
	# Polvere, solchi e linea di gesso sul piano inclinato.
	d.draw_set_transform(C,0,S)
	for i in range(3 if game.harbor else 12):
		d.draw_circle(Vector2.ZERO,540-i*19,Color("f7c36d",0.082))
	for i in 1800:
		var p := Vector2(rng.randf_range(-600,600),rng.randf_range(-450,450))
		d.draw_line(p,p+Vector2(rng.randf_range(1,11),-1), Color("854426",0.14) if i%2 else Color("ffffba",0.18),rng.randf_range(1,3))
	for i in 46:
		var r := rng.randf_range(120,352)
		var a := rng.randf_range(0,TAU)
		d.draw_arc(Vector2.ZERO,r,a,a+rng.randf_range(0.08,0.58),30,Color("995432",0.16),2,true)
	d.draw_circle(Vector2.ZERO,Rules.RADIUS,Color("edac56",0.3))
	d.draw_circle(Vector2.ZERO,Rules.RADIUS,Color("fff1cb"),false,7,true)
	d.draw_circle(Vector2.ZERO,Rules.RADIUS+9,Color("fff1cb",0.52),false,2,true)
	for i in 750:
		d.draw_circle(Vector2.RIGHT.rotated(rng.randf_range(0,TAU))*rng.randf_range(355,378),rng.randf_range(0.4,2.1),Color("fff8df",0.44))
	d.draw_circle(Vector2.ZERO,68,Color("ffedc2",0.38),false,4,true)
	for side in [-1,1]:
		d.draw_line(Vector2(side*130,-48),Vector2(side*130,48),Color("fff1cb",0.58),5)
	d.draw_set_transform(Vector2.ZERO)
	# Staccionata, bandierine e balle di fieno fuori dal campo.
	for side in [-1,1]:
		d.draw_set_transform(Vector2(640+side*640,0),0,Vector2(-side,1))
		for y in range(0,720,47):
			var x := 68.0+pow((y-345.0)/52.0,2)*3
			d.draw_rect(Rect2(0,y,x+28,49),Color("542f2a",0.34))
			d.draw_rect(Rect2(0,y,x,46),Color("583126"))
			d.draw_rect(Rect2(0,y+3,x-5,36),Color("975033") if y%2 else Color("88422c"))
			d.draw_line(Vector2(0,y+6),Vector2(x-8,y+6),Color("c87b45"),4)
			d.draw_circle(Vector2(x-16,y+18),4,INK)
		for y in [160,540]:
			var x := 105 if y==160 else 88
			d.draw_rect(Rect2(x-42,y-23,100,70),Color("693920",0.38))
			d.draw_rect(Rect2(x-48,y-37,94,69),Color("ac5922"))
			d.draw_rect(Rect2(x-48,y-37,94,53),Color("efae39"))
			for j in 35:
				var p := Vector2(x+rng.randf_range(-48,37),y+rng.randf_range(-35,14))
				d.draw_line(p,p+Vector2(12,-2),Color("ffda66"),2)
			for offset in [-26,23]:
				d.draw_rect(Rect2(x+offset,y-37,6,69),Color("904221"))
		if game.harbor:
			for y in [162,565]:
				var ring := Vector2(253,y)
				d.draw_circle(ring,30,INK,false,17,true)
				d.draw_circle(ring,30,PAPER,false,13,true)
				for k in 4:
					d.draw_arc(ring,30,k*PI/2,k*PI/2+0.58,12,RED,13,true)
		for i in 8:
			var p := Vector2(i*51,54+28*sin(i*0.49))
			var q := Vector2((i+1)*51,54+28*sin((i+1)*0.49))
			d.draw_line(p,q,INK,3)
			d.draw_colored_polygon(PackedVector2Array([p,q,(p+q)*0.5+Vector2(2,34)]),[Color("bf4735"),PAPER,Color("157777")][i%3])
	d.draw_set_transform(Vector2.ZERO)

func oval(p: Vector2, radius: Vector2, color: Color, tilt := 0.0, border := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(p+(Vector2.RIGHT.rotated(TAU*i/24)*radius).rotated(tilt))
	draw_colored_polygon(pts,color)
	if border > 0:
		pts.append(pts[0])
		draw_polyline(pts,INK,border,true)

func text_at(s: String, x: float,y: float,px: int, color: Color=PAPER) -> void:
	draw_string(font,Vector2(x-500,y),s,HORIZONTAL_ALIGNMENT_CENTER,1000,px,color)

func _pose(me: bool, singing: bool) -> int:
	if game.phase in [Rules.Phase.POINT,Rules.Phase.END]:
		if game.winner==(0 if me else 1): return Pose.WIN
		if game.winner==(1 if me else 0): return Pose.RECOIL
		return Pose.IDLE
	if singing: return Pose.SING
	if game.phase!=Rules.Phase.PLAY: return Pose.IDLE
	if me:
		if game.move==Rules.Move.PUSH: return Pose.CHARGE
		if game.move==Rules.Move.RECOVER: return Pose.IDLE
		if game.move==Rules.Move.DODGE: return Pose.DODGE
		if game.move==Rules.Move.STUN: return Pose.RECOIL
	else:
		if game.ai in [Rules.Ai.AIM,Rules.Ai.LOCK]: return Pose.WINDUP
		if game.ai==Rules.Ai.FEINT: return Pose.RECOIL
		if game.ai==Rules.Ai.REAIM: return Pose.IDLE
		if game.ai==Rules.Ai.CHARGE: return Pose.CHARGE
		if game.ai==Rules.Ai.HIT: return Pose.RECOIL
	var displacement := _player_step if me else _rival_step
	if displacement.length() <= MOVE_POSE_MIN or _backpedals(me):
		return Pose.IDLE
	var stride := _player_stride if me else _rival_stride
	return Pose.RUN_B if not calm and stride >= 14.0 else Pose.RUN_A


func _backpedals(me: bool) -> bool:
	var direction: Vector2 = game.facing if me else game.aim
	var displacement := _player_step if me else _rival_step
	return displacement.length() > MOVE_POSE_MIN and displacement.dot(direction) < -0.07

func _recovery_amount(me: bool) -> float:
	if calm or game.phase!=Rules.Phase.PLAY: return 0.0
	return 1.0-smoothstep(0.0,SETTLE_TIME,_me_settle if me else _rival_settle)

func _pose_source(me: bool, pose: int) -> Array:
	if not me and game.stage!=Rules.Rival.BRUNO and roster.has(int(game.stage)):
		var entry: Dictionary = roster[int(game.stage)]
		return [entry.tex,entry.rects[pose],entry.feet[pose],entry.px]
	if me:
		return [ART_ME,ME_RECTS[pose],ME_FEET[pose],ME_PX]
	return [ART_BRUNO,BRUNO_RECTS[pose],BRUNO_FEET[pose],BRUNO_PX]


func _result_fit(pos: Vector2, rect: Rect2) -> float:
	# Mantiene il piede logico. Al bordo nord, adatta la sagoma intera al riquadro.
	return clampf((pos.y-8.0)/maxf(1.0,-rect.position.y),0.30,1.0)


func _sprite(me: bool, pos: Vector2, side: float, pose: int) -> void:
	var source := _pose_source(me,pose)
	var src: Rect2 = source[1]
	var foot: Vector2 = source[2]
	var px: float = source[3]
	var rect := Rect2((src.position-foot)*px,src.size*px)
	var resolved: bool = game.phase in [Rules.Phase.POINT,Rules.Phase.END]
	var fit := _result_fit(pos,rect) if resolved else 1.0
	var breath := 1.0
	var roll := 0.0
	if not calm and not resolved:
		if pose==Pose.IDLE:
			breath += sin(clock*4.5+(0.0 if me else 1.6))*0.012
		if _backpedals(me):
			roll = -side*(0.10+minf(0.05,absf((_player_step if me else _rival_step).y)*0.025))
		elif not me and game.ai == Rules.Ai.REAIM:
			roll = side*0.08
	if me and pose==Pose.CHARGE:
		roll += clampf(game.axis.y,-1.0,1.0)*0.14
	var settle := _recovery_amount(me) if pose==Pose.IDLE else 0.0
	draw_set_transform(pos,roll,Vector2(side*(1.0+settle*0.075),breath*(1.0-settle*0.12))*fit)
	draw_texture_rect_region(source[0],rect,src,Color.WHITE,false,true)
	draw_set_transform(Vector2.ZERO)
	draw_circle(pos,4,INK)
	draw_circle(pos,2,PAPER)

func bird(me: bool) -> void:
	var pos := screen(game.player if me else game.rival)+_field_shake()
	var dir: Vector2 = game.facing if me else game.aim
	var side := 1.0 if dir.x >= 0 else -1.0
	var tint := BLUE if me else RED
	var white := Color("fff1c8") if me else Color("be4932")
	var dark := Color("126364") if me else Color("56263a")
	var scale_b := 0.87 if me else 1.06
	var nimble: bool = not me and game.cincia
	var singing: bool = me and (game.move==Rules.Move.CROW or song_flash > 0.28)
	var boss: bool = not me and game.champion
	if me and game.book.style:
		tint = [BLUE,Color("98f587"),Color("ff993d"),Color("ea94df")][game.book.style]
	if not me and game.stage==Rules.Rival.RANDA:
		white = Color("dae7df")
		dark = Color("27516c")
		tint = Color("f05332")
	if boss:
		scale_b = 1.12
		tint = GOLD
		white = Color("29374e")
		dark = Color("172237")
	if boss and game.harbor:
		white = Color("0d535a")
		dark = Color("be5728")
	if nimble:
		scale_b = 0.82
		tint = VIOLET
		white = Color("695091")
		dark = Color("44345f")
	var opening: bool = not me and game.exposed and game.phase==Rules.Phase.PLAY
	var winding: bool = not me and game.ai in [Rules.Ai.AIM,Rules.Ai.FEINT,Rules.Ai.REAIM,Rules.Ai.LOCK]
	var attacking: bool = (me and game.move==Rules.Move.PUSH) or (not me and game.ai==Rules.Ai.CHARGE)
	var hurt: bool = (me and game.move==Rules.Move.STUN) or (not me and game.ai==Rules.Ai.HIT)
	var bob := 0.0 if calm else sin(clock*4.5 + (0.0 if me else 1.6))*2.0
	var stride := 0.0
	var displacement := _player_step if me else _rival_step
	if not calm and game.phase==Rules.Phase.PLAY and displacement.length()>MOVE_POSE_MIN:
		stride = sin(clock*26)*8.0
		bob -= absf(stride)*0.5
	oval(pos+Vector2(5,2),Vector2(42,14),Color("51292b",0.32))
	draw_line(pos+Vector2(-21,6),pos+Vector2(21,6),tint,5)
	draw_circle(pos,4,INK)
	draw_circle(pos,2,PAPER)
	if opening:
		oval(pos,Vector2(45,16),Color(BLUE,0.5))
		draw_arc(pos,37,-PI/2,-PI/2+TAU*minf(1,game.ai_time/0.52),36,PAPER,4,true)
	if me or game.stage==Rules.Rival.BRUNO or roster.has(int(game.stage)):
		var lift := 14.0 if me else 26.0
		if not me and game.stage!=Rules.Rival.BRUNO:
			lift = roster[int(game.stage)].lift
		_sprite(me,pos,side,_pose(me,singing))
		if me and game.phase==Rules.Phase.PLAY and game.move==Rules.Move.PUSH and not game.connected:
			var axis: Vector2 = (game.axis*S).normalized()
			var front := pos + axis*34.0
			var tip := front + axis*18.0
			draw_polyline(PackedVector2Array([front-axis.orthogonal()*7.0,tip,front+axis.orthogonal()*7.0]),INK,6,true)
			draw_polyline(PackedVector2Array([front-axis.orthogonal()*7.0,tip,front+axis.orthogonal()*7.0]),PAPER,2,true)
		_bird_cues(me,pos,lift,side,scale_b,winding,opening,boss)
		return
	draw_set_transform(pos,0,Vector2(side*scale_b,scale_b))
	for i in [-1,1]:
		var foot := Vector2(i*(12+stride),-2-absf(maxf(0,i*stride)))
		draw_line(Vector2(i*10,-27),foot,INK,7)
		draw_line(foot-Vector2(5,0),foot+Vector2(10,0),INK,7)
		draw_line(Vector2(i*10,-27),foot,Color("ffad30"),4)
		draw_line(foot-Vector2(5,0),foot+Vector2(10,0),Color("ffad30"),4)
	var lean := 0.24 if attacking else (-0.20 if hurt else 0.0)
	if opening:
		lean = -0.22
	if boss and game.ai==Rules.Ai.FEINT:
		lean = 0.33
	if singing:
		lean = -0.32
	var crouch := 15.0 if winding or attacking else 0.0
	draw_set_transform(pos+Vector2(0,(-42+bob+crouch)*scale_b),lean*side,Vector2(side*scale_b,scale_b))
	for i in 3:
		var a := -0.6+i*0.54+sin(clock*6+i)*0.08
		oval(Vector2(-34,-6)+Vector2(0,-17).rotated(a-0.65),Vector2(10,30),dark if i!=1 else Color("24414c"),a-0.65,3)
	oval(Vector2.ZERO,Vector2(37,30),white,-0.2,4)
	var wing := Color("baa1de") if nimble else (Color("dfaf74") if me else Color("8c2f30"))
	if not me and game.stage==Rules.Rival.RANDA: wing = Color("6693a3")
	if boss: wing = Color("49617a")
	oval(Vector2(-8,4),Vector2(27,16),wing,0.65 if singing else -0.26,3)
	for i in 3:
		draw_line(Vector2(-29+i*7,10),Vector2(-21+i*7,5),INK,2)
	var h := Vector2(24,-29+dir.y*7)
	oval(h+Vector2(9,17),Vector2(9,14),Color("dd3531"),-0.3,3)
	for i in 3:
		oval(h+Vector2(-15+i*11,-20),Vector2(7,11+(i%2)*5),Color("ffa629") if nimble else Color("f64835"),-0.85 if nimble else -0.25,2.4)
	if boss:
		oval(h+Vector2(-13,-22),Vector2(22,5),GOLD,0.27,2)
		draw_circle(h+Vector2(5,-18),6,GOLD)
	if game.harbor and not me:
		oval(h+Vector2(-3,-23),Vector2(25,10),PAPER if not nimble else VIOLET,0,3)
		oval(h+Vector2(6,-17),Vector2(26,5),Color("233752"),0,2)
		draw_circle(h+Vector2(5,-23),5,GOLD)
	oval(h,Vector2(23,22),white,0,3.8)
	var beak := PackedVector2Array([h+Vector2(18,0),h+Vector2(39,7),h+Vector2(17,12),h+Vector2(18,0)])
	draw_colored_polygon(beak,Color("ffb329"))
	draw_polyline(beak,INK,3,true)
	if singing:
		draw_line(h+Vector2(19,13),h+Vector2(33,19),INK,6)
		draw_line(h+Vector2(19,13),h+Vector2(33,19),GOLD,3)
	oval(h+Vector2(6,-1),Vector2(9,9),Color.WHITE,0,2.5)
	draw_circle(h+Vector2(10,0),4,INK)
	draw_line(h+Vector2(-5,-13),h+Vector2(16,-6),INK,5,true)
	draw_line(Vector2(4,-12),Vector2(35,-7),INK,11)
	draw_line(Vector2(4,-12),Vector2(35,-7),tint,7)
	draw_set_transform(Vector2.ZERO)
	_bird_cues(me,pos,0.0,side,scale_b,winding,opening,boss)

func _bird_cues(me: bool, foot: Vector2, lift: float, side: float, scale_b: float, winding: bool, opening: bool, boss: bool) -> void:
	var pos := foot-Vector2(0,lift)
	var ready: bool = game.phase==Rules.Phase.READY
	if ready and (me or game.practice or game.book.level()==0):
		text_at("TU" if me else game.name_of_rival(),pos.x,pos.y-112*scale_b,20,INK)
	if winding:
		if game.ai==Rules.Ai.LOCK:
			var alert := Vector2(pos.x,maxf(78,pos.y-112))
			draw_circle(alert,20,INK)
			text_at("!!" if boss and game.follow_up else "!",alert.x,alert.y+11,29,GOLD)
			if _first_bruno() and not _dodge_breaks_promise():
				var key := "B" if pad else "K"
				var key_pos := alert+Vector2(-33,0)
				draw_circle(key_pos,13,INK)
				text_at(key,key_pos.x,key_pos.y+6,16,GOLD)
		else:
			if game.ai==Rules.Ai.FEINT:
				text_at("FINTA",pos.x,maxf(84,pos.y-104),18,INK)
			elif boss and game.follow_up:
				text_at("ANCORA",pos.x,maxf(84,pos.y-104),18,INK)
			else:
				text_at("•••",pos.x,maxf(88,pos.y-105),32,INK)
	if opening and game.cincia:
		var hint := "RITIRATA" if _push_breaks_promise() else "SPINGI"
		var label := Vector2(pos.x,maxf(78,pos.y-102))
		draw_rect(Rect2(label-Vector2(54,16),Vector2(108,30)),INK)
		text_at(hint,label.x,label.y+5,16,BLUE)
	if me and game.move==Rules.Move.CROW:
		draw_arc(foot,44,-PI/2,-PI/2+TAU*(1.0-game.move_time/game.song_duration),48,PAPER,5,true)
	if me and song_flash>0 and not calm:
		for i in 2:
			draw_arc(pos+Vector2(15*side,-66),35+(0.48-song_flash)*166+i*16,0,TAU,50,Color(PAPER,song_flash*2),4,true)

func _badge(p: Vector2, size: float, rank: int) -> void:
	draw_set_transform(p,0,Vector2.ONE*size)
	for side in [-1,1]:
		var base := Vector2(side*13,27)
		var tail := Vector2(side*25,66)
		draw_line(base,tail,INK,25)
		draw_line(base,tail,RED,19)
		draw_line(base,tail,GOLD,4)
	for i in 12:
		var pos := Vector2.RIGHT.rotated(i*TAU/12)*32
		draw_circle(pos,13,INK)
		draw_circle(pos,11,GOLD if rank==2 else RED)
	draw_circle(Vector2.ZERO,31,INK)
	draw_circle(Vector2.ZERO,27,Color("176666"))
	if rank==2:
		for i in 20:
			draw_circle(Vector2.RIGHT.rotated(i*TAU/20)*23,1.6,GOLD)
	for i in 4:
		var v := Vector2.RIGHT.rotated(i*PI/2+0.65)
		draw_line(v*5,v*17,PAPER,7)
	draw_circle(Vector2.ZERO,5,GOLD)
	draw_set_transform(Vector2.ZERO)

func _crowd() -> void:
	var volume := clampf((cheer_until-clock)*2,0,1)
	var palette := [Color("f7d598"),Color("c8764c"),Color("a8a6a2"),Color("e5a749"),Color("ffebc1")]
	for side in [-1,1]:
		for i in 15:
			var y := 126.0 + i*37
			var x := 38.0 + i%2*68 + pow((y-360)/233,2)*76
			var beat: float = (0.0 if calm else clock*3.5)+i*2.7+side
			var hop := 0.0 if calm else sin(beat)*2 - absf(sin(clock*12+i*0.52))*volume*21
			var body: Color = palette[(i*3+side+1)%5]
			var scarf := Color("218989") if side<0 else Color("ad3e33")
			var look := clampf((screen(game.player).y-y)*0.03,-5,5)
			draw_set_transform(Vector2(640+side*(640-x),y),0,Vector2(-side,1))
			oval(Vector2(0,20),Vector2(34,12),Color("45232a",0.48))
			draw_set_transform(Vector2(640+side*(640-x),y+hop),side*0.08*sin(beat),Vector2(-side,1))
			oval(Vector2(0,1),Vector2(28,27),body,0,3)
			oval(Vector2(-19,3-volume*14),Vector2(18,10),body,0.38+volume*0.5,3)
			draw_line(Vector2(-14,-10),Vector2(22,-6),INK,12)
			draw_line(Vector2(-14,-10),Vector2(22,-6),scarf,8)
			var head := Vector2(7,-26+look)
			for j in 2:
				oval(head+Vector2(-10+10*j,-19),Vector2(6,9),Color("c8452a"),-0.44,2)
			oval(head,Vector2(20,19),body,0,3)
			draw_circle(head+Vector2(7,-2),7,INK)
			draw_circle(head+Vector2(7,-2),5,PAPER)
			draw_circle(head+Vector2(9,-2+look*0.45),3,INK)
			oval(head+Vector2(20,5),Vector2(11,4+volume*4),Color("f6ae33"),0.12,2)
			if volume>0:
				draw_line(head+Vector2(16,5),head+Vector2(29,6),INK,2+volume*2)
			if i%4==1:
				oval(head+Vector2(-4,-17),Vector2(26,5),Color("edb45b"),0.14,2)
				oval(head+Vector2(-5,-23),Vector2(14,8),Color("edb45b"),0.14,2)
	draw_set_transform(Vector2.ZERO)

func _push_breaks_promise() -> bool:
	return game.bet==Rules.Bet.OPEN and game.promise==Rules.Promise.NO_PUSH


func _dodge_breaks_promise() -> bool:
	return game.bet==Rules.Bet.OPEN and game.promise==Rules.Promise.ONE_DODGE and game.dodges >= 1


func _bet_text() -> String:
	match game.bet:
		Rules.Bet.OPEN:
			if game.promise==Rules.Promise.ONE_DODGE:
				return "Posta attiva 1 · scarti rimasti %d" % (1-game.dodges)
			if game.promise==Rules.Promise.STRIKE:
				return "Posta attiva 1 · ora vinci" if game.struck else "Posta attiva 1 · colpisci di spinta"
			return "Posta attiva 1 · "+Rules.TERMS[game.promise]
		Rules.Bet.WON: return "Incassi %d · netto +%d" % [game.reward,game.reward-1]
		Rules.Bet.BROKEN: return "Patto rotto · netto −1"
		Rules.Bet.LOST: return "Posta persa · netto −1"
		Rules.Bet.REFUND: return "Resa 1 moneta · netto 0"
	return ""


func _stake_offer() -> String:
	if game.bet!=Rules.Bet.NONE:
		return _bet_text()
	if game.coins<=0:
		return "Canto libero"
	return ("X" if pad else "L")+" · Canta e punta 1"

func _purse() -> void:
	var stake: bool = game.bet==Rules.Bet.OPEN
	var coin := Vector2(42,27)
	draw_circle(coin,16,Color("be711d"))
	draw_circle(coin-Vector2(0,2),14,GOLD)
	draw_circle(coin-Vector2(0,2),10,Color("c57721"),false,2,true)
	text_at(str(game.coins),79,35,23,GOLD)
	var status := _stake_offer()
	var hue := PAPER if game.bet==Rules.Bet.NONE else (GOLD if stake or game.bet==Rules.Bet.WON else RED)
	if game.move==Rules.Move.CROW and game.phase==Rules.Phase.PLAY and game.bet==Rules.Bet.NONE:
		status = "Canto in corso · posta 1" if game.coins>0 else "Canto libero in corso"
	text_at(status,238,33,15,hue)
	if stake:
		var token := Vector2(105,27)
		draw_circle(token,8,GOLD)
		draw_circle(token,5,INK,false,2,true)
		if toss_time>0.0 and not calm:
			var t := 1.0 - toss_time/0.42
			var pos := toss_from.lerp(token,t)
			pos.y -= minf(105.0,toss_from.y*0.34)*sin(PI*t)
			oval(pos,Vector2(3+10*absf(cos(t*4*PI)),14),GOLD,0.2,2.0)
	if game.practice:
		text_at("ALLENAMENTO",1120,34,17,VIOLET)
	else:
		text_at("MULINO",990,32,14,MUTED if game.harbor else PAPER)
		text_at("PORTO",1120,32,14,PAPER if game.harbor else MUTED)
		for i in 6:
			var at := Vector2((1158 if i>=3 else 1036)+(i%3)*18,27)
			var beaten: bool = i<game.stage or (i==game.stage and game.phase==Rules.Phase.END and game.winner==0)
			draw_circle(at,6,GOLD if beaten else Color("64464a"))
			if i==game.stage:
				draw_circle(at,7,PAPER,false,2,true)
		if game.book.mill: _badge(Vector2(1226,24),0.33,game.book.mill)
		if game.book.port: _badge(Vector2(1256,24),0.33,game.book.port)

func _key_chip(at: Vector2, key: String, width: float, label: String, hue: Color, px: int=18) -> void:
	draw_rect(Rect2(at.x,at.y-19,width,26),hue)
	draw_string(font,at,key,HORIZONTAL_ALIGNMENT_CENTER,width,16,INK)
	draw_string(font,Vector2(at.x+width+8,at.y),label,HORIZONTAL_ALIGNMENT_LEFT,-1,px,hue)


func _footer() -> void:
	var push := "Rompe il patto" if _push_breaks_promise() else "Spingi"
	var dodge := "Rompe il patto" if _dodge_breaks_promise() else "Scarta"
	var motion := "Moto ridotto "+("sì" if calm else "no")
	var items: Array
	if pad:
		items = [["LEVETTA",24,100,"Muovi"],["A",250,30,push],["B",403,30,dodge],["X",556,30,"Canta"],["Y",819,30,"Ricomincia"],["START",965,66,"Pausa"]]
	else:
		items = [["WASD / Frecce",24,140,"Muovi"],["J",250,30,push],["K",403,30,dodge],["L",556,30,"Canta"],["N",644,30,motion],["R",832,30,"Ricomincia"],["Esc",965,44,"Pausa"],["M",1105,30,"Audio "+("off" if muted else "on")]]
	for i in items.size():
		var item: Array = items[i]
		_key_chip(Vector2(item[1],696),item[0],item[2],item[3],PAPER if i<4 else MUTED,15)


func _first_bruno() -> bool:
	return game.stage==Rules.Rival.BRUNO and not game.practice and game.book.wins(game.name_of_rival())==0


func _cue() -> void:
	if game.phase!=Rules.Phase.PLAY or not _first_bruno() or not game.exposed:
		return
	var at := screen(game.rival)+_field_shake()
	at.y += -134.0 if game.aim.y>=0.0 else 56.0
	at.x = clampf(at.x,96.0,1184.0)
	at.y = clampf(at.y,96.0,640.0)
	var hint := "RITIRATA" if _push_breaks_promise() else ("A" if pad else "J")+"   SPINGI!"
	draw_rect(Rect2(at.x-84,at.y-26,168,36),INK)
	text_at(hint,at.x,at.y,20,BLUE)

func _ready_hints() -> void:
	var rival: String = game.name_of_rival()
	# 1. Avversario; storia solo se esiste.
	var title: String = rival+("   •   CAMPIONE" if game.champion else "   •   TI SFIDA")
	var note := ""
	if not game.practice:
		if game.book.last(rival)>=0:
			var taunts := ["«Stavolta freno!»", "«Mi hai presa per un soffio.»", "«Prova a schivarmi ancora.»", "«Ti chiudo la strada.»", "«Qui ti prendo di lato!»", "«Il Porto resta mio.»"]
			var history: String = taunts[game.stage] if game.book.last(rival)==0 else "Prenditi la rivincita • +2"
			note = "%s     Tu %d – %d %s" % [history,game.book.wins(rival),game.book.losses(rival),rival]
		elif game.champion:
			note = "Vinci l’ultimo punto con una promessa per il ricamo"
	draw_rect(Rect2(350,134,580,36 if note=="" else 64),INK)
	text_at(title,640,160,22,PAPER)
	text_at(note,640,187,17,GOLD)
	if game.book.level()>0 and not game.practice:
		var style: int = game.book.style
		var change := "BACK" if pad else "E"
		draw_rect(Rect2(375,63,530,34),INK)
		text_at(change+"   Stile "+Book.STYLES[style]+"    •    "+Book.TRAITS[style],640,86,16,BLUE)
	# 2. Obiettivo e una sola tattica.
	var goal := "Buttala fuori" if game.cincia else "Buttalo fuori"
	goal += "!" if game.scores[0]>0 else " due volte!"
	draw_rect(Rect2(350,400,580,72),INK)
	text_at(goal,640,434,34,PAPER)
	var tip: String = TIPS[game.stage]
	if _first_bruno():
		tip = "Al ! premi "+("B" if pad else "K")+" per scartare · scegli la direzione"
	text_at(tip,640,461,18,GOLD)
	# 3. Solo le scelte disponibili ora.
	var rows: Array = []
	var crow := "X" if pad else "L"
	if game.coins>0:
		rows.append(["LB" if pad else "Q","Cambia promessa   •   "+Rules.TERMS[game.promise],PAPER])
		rows.append([crow,"Canta: posta 1 · se vinci, incassi %d" % game.reward,GOLD])
	else:
		rows.append([crow,"Canta per provocare l’attacco",PAPER])
	if game.long_push:
		rows.append(["ON","Rincorsa lunga attiva • più spinta, recupero più lento",BLUE])
	elif game.coins>0:
		rows.append(["RB" if pad else "F","Rincorsa lunga • 1 moneta • più spinta, recupero più lento",PAPER])
	var left := 320.0 if rows.size()>1 else 468.0
	draw_rect(Rect2(left-20,480,1320-left*2,12+32*rows.size()),INK)
	for i in rows.size():
		var row: Array = rows[i]
		_key_chip(Vector2(left,507+32*i),row[0],38,row[1],row[2],17)
	# 4. Percorsi: sempre visibili, peso secondario.
	var keys := "←  Mulino     •     Allenamento:   →  Cincia    ↑  Il Moro" if pad else "1  Mulino     •     Allenamento:   2  Cincia    3  Il Moro"
	if game.book.mill: keys += "     •     ↓  Porto" if pad else "     •     4  Porto"
	draw_rect(Rect2(330,612,620,34),INK)
	text_at(keys,640,635,16,MUTED)


func _field_shake() -> Vector2:
	return Vector2.ZERO if calm else Vector2(sin(clock*117),cos(clock*137))*shake*31


func _result_exclusions() -> Array[Rect2]:
	var blocked: Array[Rect2] = []
	for me in [true,false]:
		var logical: Vector2 = game.player if me else game.rival
		var dir: Vector2 = game.facing if me else game.aim
		var pos := screen(logical)+_field_shake()
		var pose := _pose(me,false)
		var source := _pose_source(me,pose)
		var src: Rect2 = source[1]
		var foot: Vector2 = source[2]
		var px: float = source[3]
		var sprite := Rect2((src.position-foot)*px,src.size*px)
		var fit := _result_fit(pos,sprite)
		if dir.x<0.0:
			sprite.position.x = -sprite.end.x
		blocked.append(Rect2(pos+sprite.position*fit,sprite.size*fit).grow(9))
		if logical.length()>Rules.RADIUS:
			blocked.append(Rect2(pos-Vector2(32,32),Vector2(64,64)))
	return blocked


func _end_action() -> String:
	if game.practice or game.winner!=0: return "Rivincita"
	if game.medal: return "Nuova giornata" if game.harbor else "Vai al Porto"
	return "Sfida "+Rules.NAMES[(game.stage+1)%6]


func _result_rect() -> Rect2:
	var height := 158.0 if game.phase==Rules.Phase.END else 102.0
	var blocked := _result_exclusions()
	for y in [700.0-height,60.0,225.0,385.0]:
		for x in [408.0,20.0,796.0]:
			var card := Rect2(x,y,464.0,height)
			if not blocked.any(func(area: Rect2) -> bool: return area.intersects(card)):
				return card
	return Rect2()


func _draw_result() -> void:
	var card := _result_rect()
	if not card.has_area():
		return
	var center := card.get_center().x
	var top := card.position.y
	var final_round: bool = game.phase==Rules.Phase.END
	var hue: Color = [BLUE,RED,PAPER][game.winner]
	var title: String
	if game.winner==0:
		title = "HAI VINTO!" if final_round else "PUNTO TUO!"
	elif game.winner==1:
		title = ("VINCE " if final_round else "PUNTO · ")+game.name_of_rival()
	else:
		title = "PARI · SI RIPETE"
	if final_round and game.medal:
		title = "PIAZZA CONQUISTATA!"
		hue = GOLD
	draw_rect(card,INK)
	draw_rect(card.grow(-4),GOLD,false,1)
	text_at(title,center,top+30,26,hue)
	text_at("%d – %d   ·   Saldo %d" % [game.scores[0],game.scores[1],game.coins],center,top+56,20,PAPER)
	var outcome := _bet_text()
	if final_round and game.last_prize:
		outcome += (" · " if not outcome.is_empty() else "")+("Riscatto +2" if game.last_prize==2 else "Vittoria +1")
	text_at(outcome,center,top+82,16,GOLD)
	if final_round:
		var key := "A / Y" if pad else "INVIO / R"
		text_at(key+"   "+_end_action(),center,top+112,20,PAPER)
		if game.unlocked:
			text_at("Nuovo stile: "+Book.STYLES[game.unlocked],center,top+139,16,BLUE)
		elif game.medal:
			var medal := "Coccarda ricamata" if game.medal==2 else "Coccarda della piazza"
			text_at(medal,center,top+139,16,GOLD)
			_badge(Vector2(card.end.x-32.0,top+113.0),0.37,game.medal)
		elif game.practice:
			text_at("Allenamento · Nessun premio",center,top+139,16,VIOLET)
		elif game.winner==1:
			text_at(TIPS[game.stage],center,top+139,16,PAPER)


func _draw() -> void:
	if game.harbor and porto==null:
		_crowd()
	if game.ai in [Rules.Ai.AIM, Rules.Ai.FEINT, Rules.Ai.REAIM, Rules.Ai.LOCK] and game.phase == Rules.Phase.PLAY:
		var locked: bool = game.ai == Rules.Ai.LOCK
		var start := screen(game.rival)+_field_shake()
		var length: float = game.travel if locked else game.player.distance_to(game.rival)
		var finish: Vector2 = start+game.aim*S*length
		if locked and game.tail>0:
			var end: Vector2 = finish+game.aim.rotated(game.bend)*S*game.tail
			draw_line(finish,end,Color("c03123",0.38),36)
			draw_dashed_line(finish,end,GOLD,6,12)
			draw_circle(end,8,GOLD)
		draw_line(start,finish,Color("c03123",0.30),36)
		draw_dashed_line(start,finish,Color("fff0bc") if locked else Color("ad3e29"),5,14)
	if game.player.y < game.rival.y:
		bird(true)
		bird(false)
	else:
		bird(false)
		bird(true)
	if game.phase in [Rules.Phase.POINT, Rules.Phase.END]:
		for pos: Vector2 in [game.player,game.rival]:
			if pos.length() > Rules.RADIUS:
				draw_arc(screen(pos)+_field_shake(),22+(0.0 if calm else sin(clock*10)*5),0,TAU,32,PAPER,4,true)
	for p in particles:
		if p[2] > 0.0 and not calm:
			draw_circle(p[0]+_field_shake(),p[2]*16,Color("fff0b0",minf(p[2]*4,1)))
	_cue()
	if game.phase in [Rules.Phase.POINT,Rules.Phase.END] and not paused:
		_draw_result()
		return
	draw_rect(Rect2(-8,-8,1296,62),INK)
	text_at("TU",425,36,23,BLUE)
	var rival_color := GOLD if game.champion else (VIOLET if game.cincia else RED)
	text_at(game.name_of_rival(),890,36,23,rival_color)
	_purse()
	for i in 2:
		for j in 2:
			var center := Vector2(640+(1 if i else -1)*(118+39*j),27)
			draw_circle(center,12,(BLUE if i==0 else rival_color) if game.scores[i]>j else Color("64464a"))
			draw_circle(center,12,PAPER,false,2,true)
			if game.phase==Rules.Phase.POINT and game.winner==i and j==game.scores[i]-1:
				draw_arc(center,17+(0.0 if calm else sin(clock*10)*2),0,TAU,32,GOLD,3,true)
	text_at("GALLICUS",640,36,24)
	draw_rect(Rect2(-8,662,1296,68),INK)
	_footer()
	if game.phase==Rules.Phase.READY and not paused:
		_ready_hints()
	if paused:
		draw_rect(Rect2(-8,-8,1296,736),Color("261c29",0.56))
		draw_rect(Rect2(350,218,580,288),INK)
		draw_rect(Rect2(360,228,560,268),Color("eda742"),false,2)
		text_at("PAUSA",640,286,38)
		text_at("%d – %d   ·   Saldo %d" % [game.scores[0],game.scores[1],game.coins],640,335,26)
		text_at(_stake_offer(),640,377,20,GOLD)
		text_at("START   Riprendi" if pad else "ESC   Riprendi",640,421,23)
		text_at(("LB" if pad else "M")+"   Audio: "+("no" if muted else "sì"),640,455,16)
		text_at(("RB" if pad else "N")+"   Moto ridotto: "+("sì" if calm else "no"),640,482,16,BLUE)
