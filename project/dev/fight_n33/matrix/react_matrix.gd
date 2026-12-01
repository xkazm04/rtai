extends Node
## Each strip uses a fresh street. Pass --game-flags=--machine-jolt=off for the before sheet.

const KNOWN_FLAGS: PackedStringArray = [
	"--weapon",
	"--kinds",
	"--out",
	"--ppm",
	"--machine-jolt",
	"--human-flinch",
	"--prologue-splits",
	"--robot-wrecks",
	"--robot-deaths",
	"--robot-death-as",
	"--war-fatality",
	"--hit-answer",
	"--matrix-frame",
	"--war-saw-pop",
	"--war-overload",
	"--own-pieces",
]
const NEEDS_WINDOW: bool = true
var _weapon: StringName
var _kinds: PackedStringArray
var _out: String
var _ppm: int
var _line_frame: bool = false
var _index: int = 0
var _take: MatrixTake
var _rows: Array[Dictionary] = []


func _ready() -> void:
	_setup(ArenaArgs.parse(), KNOWN_FLAGS, "", 64)


func _setup(args: ArenaArgs, flags: PackedStringArray, default_weapon: String, ppm: int) -> void:
	_weapon = StringName(args.text("--weapon", default_weapon))
	_kinds = args.text("--kinds").split(",", false)
	_out = args.text("--out")
	_ppm = int(args.number("--ppm", ppm))
	_line_frame = args.text("--matrix-frame") == "line"
	if not args.values.keys().all(func(k: String) -> bool: return k in flags):
		_fail("unknown capture flag")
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
	elif not _take.error.is_empty():
		_fail(_take.error)
	elif _take.ended:
		var fields: Dictionary = _take.finish()
		if not _take.error.is_empty():
			_fail(_take.error)
			return
		_record(fields)
		_take.close()
		_take.free()
		_take = null
		_index += 1
	else:
		_take.advance()


func _next() -> void:
	if _index == 2 * _kinds.size():
		_finish()
		return
	_take = _new_take(_index % 2 == 1)
	_take.kind = StringName(_kinds[_index >> 1])
	_take.weapon = _weapon
	_take.out = _out
	_take.ppm = _ppm
	add_child(_take)
	_take.start()


func _new_take(second: bool) -> MatrixTake:
	var take: MatrixTake = MatrixTake.new()
	take.lethal = second
	take.line_frame = _line_frame
	return take


func _record(fields: Dictionary) -> void:
	if not _take.lethal:
		_rows.append({"weapon": String(_weapon), "kind": String(_take.kind)})
	_rows[-1]["death" if _take.lethal else "hit"] = fields


func _finish() -> void:
	_save(String(_weapon) + ".json", _rows)


func _save(filename: String, result: Variant) -> void:
	var file: FileAccess = FileAccess.open(_out.path_join(filename), FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(result, "  ") + "\n"):
		_fail("unable to write " + filename)
		return
	set_process(false)
	get_tree().quit(0)


func _capture() -> void:
	if _take != null and _take.error.is_empty():
		_take.capture()


func _fail(why: String) -> void:
	Log.error("matrix", why)
	set_process(false)
	get_tree().quit(1)
