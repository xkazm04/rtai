extends Node
## One Godot process per weapon. Dedicate a fresh gauntlet street to each strip so floor
## marks, shots, fighter ids, random streams and signature pieces cannot cross cells.

const KNOWN_FLAGS: PackedStringArray = ["--weapon", "--kinds", "--out", "--ppm", "--machine-jolt"]
const NEEDS_WINDOW: bool = true
var _weapon: StringName
var _kinds: PackedStringArray
var _out: String
var _ppm: int
var _index: int = 0
var _take: MatrixTake
var _rows: Array[Dictionary] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_weapon = StringName(args.text("--weapon"))
	_kinds = args.text("--kinds").split(",", false)
	_out = args.text("--out")
	_ppm = int(args.number("--ppm", 64))
	if not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS):
		_fail("unknown matrix flag")
		return
	if _weapon == &"" or _kinds.is_empty() or not _out.is_absolute_path() or _ppm not in [32, 64]:
		_fail("expected weapon, kinds, ppm (32 or 64) and absolute output directory")
		return
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("unable to create output directory")
		return
	ViewMode.select("tilt70")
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
		var fields: Dictionary = _take.finish()
		if not _take.error.is_empty():
			_fail(_take.error)
			return
		var row: Dictionary = _rows[-1]
		row["death" if _take.lethal else "hit"] = fields
		_take.close()
		_take.free()
		_take = null
		_index += 1
	else:
		_take.advance()


func _next() -> void:
	if _index == 2 * _kinds.size():
		var file: FileAccess = FileAccess.open(
			_out.path_join(String(_weapon) + ".json"), FileAccess.WRITE
		)
		if file == null or not file.store_string(JSON.stringify(_rows, "  ") + "\n"):
			_fail("unable to write weapon rows")
			return
		set_process(false)
		get_tree().quit(0)
		return
	_take = MatrixTake.new()
	_take.weapon = _weapon
	_take.kind = StringName(_kinds[_index >> 1])
	_take.lethal = _index % 2 == 1
	_take.out = _out
	_take.ppm = _ppm
	add_child(_take)
	if not _take.lethal:
		_rows.append({"weapon": String(_weapon), "kind": String(_take.kind)})
	_take.start()


func _capture() -> void:
	if _take != null and _take.error.is_empty():
		_take.capture()


func _fail(why: String) -> void:
	Log.error("matrix", why)
	set_process(false)
	get_tree().quit(1)
