extends SceneTree

const Match = preload("res://duello.gd")
const DT := 1.0/120.0
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _initialize() -> void:
	call_deferred("test")

func song(m: Match) -> void:
	for i in 50:
		m.step(DT,Vector2.ZERO,false,false,i==0)

func test_song() -> void:
	var m := Match.new()
	song(m)
	check(m.provoked and m.bet==Match.Bet.NONE and m.coins==0,"canto libero")
	m.start_day(true)
	var initial := m.player
	m.step(DT,Vector2.RIGHT,false,false,true)
	check(m.move==Match.Move.CROW and m.player==initial and m.coins==1,"immobile senza addebito anticipato")
	m.ai = Match.Ai.CHARGE
	m.rival = m.player + Vector2(68,0)
	m.aim = Vector2.LEFT
	m.travel = 200
	m.step(DT,Vector2.ZERO,false,false)
	check(m.move==Match.Move.STUN and m.bet==Match.Bet.NONE and m.coins==1,"canto interrotto")
	m.start_day(true)
	m.coins = 2
	song(m)
	check(m.bet==Match.Bet.OPEN and m.coins==1,"punta una moneta")
	m.step(DT,Vector2.ZERO,true,false)
	check(m.bet==Match.Bet.BROKEN and m.coins==1,"spinta rompe il patto")
	m.rival = Vector2(364,0)
	m.ai = Match.Ai.BRAKE
	m.ai_time = 0.1
	m.step(DT,Vector2.ZERO,false,false)
	check(m.scores==[1,0] and m.coins==1,"punto vinto con promessa rotta")
	for result in [0,1,-1]:
		m.start_day(true)
		song(m)
		m.ai = Match.Ai.BRAKE
		m.ai_time = 0.2
		if result!=0: m.player = Vector2(-365,0)
		if result!=1: m.rival = Vector2(365,0)
		for i in 10: m.step(DT,Vector2.ZERO,false,false)
		check(m.winner==result and m.coins==[2,0,1][result],"saldo unico "+str(result))
	m.start_day(true)
	var retreats := false
	for i in 300:
		m.step(DT,Vector2.ZERO,i==0,false)
		if m.ai==Match.Ai.RETREAT: retreats = true
	check(retreats,"Cincia si ritira")

enum Plan { BAIT, COUNTER, TURN, RETREAT, MASH }

func play_match(m: Match, plan: int, sing: bool, remaining := 0.14) -> void:
	var sang := false
	var dodges := 0
	var countered := false
	for i in 1800:
		if m.phase==Match.Phase.END: break
		if m.phase==Match.Phase.POINT:
			sang = false
			dodges = 0
			countered = false
			m.step(DT,Vector2.ZERO,false,false)
			continue
		var bait := m.player.x > -284 and dodges==0 and plan not in [Plan.COUNTER,Plan.TURN]
		var dodge := m.ai==Match.Ai.LOCK and m.ai_time < remaining and m.move==Match.Move.WALK
		var dir := Vector2.LEFT if bait else Vector2.ZERO
		if dodge:
			dir = Vector2.DOWN
			if plan==Plan.TURN and dodges%2==1: dir = Vector2.RIGHT
			if m.stage==Match.Rival.FARO: dir.y *= -1
			if plan==Plan.RETREAT: dir = Vector2(1,1)
			dodges += 1
			countered = false
		var push := plan==Plan.COUNTER and dodges>0 and not dodge and not countered and m.move==Match.Move.WALK
		if push: countered = true
		if plan==Plan.MASH:
			dir = m.player.direction_to(m.rival)
			push = true
			dodge = false
		if plan==Plan.TURN and dodges==0 and m.player.x < -110:
			dir = Vector2.RIGHT
			bait = true
		if m.phase==Match.Phase.READY and plan==Plan.COUNTER: dir = Vector2.RIGHT
		m.step(DT,dir,push,dodge,sing and not bait and not sang)
		if m.move==Match.Move.CROW: sang = true

