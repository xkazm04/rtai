extends Node
## n33 fight 04e: the katana crescent per frame at --ppm (32), facings 0/90/180/270, swings 1 and 2
## (the second press buffered). Each row is CrescentMetric.of the frame just drawn, sampled before
## the next fixed tick (as move_measure). --strips (windowed) also saves each frame's crop.

const KNOWN_FLAGS: PackedStringArray = ["--out", "--ppm", "--strips", "--facings"]
const RUN_TICKS: int = 36000
const AGES: int = 64
const SECOND_PRESS: int = 6

var _out: String
var _ppm: int = 32
var _film: bool
var _facings: PackedInt32Array = PackedInt32Array([0, 90, 180, 270])
var _index: int = 0
var _take: MoveTake
var _swipe: RivetSwipeView
var _gen: int = 0
var _was_cut: bool = false
var _rows: Array[Dictionary] = []
var _doc: Dictionary = {}


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_out = args.text("--out")
	_ppm = int(args.number("--ppm", 32.0))
	_film = args.has("--strips")
	if args.has("--facings"):
		_facings = PackedInt32Array()
		for f: String in args.text("--facings").split(","):
			@warning_ignore("return_value_discarded")
			_facings.append(int(f))
	if not _out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("expected an absolute --out directory")
		return
	if _film and DisplayServer.get_name() == "headless":
		_fail("strip capture requires a renderer")
		return
	ViewMode.select("tilt70")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	process_priority = -1000
	if _film:
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_capture)


func _process(_dt: float) -> void:
	if _take == null:
		if _index == _facings.size():
			_finish()
			return
		_open()
		return
	if _take.age >= -1:
		_record()
	if _take.age == AGES:
		_doc[str(_facings[_index])] = _rows
		_take.close()
		_take.free()
		_take = null
		_index += 1
		return
	_take.age += 1
	_take.input.pressing = _take.age == 0 or _take.age == SECOND_PRESS
	_take.session.step()


func _open() -> void:
	_take = MoveTake.new()
	_take.input.aim = Vector2.from_angle(deg_to_rad(float(_facings[_index])))
	add_child(_take)
	_rows = []
	_gen = 0
	_was_cut = false
	if not _take.open(&"katana", _ppm):
		_fail("cannot open the katana take at facing %d" % _facings[_index])
		return
	_swipe = _take._swipe


func _record() -> void:
	var cut: bool = _swipe._angles.size() > 0 and _swipe._after == 0
	if cut and not _was_cut:
		_gen += 1
	_was_cut = cut
	var row: Dictionary = CrescentMetric.of(_swipe)
	row["t"] = _take.age
	row["swing"] = _gen
	row["wind"] = _swipe._wind
	row["after"] = _swipe._after
	row["n"] = _swipe._angles.size()
	_rows.append(row)


func _capture() -> void:
	if _take == null or _take.age < -1:
		return
	var dir: String = _out.path_join("f%03d" % _facings[_index])
	if DirAccess.make_dir_recursive_absolute(dir) != OK or not _take.capture(dir):
		_fail("could not capture facing %d at %d" % [_facings[_index], _take.age])


func _finish() -> void:
	var doc: Dictionary = {"ppm": _ppm, "facings": _doc}
	var file: FileAccess = FileAccess.open(
		_out.path_join("crescent_%d.json" % _ppm), FileAccess.WRITE
	)
	if file == null or not file.store_string(JSON.stringify(doc, " ", false) + "\n"):
		_fail("cannot save the crescent rows")
		return
	set_process(false)
	get_tree().quit()


func _fail(msg: String) -> void:
	Log.error("crescent_probe", msg)
	set_process(false)
	get_tree().quit(1)
