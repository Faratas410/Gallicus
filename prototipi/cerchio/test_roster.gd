extends SceneTree
const Roster = preload("res://roster.gd")
const Rules = preload("res://duello.gd")
var fails := 0
var asked := []

func check(ok: bool, label: String) -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label)

func fetch(file: String) -> Texture2D:
	asked.append(file)
	var tex := PlaceholderTexture2D.new()
	tex.size = Vector2(1672,941) if file == "porto.png" else Vector2(1254,1254)
	return tex

func fixture(stage: int) -> Dictionary:
	var rects := []
	var feet := []
	for i in 9:
		var x := (i % 3) * 418
		var y := (i / 3) * 418
		rects.append([x+20, y+20, 370, 360])
		feet.append([x+200, y+370])
	return {"stage":stage, "name":Roster.SLOTS[stage][0], "file":Roster.SLOTS[stage][1],
		"size":[1254,1254], "px":0.3, "rects":rects, "feet":feet}

func run(list: Array, plate: Variant = null) -> Dictionary:
	return Roster.build(JSON.stringify({"version":1,"rivals":list,"porto":plate}), fetch)

func _init() -> void:
	print(Rules.Rival)
	check(Rules.Rival.BRUNO == 0 and Rules.Rival.RANDA == 3, "enum anchors")
	var files := ["cincia.png","moro.png","randa.png","cincia_porto.png","faro.png"]
	var all := []
	for s in range(1,6): all.append(fixture(s))
	var good := run(all, {"file":"porto.png","size":[1672,941]})
	check(good.rivals.size() == 5 and good.porto != null, "all valid")
	check(asked == files + ["porto.png"], "stage to file identity")
	check(Roster.load_all("res://art/__absent__.json").rivals.is_empty(), "absent")
	for text in ["", "{", "[]", "null", "{\"version\":1}", "{\"version\":2,\"rivals\":[]}"]:
		check(Roster.build(text, fetch).rivals.is_empty(), "malformed: " + text)
	var bad := {
		"wrong name": func(e): e.name = "Faro",
		"wrong file": func(e): e.file = "faro.png",
		"traversal": func(e): e.file = "../cincia.png",
		"file type": func(e): e.file = 7,
		"stage range": func(e): e.stage = 6,
		"stage fraction": func(e): e.stage = 1.5,
		"size mismatch": func(e): e.size = [1255,1254],
		"px string": func(e): e.px = "0.3",
		"px range": func(e): e.px = 9.0,
		"eight rects": func(e): e.rects.pop_back(),
		"fractional rect": func(e): e.rects[0][0] = 20.5,
		"negative rect": func(e): e.rects[0][0] = -1,
		"out of bounds": func(e): e.rects[8][2] = 900,
		"foot outside": func(e): e.feet[0] = [900,900],
		"null foot": func(e): e.feet[4] = null,
		"swapped pose": func(e): e.rects.reverse(); e.feet.reverse()}
	for label in bad:
		var e := fixture(1)
		bad[label].call(e)
		var got := run([e, fixture(2)])
		check(not got.rivals.has(1) and got.rivals.has(2), label)
	check(run([fixture(1), fixture(1)]).rivals.is_empty(), "duplicate stage")
	var inf_text := JSON.stringify({"version":1,"rivals":[fixture(1)]}).replace("0.3", "1e999")
	check(Roster.build(inf_text, fetch).rivals.is_empty(), "non-finite px")
	check(run([], {"file":"../porto.png","size":[1672,941]}).porto == null, "porto path")
	check(run([], {"file":"porto.png","size":[1536,1024]}).porto == null, "porto size")
	print("fails: ", fails)
	quit(1 if fails else 0)