func test_piazza() -> void:
	var m := Match.new()
	for stage in 3:
		for plan in Plan.values():
			m.start_day(true,stage)
			play_match(m,plan,plan!=Plan.COUNTER and plan!=Plan.MASH)
			var expected: bool = plan==stage or (plan==Plan.RETREAT and not m.champion)
			check(m.scores[0]==(2 if expected else 0),"%s / %s %s" % [m.name_of_rival(),Plan.keys()[plan],m.scores])
			if expected and plan!=Plan.COUNTER:
				check(m.coins==3,"promessa mantenuta "+m.name_of_rival())
		for timing in [0.09,0.14,0.18]:
			m.start_day(true,stage)
			play_match(m,stage,false,timing)
			check(m.scores==[2,0],"senza canto %s %.2f %s" % [m.name_of_rival(),timing,m.scores])
	m.start_day(false)
	for stage in 3:
		check(m.stage==stage,"ordine avversari")
		play_match(m,stage,stage!=1)
		check(m.scores==[2,0] and m.coins==[1,2,5][stage],"torneo %d %s saldo %d" % [stage,m.scores,m.coins])
		check(m.medal==(2 if m.champion else 0),"ricamo")
		m.next_match()
	check(m.stage==3 and m.coins==5 and m.medal==0,"passaggio al Porto")
	for stage in range(3,6):
		check(m.stage==stage,"ordine del Porto")
		m.promise = [Match.Promise.ONE_DODGE,Match.Promise.STRIKE,Match.Promise.NO_PUSH][stage-3]
		play_match(m,stage-3,true)
		check(m.coins==[10,15,18][stage-3],"saldo Porto "+m.name_of_rival())
		check(m.scores==[2,0] and m.bet==Match.Bet.WON,"vittoria con promessa "+m.name_of_rival())
		m.next_match()
	check(m.stage==0 and m.coins==0 and m.book.port==2 and m.book.level()==3,"finale del Porto")
	check(m.book.wins("CINCIA")==2,"stessa rivale al Porto")
	for stage in range(3,6):
		var p := Match.new()
		p.start_day(true,stage)
		play_match(p,stage-3,false)
		check(p.scores==[2,0],"Porto senza canto "+p.name_of_rival())
	m.start_day(false)
	m.stage = Match.Rival.MORO
	m.coins = 1
	check(m.buy_stride() and not m.buy_stride() and m.coins==0,"costo rincorsa")
	m.step(DT,Vector2.ZERO,true,false)
	check(m.move_time>0.19,"durata rincorsa")
	m.scores = [0,1]
	m.player = Vector2(-380,0)
	m.step(DT,Vector2.ZERO,false,false)
	m.next_match()
	check(m.champion and not m.long_push and m.coins==0,"rivincita senza premio")
	for practice in [false,true]:
		if practice: m.start_day(true,Match.Rival.MORO)
		m.scores = [1,0]
		m.rival = Vector2(375,0)
		m.step(DT,Vector2.LEFT,false,false)
		check(m.medal==(0 if practice else 1) and m.coins==(1 if practice else 2),"coccarda semplice e allenamento")

func test_promises() -> void:
	var m := Match.new()
	check(not m.start_port(),"Porto bloccato")
	m.start_day(true,Match.Rival.MORO)
	m.promise = Match.Promise.ONE_DODGE
	play_match(m,Plan.TURN,true)
	check(m.coins==0 and m.book.mill==0 and m.book.last("IL MORO")==-1,"secondo scarto e isolamento")
	m.start_day(true,Match.Rival.BRUNO)
	m.promise = Match.Promise.STRIKE
	play_match(m,Plan.BAIT,true)
	check(m.coins==0 and m.scores==[2,0],"vittoria senza spinta perde la puntata")
	m.book.record("CINCIA",0,false,0)
	m.book.cycle()
	check(m.book.style==Match.Book.Style.LIGHT,"stile agile")
	m.book.record("IL MORO",0,false,1)
	m.book.cycle()
	check(m.start_port() and m.book.style==Match.Book.Style.HEAVY,"accesso diretto con stile")
	m.book.record("FARO",0,true,1)
	m.book.cycle()
	check(m.song_duration<Match.SONG,"canto breve")
	m.book.cycle()
	check(m.book.style==0,"ritorno al classico")

