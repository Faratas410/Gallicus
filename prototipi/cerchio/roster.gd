extends RefCounted
# View-only art loader, called once from _ready.
const MANIFEST := "res://art/roster.json"
const MAX_BYTES := 65536
# Identity and paths are fixed here; the manifest can only confirm them.
const SLOTS := {
	1: ["Cincia", "cincia.png"],
	2: ["Il Moro", "moro.png"],
	3: ["Randa", "randa.png"],
	4: ["Cincia Porto", "cincia_porto.png"],
	5: ["Faro", "faro.png"]}
const PORTO := "porto.png"

static func load_all(path := MANIFEST) -> Dictionary:
	var out := {"rivals": {}, "porto": null}
	if not FileAccess.file_exists(path): return out
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		push_warning("roster: unreadable or oversized manifest")
		return out
	return build(file.get_as_text(), _texture)

static func build(text: String, fetch: Callable) -> Dictionary:
	var out := {"rivals": {}, "porto": null}
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("roster: malformed manifest")
		return out
	var root: Dictionary = json.data
	var list: Variant = root.get("rivals")
	if _int(root.get("version"), 1, 1) != 1 or typeof(list) != TYPE_ARRAY or list.size() > 5:
		push_warning("roster: unsupported manifest")
		return out
	var seen := {}
	for raw in list:
		var stage := -1
		if typeof(raw) == TYPE_DICTIONARY:
			stage = _int(raw.get("stage"), 1, 5)
		if stage < 0:
			push_warning("roster: entry without a valid stage")
			continue
		if seen.has(stage):
			out.rivals.erase(stage) # Ambiguous: use neither.
			push_warning("roster: duplicate stage %d" % stage)
			continue
		seen[stage] = true
		var entry := _rival(raw, SLOTS[stage], fetch)
		if entry.is_empty():
			push_warning("roster: stage %d rejected" % stage)
		else:
			out.rivals[stage] = entry
	if root.get("porto") != null:
		out.porto = _plate(root.get("porto"), fetch)
		if out.porto == null: push_warning("roster: porto rejected")
	return out

static func _rival(raw: Dictionary, slot: Array, fetch: Callable) -> Dictionary:
	if not _same(raw.get("name"), slot[0]) or not _same(raw.get("file"), slot[1]): return {}
	var scale: Variant = raw.get("px")
	if typeof(scale) != TYPE_FLOAT and typeof(scale) != TYPE_INT: return {}
	var px := float(scale)
	if not is_finite(px) or px < 0.15 or px > 0.60: return {}
	var size := _ints(raw.get("size"), 2)
	var rows: Variant = raw.get("rects")
	var pins: Variant = raw.get("feet")
	if size.is_empty() or size[0] < 3 or size[1] < 3 or typeof(rows) != TYPE_ARRAY or typeof(pins) != TYPE_ARRAY: return {}
	if rows.size() != 9 or pins.size() != 9: return {}
	var sheet := Rect2i(0, 0, size[0], size[1])
	var rects: Array[Rect2] = []
	var feet: Array[Vector2] = []
	for i in 9:
		var r := _ints(rows[i], 4)
		var p := _ints(pins[i], 2)
		if r.is_empty() or p.is_empty() or r[2] < 1 or r[3] < 1: return {}
		var box := Rect2i(r[0], r[1], r[2], r[3])
		var foot := Vector2i(p[0], p[1])
		if not sheet.encloses(box) or not box.has_point(foot): return {}
		# Pose order is a row-major 3x3 sheet: catches swapped poses.
		var mid := box.get_center()
		if mid.x * 3 / size[0] != i % 3 or mid.y * 3 / size[1] != i / 3: return {}
		rects.append(Rect2(box))
		feet.append(Vector2(foot))
	var tex: Texture2D = fetch.call(slot[1])
	if tex == null or tex.get_size() != Vector2(size[0], size[1]): return {}
	# Raise cues above tall sprites; same clearance as Bruno.
	var top := (feet[0].y - rects[0].position.y) * px
	return {"tex": tex, "px": px, "rects": rects, "feet": feet, "lift": maxf(14.0, top - 105.0)}

static func _plate(raw: Variant, fetch: Callable) -> Texture2D:
	if typeof(raw) != TYPE_DICTIONARY or not _same(raw.get("file"), PORTO): return null
	var size := _ints(raw.get("size"), 2)
	if size.is_empty() or size[0] < 1280 or size[1] < 720: return null
	var aspect := float(size[0]) / float(size[1])
	if absf(aspect / (1288.0 / 728.0) - 1.0) > 0.03: return null
	var tex: Texture2D = fetch.call(PORTO)
	if tex == null or tex.get_size() != Vector2(size[0], size[1]): return null
	return tex

static func _texture(file: String) -> Texture2D:
	var path := "res://art/" + file # Only SLOTS/PORTO constants reach here.
	if not ResourceLoader.exists(path): return null
	return load(path) as Texture2D

static func _same(v: Variant, expected: String) -> bool:
	return typeof(v) == TYPE_STRING and v == expected

static func _int(v: Variant, lo: int, hi: int) -> int:
	if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT: return -1
	var f := float(v)
	if not is_finite(f) or f != floorf(f) or f < lo or f > hi: return -1
	return int(f)

static func _ints(v: Variant, count: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	if typeof(v) != TYPE_ARRAY or v.size() != count: return out
	for item in v:
		var n := _int(item, 0, 8192)
		if n < 0: return PackedInt32Array()
		out.append(n)
	return out
