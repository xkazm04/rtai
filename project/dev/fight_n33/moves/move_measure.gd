extends Node
## Samples the preceding frame before advancing the next fixed tick. Window mode additionally
## saves the three crops after RenderingServer draws that same sampled pose.

## n33 04c: --facing=<deg> aims the press (0 east, 90 toward the camera, 180, 270), --moves=<a,b>
## takes only those, --no-snap draws the kick without RivetLean's snap (the before).
const KNOWN_FLAGS: PackedStringArray = [
	"--out",
	"--commit",
	"--strips",
	"--pick-view",
	"--bot",
	"--controls",
	"--waves",
	"--pick",
	"--facing",
	"--moves",
	"--no-snap",
	"--claw-graze",
]
const RUN_TICKS: int = 216000
const MOVES: Array[StringName] = [
	&"claw",
	&"katana",
	&"electro_baton",
	&"plasma_sword",
	&"chainsaw",
	&"pistol",
	&"machine_pistol",
	&"gloria",
	&"gatling",
	&"hand_cannon",
	&"plasma_rifle",
	&"flamethrower",
	&"rocket_launcher",
	&"assault-rifle",
]
const FILM: Array[StringName] = [&"katana", &"claw", &"pistol"]

var _out: String
var _commit: String
var _film: bool
var _take: MoveTake
var _index: int = 0
var _moves: Array[StringName] = []
var _samples: Dictionary[StringName, Array] = {}
var _street: MoveStreet
var _seeds: bool
var _facing: float = 0.0


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_out = args.text("--out")
	_commit = args.text("--commit")
	_film = args.has("--strips")
	_seeds = args.has("--pick-view")
	if not _out.is_absolute_path() or _commit.length() != 40:
		_fail("expected absolute --out and full measured --commit")
		return
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("cannot create output directory")
		return
	if _film and DisplayServer.get_name() == "headless":
		_fail("strip capture requires a renderer")
		return
	_moves.assign(FILM if _film else MOVES)
	if args.has("--moves"):
		_moves.clear()
		for m: String in args.text("--moves").split(","):
			_moves.append(StringName(m))
	_facing = args.number("--facing", 0.0)
	RivetLean.snap = not args.has("--no-snap")
	ViewMode.select("tilt70")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	process_priority = -1000
	if _film:
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_capture)


func _process(_dt: float) -> void:
	if _seeds:
		_streets()
		return
	if _take == null:
		if _index == _moves.size():
			_finish()
			return
		_take = MoveTake.new()
		_take.aim = Vector2.from_angle(deg_to_rad(_facing))
		add_child(_take)
		if not _take.open(_moves[_index], 64 if _film else 32):
			_fail("cannot open empty take for %s" % _moves[_index])
		return
	if _take.age >= -1 and not _take.record():
		_fail("no posed card for %s at %d" % [_take.weapon, _take.age])
		return
	if _take.age == 90:
		_samples[_take.weapon] = _take.rows
		_take.close()
		_take.free()
		_take = null
		_index += 1
		return
	_take.advance()


func _streets() -> void:
	if _street != null:
		if not _street.waves.done:
			return
		# This callback precedes the post-pose observer. Wait for its final sampled tick.
		if _street.trace._tick != _street.session.stage.tick:
			return
		var path: String = _out.path_join("seed_%02d.json" % _street.measured_seed)
		if not _street.save(path, _commit):
			_fail("cannot write %s" % path)
			return
		_street.free()
		_street = null
		return
	if _index == 10:
		set_process(false)
		get_tree().quit()
		return
	_index += 1
	var game: Node = preload("res://dev/gauntlet/gauntlet.tscn").instantiate()
	game.set_script(MoveStreet)
	_street = game as MoveStreet
	_street.measured_seed = _index
	add_child(_street)


func _capture() -> void:
	if _take != null and _take.age >= -1 and not _take.capture(_out):
		_fail("could not capture %s at %d" % [_take.weapon, _take.age])


func _finish() -> void:
	var doc: Dictionary = {
		"measured_commit": _commit,
		"ppm": 64 if _film else 32,
		"moves": _samples,
		"facing_deg": _facing,
		"snap": RivetLean.snap,
	}
	var file: FileAccess = FileAccess.open(_out.path_join("phase_ticks.json"), FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(doc) + "\n"):
		_fail("cannot save phase readings")
		return
	set_process(false)
	get_tree().quit()


func _fail(msg: String) -> void:
	Log.error("move_measure", msg)
	set_process(false)
	get_tree().quit(1)