func test() -> void:
	test_promises()
	test_piazza()
	test_song()
	var m := Match.new()
	for i in 300:
		m.step(DT,Vector2.ZERO,false,false)
	check(m.phase==Match.Phase.READY,"attesa")
	for i in 2400:
		m.step(DT,Vector2.ZERO,i==0,false)
		if m.phase==Match.Phase.END: break
	check(m.scores==[0,2],"Bruno deve poter vincere")
	m.restart()
	check(m.scores==[0,0],"rivincita")
	m.phase = Match.Phase.PLAY
	m.player = Vector2(-362,0)
	m.rival = Vector2(362,0)
	m.impulse = Vector2(-420,0)
	m.knock = Vector2(420,0)
	m.ai = Match.Ai.HIT
	m.ai_time = 0.2
	m.step(DT,Vector2.ZERO,false,false)
	check(m.phase==Match.Phase.POINT and m.scores==[0,0],"uscita simultanea")
	m.restart()
	for i in 1500:
		var bait := m.phase==Match.Phase.READY or m.player.x > -268
		var dodge := m.ai==Match.Ai.LOCK and m.ai_time < 0.13
		var dir := Vector2.DOWN if dodge else (Vector2.LEFT if bait else Vector2.ZERO)
		m.step(DT,dir,false,dodge)
		if m.phase==Match.Phase.END: break
	check(m.scores==[2,0],"esca e scarto "+str(m.scores))
	m.restart()
	m.player = Vector2(135,0)
	m.rival = Vector2(250,0)
	m.ai = Match.Ai.BRAKE
	m.ai_time = 0.68
	for i in 90:
		m.step(DT,Vector2.ZERO,i==0,false)
	check(m.scores==[1,0],"spinta dopo la carica")
	m.restart()
	m.phase = Match.Phase.PLAY
	m.ai = Match.Ai.LOCK
	m.ai_time = 0.1
	m.travel = 400
	var locked := m.aim
	for i in 25:
		m.step(DT,Vector2.DOWN,false,false)
	check(m.aim == locked and m.ai == Match.Ai.CHARGE,"direzione bloccata")
	m.restart()
	m.player = Vector2(-50,0)
	m.rival = Vector2(50,0)
	m.ai = Match.Ai.AIM
	m.ai_time = 0.4
	for i in 30:
		m.step(DT,Vector2.ZERO,i==0,false)
	check(m.rival.x < 60 and m.player.x < -50,"parata frontale")
	var view = load("res://cortile.tscn").instantiate()
	view.album_path = "user://verifica_%s.cfg" % Time.get_ticks_usec()
	root.add_child(view)
	current_scene = view
	await create_timer(0.35).timeout
	if DisplayServer.get_name() != "headless" and OS.has_environment("CERCHIO_SHOT"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("CERCHIO_SHOT"))
	var expected_pause := false
	for k in [KEY_J,KEY_ESCAPE,KEY_ESCAPE,KEY_R,KEY_K]:
		var e := InputEventKey.new()
		e.pressed = true
		e.keycode = k
		root.push_input(e,true)
		await physics_frame
		await physics_frame
		match k:
			KEY_ESCAPE:
				expected_pause = not expected_pause
				check(view.paused == expected_pause,"pausa")
			KEY_J: check(view.game.move==Match.Move.PUSH,"J")
			KEY_R: check(view.game.phase==Match.Phase.READY,"R")
			KEY_K: check(view.game.move==Match.Move.DODGE,"K")
	view.game.scores = [1,0]
	view.game.rival = Vector2(375,0)
	await physics_frame
	await physics_frame
	check(view.game.phase==Match.Phase.END,"fine incontro")
	var rematch := InputEventKey.new()
	rematch.keycode = KEY_ENTER
	rematch.pressed = true
	root.push_input(rematch,true)
	await process_frame
	check(view.game.phase==Match.Phase.READY and view.game.scores==[0,0],"Invio dopo vittoria")
	check(view.game.cincia and view.game.coins==1,"passaggio da Bruno a Cincia")
	await create_timer(0.1).timeout
	if DisplayServer.get_name() != "headless" and OS.has_environment("CERCHIO_SHOT"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("CERCHIO_SHOT").get_base_dir().path_join("cincia.png"))
	var canto := InputEventKey.new()
	canto.keycode = KEY_L
	canto.pressed = true
	root.push_input(canto,true)
	await create_timer(0.55).timeout
	check(view.game.bet==Match.Bet.OPEN,"L avvia canto e puntata")
	view.paused = true
	await create_timer(0.65).timeout
	view.paused = false
	rematch.keycode = KEY_3
	root.push_input(rematch,true)
	await process_frame
	check(view.game.champion and view.game.practice,"3 seleziona il campione")
	rematch.keycode = KEY_F
	root.push_input(rematch,true)
	await process_frame
	check(view.game.long_push and view.game.coins==0,"F acquista la rincorsa")
	if DisplayServer.get_name() != "headless" and OS.has_environment("CERCHIO_SHOT"):
		var folder := OS.get_environment("CERCHIO_SHOT").get_base_dir()
		view.game.start_day(false)
		view.game.stage = Match.Rival.MORO
		view.game.coins = 2
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("campione.png"))
		view.game.scores = [1,0]
		view.game.phase = Match.Phase.PLAY
		view.game.rival = Vector2(375,0)
		view.game.bet = Match.Bet.OPEN
		await create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("premio.png"))
		var record := ConfigFile.new()
		check(view.game.book.mill==2 and record.load(view.album_path)==OK and record.get_value("piazza","coccarda",0)==2,"albo")
		rematch.keycode = KEY_ENTER
		root.push_input(rematch,true)
		await process_frame
		for k in [KEY_Q,KEY_E]:
			rematch.keycode = k
			root.push_input(rematch,true)
			await process_frame
		check(view.game.harbor and view.game.promise==1 and view.game.book.style==1,"ingresso al Porto e scelte")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("porto.png"))
		rematch.keycode = KEY_4
		root.push_input(rematch,true)
		await process_frame
		check(view.game.harbor and view.game.coins==0,"4 accesso diretto senza monete")
		view.game.stage = Match.Rival.RETURN
		view.game.book.record("CINCIA",0,false,0)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("rivincita.png"))
		var saved := Match.Book.new()
		saved.load_from(view.album_path)
		check(saved.mill==2 and saved.style==1 and saved.wins("IL MORO")==1,"ricarica albo")
		var legacy := ConfigFile.new()
		legacy.set_value("piazza","coccarda",2)
		var legacy_path := folder.path_join("fase3.cfg")
		check(legacy.save(legacy_path)==OK,"fixture fase 3")
		var migrated := Match.new()
		migrated.book.load_from(legacy_path)
		check(migrated.start_port() and migrated.book.level()==2,"coccarda fase 3")
		migrated.book.record("IL MORO",0,false,1)
		check(migrated.book.mill==2,"ricamo conservato")
	await create_timer(1.65).timeout
	view.queue_free()
	await process_frame
	print("CERCHIO failures=",failures)
	quit(failures)
