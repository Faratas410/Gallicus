extends RefCounted

signal effect(kind: String, at: Vector2, direction: Vector2)

const RADIUS := 363.0
const CONTACT := 65.0
const RUN := 252.0
const CHARGE_SPEED := 775.0
enum Phase { READY, PLAY, POINT, END }
enum Move { WALK, PUSH, DODGE, RECOVER, STUN, CROW }
enum Ai { SEEK, AIM, LOCK, CHARGE, BRAKE, HIT, RETREAT, FEINT, REAIM }
enum Bet { NONE, OPEN, BROKEN, WON, LOST, REFUND }
const SONG := 0.39
const Book = preload("res://albo.gd")
var book := Book.new()
enum Rival { BRUNO, CINCIA, MORO, RANDA, RETURN, FARO }
enum Promise { NO_PUSH, ONE_DODGE, STRIKE }
const TERMS := ["Senza spinta", "Massimo uno scarto", "Colpisci con una spinta"]
var promise: int = Promise.NO_PUSH
var dodges := 0
var struck := false
var bend := 0.0
var tail := 0.0
var unlocked := 0
var harbor: bool:
	get: return stage >= Rival.RANDA
var song_duration: float:
	get: return 0.27 if book.style==Book.Style.VOICE else SONG
var reward: int:
	get: return 2 if promise==Promise.NO_PUSH else 3
const NAMES := ["BRUNO", "CINCIA", "IL MORO", "RANDA", "CINCIA", "FARO"]
var stage: int = Rival.BRUNO
var cincia: bool:
	get: return stage in [Rival.CINCIA,Rival.RETURN]
var champion: bool:
	get: return stage in [Rival.MORO,Rival.FARO]
var long_push := false
var medal := 0
var follow_up := false
var reckless_retreat := false
var exposed: bool:
	get: return ai in [Ai.BRAKE,Ai.RETREAT]
var last_prize := 0
var coins := 0
var bet := Bet.NONE
var provoked := false
var practice := false

func name_of_rival() -> String:
	return NAMES[stage]

func start_port() -> bool:
	if not book.mill: return false
	start_day(false)
	stage = Rival.RANDA
	return true

func buy_stride() -> bool:
	if phase != Phase.READY or coins < 1 or long_push:
		return false
	long_push = true
	coins -= 1
	effect.emit("coin",player,Vector2.UP)
	return true

func next_match() -> void:
	if phase != Phase.END:
		return
	if practice:
		coins = 1
	elif winner == 0:
		if stage==Rival.FARO:
			start_day(false)
			return
		stage += 1
		medal = 0
	long_push = false
	restart()

func start_day(training: bool, opponent := Rival.CINCIA) -> void:
	promise = Promise.NO_PUSH
	practice = training
	stage = opponent if training else Rival.BRUNO
	long_push = false
	medal = 0
	coins = 1 if training else 0
	restart()

var phase := Phase.READY
var phase_time := 0.0
var scores := [0, 0]
var winner := -1
var player := Vector2.ZERO
var rival := Vector2.ZERO
var facing := Vector2.RIGHT
var aim := Vector2.LEFT
var move := Move.WALK
var ai := Ai.SEEK
var move_time := 0.0
var ai_time := 0.0
var impulse := Vector2.ZERO
var knock := Vector2.ZERO
var axis := Vector2.ZERO
var connected := false
var travel := 0.0
var grace := 0.0

func _init() -> void:
	reset_round()

func reset_round() -> void:
	bend = 0
	tail = 0
	dodges = 0
	struck = false
	follow_up = false
	reckless_retreat = false
	provoked = false
	bet = Bet.NONE
	player = Vector2(-177, 24)
	rival = -player
	facing = player.direction_to(rival)
	aim = -facing
	move = Move.WALK
	move_time = 0.0
	ai = Ai.SEEK
	ai_time = 0.0
	knock = Vector2.ZERO
	impulse = Vector2.ZERO
	connected = false
	travel = 0.0
	grace = 0.0

func restart() -> void:
	unlocked = 0
	last_prize = 0
	scores = [0, 0]
	winner = -1
	reset_round()
	phase = Phase.READY
	phase_time = 0.0

func step(dt: float, stick: Vector2, push: bool, dodge: bool, crow := false) -> void:
	phase_time += dt
	if phase == Phase.END:
		return
	if phase == Phase.POINT:
		if phase_time >= 1.15:
			reset_round()
			phase = Phase.PLAY
			phase_time = 0.0
			grace = 0.45
		return
	var direction := stick.limit_length()
	if phase == Phase.READY:
		if direction.is_zero_approx() and not push and not dodge and not crow:
			return
		phase = Phase.PLAY
		phase_time = 0.0
	_handle_player(dt, direction, push, dodge, crow)
	_handle_rival(dt)
	_contacts()
	_score()

