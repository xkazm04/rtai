extends Node
## n43 halves (dev): on an empty gauntlet street Rivet runs each of eight headings and acts on the
## way. Every `--act` (claw, roll, reload, fire, hit, none; comma list; `reload:gatling` names the
## weapon) is played under every `--view` (tilt70 the street, tilt the boss pitch), with `--pair`
## first with --halves-n43 (or the flag `--lane` names) off, then on, with `--rival` also
## HalvesRival. `--turn=<deg>` the aim off the heading, `--speed=<0..1>` of the stick,
## `--change=start|stop` (he starts or stops walking CHANGE_AT ticks into the act), `--sprint`.
## `--sheets=<abs dir>` saves one contact sheet a take: crops of him every `--every` ticks over
## `--span` ticks from the press, a row per heading (`--rows`), and quits. Without it (a film) the
## takes play one by one and the last goes round.
## node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=claw,reload
##   --view=tilt70,tilt --pair --sheets=<dir>
## n44: `--act=roll` presses the dodge (`--change=press`: out of standing); `--flag=<--name>` is the
## flag --pair switches (as `--lane`). `--from=<x>,<y>`: his start (clear of a bench);
## `--then=<action>@<tick>` presses again after the dodge (melee, fire, guard);
## `--still` holds the camera from the press on (larger crops, for the way he covers the ground).

const NEEDS_WINDOW: bool = true
const RUN_TICKS: int = 216000
const KNOWN_FLAGS: PackedStringArray = [
	"--act",
	"--turn",
	"--speed",
	"--change",
	"--sprint",
	"--sheets",
	"--every",
	"--span",
	"--ppm",
	"--rows",
	"--view",
	"--pair",
	"--rival",
	"--flag",
	"--from",
	"--still",
	"--then",
	"--lane",
]
const LEAD: int = 26
const CHANGE_AT: int = 6  ## Inside the first claw strike, after its wind-up.
const CROP: Vector2i = Vector2i(200, 200)
const STILL_CROP: Vector2i = Vector2i(440, 400)

var _args: ArenaArgs
var _takes: Array[PackedStringArray] = []
var _run: HalvesRun
var _dir: String
var _every: int
var _span: int
var _age: int = -LEAD
var _row: int = 0
var _rows: PackedInt32Array = []
var _strips: Array[Image] = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_dir = _args.text("--sheets")
	_every = int(_args.number("--every", 3.0))
	_span = int(_args.number("--span", 30.0))
	for r: String in _args.text("--rows", "0,1,2,3,4,5,6,7").split(","):
		@warning_ignore("return_value_discarded")
		_rows.append(int(r))
	for view: String in _args.text("--view", "tilt70").split(","):
		for act: String in _args.text("--act", "claw").split(","):
			for on: String in _arms():
				_takes.append(PackedStringArray([act, view, on]))
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if _dir != "":
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_crop)


func _process(_delta: float) -> void:
	if _run == null and not _open():
		return
	if _age > _span:
		_age = -LEAD
		_row += 1
		if _row == _rows.size():
			_row = 0
			if _dir != "":
				_save()
			if _dir != "" or _takes.size() > 1:
				_next()
				return
	_run.speed = _stick()
	_run.step(_rows[_row] * PI * 0.25, _age, _age == -LEAD)
	_age += 1


## The stick this tick: `--speed`, or none before (after) the change.
func _stick() -> float:
	var change: String = _args.text("--change")
	if change == "press":
		return 1.0 if _age >= 0 else 0.0
	var still: bool = _age < CHANGE_AT if change == "start" else _age >= CHANGE_AT
	return 0.0 if change != "" and still else _args.number("--speed", 1.0)


func _arms() -> PackedStringArray:
	if _args.has("--rival"):
		return PackedStringArray(["off", "rival", "on"])
	return PackedStringArray(["off", "on"] if _args.has("--pair") else [""])


func _open() -> bool:
	if _takes.is_empty():
		get_tree().quit(0)
		return false
	var take: PackedStringArray = _takes[0]
	if take[2] != "":
		var to: String = "on" if take[2] == "on" else "off"
		var flag: String = _args.text("--flag", _args.text("--lane", RivetHalves.FLAG))
		var line: PackedStringArray = ["--n44=on", flag + "=" + to]
		LaunchArgs.parse(OS.get_cmdline_user_args() + line)
	ViewMode.select(take[1])
	_run = HalvesRun.new()
	_run.rival = HalvesRival.new() if take[2] == "rival" else null
	_run.turn = deg_to_rad(_args.number("--turn", 0.0))
	var from: PackedStringArray = _args.text("--from", "7,0").split(",")
	_run.from = Vector2(from[0].to_float(), from[1].to_float())
	_run.hands.sprint = _args.has("--sprint")
	_run.still = _args.has("--still")
	_run.then = StringName(_args.text("--then").get_slice("@", 0))
	_run.then_at = _args.text("--then").get_slice("@", 1).to_int()
	add_child(_run)
	if not _run.open(take[0], int(_args.number("--ppm", 64.0))):
		Log.error("halves", "no street, or no weapon for %s" % take[0])
		get_tree().quit(1)
		return false
	return true


func _crop() -> void:
	var n: int = _age - 1
	if _run == null or n < 0 or n > _span or n % _every != 0:
		return
	var from: Vector2i = Vector2i(_run.on_screen()) - Vector2i(CROP.x >> 1, CROP.y - 70)
	if _run.still:
		from = (Vector2i(get_viewport().get_visible_rect().size) - STILL_CROP) / 2
	var size: Vector2i = STILL_CROP if _run.still else CROP
	_strips.append(get_viewport().get_texture().get_image().get_region(Rect2i(from, size)))


func _save() -> void:
	@warning_ignore("integer_division")
	var cols: int = _span / _every + 1
	var crop: Vector2i = _strips[0].get_size()
	var size: Vector2i = Vector2i(crop.x * cols, crop.y * _rows.size())
	var out: Image = Image.create(size.x, size.y, false, _strips[0].get_format())
	for i: int in _strips.size():
		@warning_ignore("integer_division")
		var cell: Vector2i = Vector2i(i % cols, i / cols) * crop
		out.blit_rect(_strips[i], Rect2i(Vector2i.ZERO, crop), cell)
	_strips.clear()
	var file: String = "_".join(_takes[0]).replace(":", "-") + ".png"
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_dir)
	Log.info("halves", "%s (%s)" % [file, error_string(out.save_png(_dir.path_join(file)))])


func _next() -> void:
	_takes.remove_at(0)
	_run.close()
	_run.free()
	_run = null
