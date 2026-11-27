extends Node
## n33 03i: the struck figure's luma and near-black share on the tick before a hit and +0, +1, +2,
## +4 after it, per kind, each take played twice (shown, then without the victim: the plate).
## Writes <out>/flash.json and <out>/<kind>.png (the shown crops, -1 .. +4, left to right).

const KNOWN_FLAGS: PackedStringArray = ["--weapon", "--kinds", "--out", "--ppm", "--tint", "--feel"]
const NEEDS_WINDOW: bool = true
const TINTS: PackedStringArray = ["print", "raw", "card"]
var _weapon: StringName
var _kinds: PackedStringArray
var _out: String
var _ppm: int
var _tint: String
var _index: int = 0
var _take: FlashTake
var _shown: Array[Image] = []
var _rows: Array[Dictionary] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_weapon = StringName(args.text("--weapon", "pistol"))
	_kinds = args.text("--kinds").split(",", false)
	_out = args.text("--out")
	_ppm = int(args.number("--ppm", 32))
	_tint = args.text("--tint", "print")
	if not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS):
		_fail("unknown flash flag")
		return
	if _kinds.is_empty() or not _out.is_absolute_path() or _ppm not in [32, 64]:
		_fail("expected kinds, ppm (32 or 64) and an absolute output directory")
		return
	if _tint not in TINTS or DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("bad --tint or output directory")
		return
	ViewMode.select("tilt70")
	FlashStats.dress_tint(_tint)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	process_priority = -1000
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_capture)


func _process(_delta: float) -> void:
	if _take == null:
		_next()
		return
	if not _take.error.is_empty():
		_fail(_take.error)
	elif _take.ended:
		_done()
	else:
		_take.advance()


func _next() -> void:
	if _index == 2 * _kinds.size():
		var doc: Dictionary = {
			"schema": "gtai.flash-probe/1",
			"weapon": String(_weapon),
			"ppm": _ppm,
			"tint": _tint,
			"feel": HitFeel.feel_flag(),
			"offsets": FlashTake.OFFSETS,
			"rows": _rows
		}
		var file: FileAccess = FileAccess.open(_out.path_join("flash.json"), FileAccess.WRITE)
		if file == null or not file.store_string(JSON.stringify(doc, "  ") + "\n"):
			_fail("unable to write flash.json")
			return
		set_process(false)
		get_tree().quit(0)
		return
	_take = FlashTake.new()
	_take.weapon = _weapon
	_take.kind = StringName(_kinds[_index >> 1])
	_take.hidden = _index % 2 == 1
	_take.lethal = false
	_take.out = _out
	_take.ppm = _ppm
	add_child(_take)
	_take.start()


func _done() -> void:
	var fields: Dictionary = _take.finish()
	if not _take.hidden:
		_shown = _take.crops.duplicate()
	else:
		var row: Dictionary = {"kind": fields["kind"], "contact_tick": fields["contact_tick"]}
		var frames: Array[Dictionary] = []
		for i: int in _shown.size():
			var r: Dictionary = FlashStats.read(_shown[i], _take.crops[i])
			r["offset"] = FlashTake.OFFSETS[i]
			frames.append(r)
		row["frames"] = frames
		_rows.append(row)
		_save_strip(str(fields["kind"]))
		Log.info("flash", "%s %s" % [fields["kind"], JSON.stringify(frames)])
	_take.close()
	_take.free()
	_take = null
	_index += 1


func _save_strip(kind: String) -> void:
	var side: int = _ppm * 3
	var strip: Image = Image.create_empty(side * _shown.size(), side, false, Image.FORMAT_RGB8)
	for i: int in _shown.size():
		strip.blit_rect(
			_shown[i], Rect2i(Vector2i.ZERO, Vector2i(side, side)), Vector2i(side * i, 0)
		)
	if strip.save_png(_out.path_join(kind + ".png")) != OK:
		_fail("could not save the %s strip" % kind)


func _capture() -> void:
	if _take != null and _take.error.is_empty():
		_take.capture()


func _fail(why: String) -> void:
	Log.error("flash", why)
	set_process(false)
	get_tree().quit(1)