func _finish_song() -> void:
	provoked = true
	if cincia and ai == Ai.BRAKE:
		reckless_retreat = true
		provoked = false
	elif ai in [Ai.AIM,Ai.SEEK,Ai.RETREAT] and not follow_up:
		ai = Ai.SEEK
		grace = 0.0
	if coins > 0 and bet == Bet.NONE:
		coins -= 1
		bet = Bet.OPEN
		effect.emit("coin",player,Vector2.UP)
	effect.emit("sing",player,Vector2.UP)

func _break_promise() -> void:
	bet = Bet.BROKEN
	effect.emit("lost",player,Vector2.DOWN)

func _handle_player(dt: float, direction: Vector2, push: bool, dodge: bool, crow: bool) -> void:
	move_time -= dt
	if move_time <= 0.0:
		match move:
			Move.CROW:
				_finish_song()
				move = Move.WALK
			Move.PUSH, Move.DODGE:
				move_time = 0.20 if move == Move.DODGE else (0.18 if connected else 0.34)
				if move==Move.DODGE:
					if book.style==Book.Style.LIGHT: move_time = 0.11
					if book.style==Book.Style.VOICE: move_time = 0.28
				if move == Move.PUSH and long_push:
					move_time += 0.09
				move = Move.RECOVER
			_:
				move = Move.WALK
	if move == Move.WALK:
		facing = player.direction_to(rival)
		if dodge:
			if bet==Bet.OPEN:
				dodges += 1
				if promise==Promise.ONE_DODGE and dodges>1: _break_promise()
			axis = direction.normalized() if not direction.is_zero_approx() else facing.orthogonal()
			move = Move.DODGE
			move_time = 0.155
			effect.emit("slide", player, axis)
		elif push:
			if bet == Bet.OPEN and promise==Promise.NO_PUSH:
				_break_promise()
			axis = facing
			move = Move.PUSH
			move_time = 0.21 if long_push else 0.14
			connected = false
			effect.emit("push", player, axis)
		elif crow and not provoked:
			move = Move.CROW
			move_time = song_duration
			effect.emit("breath",player,Vector2.UP)
	match move:
		Move.WALK: player += direction * RUN * dt * (0.87 if book.style==Book.Style.HEAVY else 1.0)
		Move.PUSH:
			if not connected:
				player += axis * 465.0 * dt
		Move.DODGE: player += axis * 830.0 * dt
		Move.RECOVER: player += direction * 92.0 * dt
	player += impulse * dt
	impulse = impulse.move_toward(Vector2.ZERO, 2100 * dt)

func _handle_rival(dt: float) -> void:
	grace -= dt
	if grace > 0.0:
		return
	ai_time -= dt
	var gap := player.distance_to(rival)
	match ai:
		Ai.SEEK:
			aim = rival.direction_to(player)
			var reach := 205.0 if cincia else 265.0
			if provoked:
				reach += 85.0
			if gap > reach:
				var speed := 249.0 if cincia else 184.0
				rival += aim * (330.0 if provoked else speed) * dt
			else:
				ai = Ai.FEINT if champion else Ai.AIM
				ai_time = 0.23 if provoked else (0.32 if cincia else 0.48)
				effect.emit("scratch", rival, aim)
		Ai.FEINT:
			# Il Moro finge uno scatto. La mira resta mobile fino alla vera battuta.
			if ai_time < 0.15:
				rival += aim * dt * 255.0
			if ai_time <= 0:
				ai = Ai.REAIM
				ai_time = 0.32
				effect.emit("feint",rival,aim)
		Ai.AIM, Ai.REAIM:
			if stage==Rival.RETURN:
				var flank := rival + aim.orthogonal()*dt*310.0
				if flank.length()<RADIUS-20: rival = flank
			aim = rival.direction_to(player)
			if ai_time <= 0:
				ai = Ai.LOCK
				ai_time = 0.22 if cincia else 0.24
				if champion:
					if follow_up:
						travel = minf(gap + (236.0 if provoked else 208.0), 515.0)
					else:
						travel = _short_lunge(gap, 330.0)
				elif cincia:
					reckless_retreat = provoked
					travel = _short_lunge(gap, 300.0 if provoked else 215.0)
				else:
					travel = minf(gap + 218.0, 568.0) if provoked else minf(gap + 142.0, 480.0)
				if stage==Rival.RANDA or (stage==Rival.FARO and follow_up):
					# La coda della carica piega verso la stessa ala segnalata a terra.
					bend = (0.82 if stage==Rival.RANDA else -0.55)
					tail = minf(190.0,travel*0.52)
					travel -= tail
					ai_time = 0.32
				if not champion or follow_up:
					provoked = false
				effect.emit("lock", rival, aim)
		Ai.LOCK:
			if ai_time <= 0:
				ai = Ai.CHARGE
				effect.emit("rush", rival, aim)
		Ai.CHARGE:
			var speed := 945.0 if cincia else (885.0 if champion else CHARGE_SPEED)
			var stride := minf(travel, speed * dt)
			rival += aim * stride
			travel -= stride
			if travel <= 0.0:
				if tail>0:
					aim = aim.rotated(bend)
					travel = tail
					tail = 0
				elif champion and not follow_up:
					follow_up = true
					ai = Ai.REAIM
					ai_time = 0.36
					effect.emit("scratch",rival,aim)
				else:
					follow_up = false
					ai = Ai.BRAKE
					ai_time = 0.52 if cincia else (0.74 if champion else 0.77)
		Ai.BRAKE, Ai.HIT:
			if ai_time <= 0:
				if cincia and ai == Ai.BRAKE and not provoked:
					ai = Ai.RETREAT
					aim = rival.direction_to(player)
					ai_time = 0.42 if reckless_retreat else 0.26
				else:
					ai = Ai.SEEK
		Ai.RETREAT:
			var back := rival - aim * dt * (475.0 if reckless_retreat else 310.0)
			if ai_time <= 0 or (not reckless_retreat and back.length() >= RADIUS - 12):
				ai = Ai.SEEK
			else:
				rival = back
	rival += knock * dt
	knock = knock.move_toward(Vector2.ZERO, 2000 * dt)

func _short_lunge(gap: float, reach: float) -> float:
	# La prima stoccata arriva a contatto, senza inseguire oltre il bersaglio.
	return clampf(gap - 28.0, 0.0, reach)

func _contacts() -> void:
	var gap := player.distance_to(rival)
	var normal := player.direction_to(rival) if gap > 0.001 else facing
	if move == Move.PUSH and not connected and gap < CONTACT + 27 and axis.dot(normal) > 0.55:
		connected = true
		if exposed:
			if bet==Bet.OPEN: struck = true
			knock = normal * (1290.0 if cincia else (1010.0 if champion else 810.0)) * (1.16 if long_push else 1.0)
			if book.style==Book.Style.LIGHT: knock *= 0.91
			if book.style==Book.Style.HEAVY: knock *= 1.13
			ai = Ai.HIT
			ai_time = 0.55
			effect.emit("smash", rival, normal)
		else:
			impulse = -normal * 360.0
			effect.emit("block", player, -normal)
	if gap >= CONTACT:
		return
	if ai == Ai.CHARGE:
		follow_up = false
		provoked = false
		impulse = (aim - normal).normalized() * (1005.0 if cincia else 1000.0)
		move = Move.STUN
		move_time = 0.39
		ai = Ai.BRAKE
		ai_time = 0.24 if cincia else 0.58
		effect.emit("smash", player, impulse.normalized())
	# Lo scarto sposta davvero le zampe, senza invulnerabilità.
	var overlap := CONTACT - gap
	var share := 0.92 if ai in [Ai.AIM, Ai.FEINT, Ai.REAIM, Ai.LOCK, Ai.CHARGE] else 0.5
	player -= normal * overlap * share
	rival += normal * overlap * (1.0 - share)

func _score() -> void:
	var out_p := player.length() > RADIUS
	var out_b := rival.length() > RADIUS
	if not out_p and not out_b:
		return
	winner = -1 if out_p and out_b else (0 if out_b else 1)
	if bet == Bet.OPEN:
		if winner==0 and promise==Promise.STRIKE and not struck:
			_break_promise()
		elif winner == 0:
			bet = Bet.WON
			coins += reward
			effect.emit("coin",player,Vector2.UP)
		elif winner == 1:
			bet = Bet.LOST
			effect.emit("lost",player,Vector2.DOWN)
		else:
			bet = Bet.REFUND
			coins += 1
	if winner >= 0:
		scores[winner] += 1
	phase = Phase.END if 2 in scores else Phase.POINT
	if phase==Phase.END and not practice:
		var old_level := book.level()
		if winner==0:
			last_prize = 2 if book.last(name_of_rival())==1 else 1
			coins += last_prize
			if champion:
				medal = 2 if bet == Bet.WON else 1
		book.record(name_of_rival(),winner,harbor,medal)
		if book.level()>old_level: unlocked = book.level()
	phase_time = 0.0
	var at := rival if out_b else player
	effect.emit("point", at, at.normalized())
