extends Node
## n45 armed-body (dev): Rivet stands bare-handed, draws his gun, fires twice, runs, reloads
## (first running, then standing), puts it away, for each heading of `--rows` under each `--view`.
## `--gun=<pistol|gloria|machine_pistol>`. `--sheets=<abs dir>` saves one picture a view (a row a
## heading, a column a moment of SHOTS) and quits; without it (a film) the last view goes round.
## node tools/dev/run.mjs res://dev/rivet_motion/rivet_armed_body_strip.tscn --windowed
##   --view=tilt70,tilt --sheets=<dir> --n44=on --walk-collar-n45=on --armed-body-n45=on

const NEEDS_WINDOW: bool = true
const RUN_TICKS: int = 216000
const KNOWN_FLAGS: PackedStringArray = ["--gun", "--view", "--rows", "--sheets", "--ppm"]
const DRAWS: int = 40
const FIRES: PackedInt32Array = [80, 100]
const RUNS: Vector2i = Vector2i(118, 172)  ## First and last tick of the run.
const RELOADS: int = 148
const AWAY: int = 250  ## He puts it away; 25 ticks later the heading is over.
const SHOTS: PackedInt32Array = [36, 70, 81, 132, 140, 156, 166, 186, 200, 270]
const CROP: Vector2i = Vector2i(200, 215)
const FOOT: int = 45  ## Pixels of a crop under the ground he stands on.

var _args: ArenaArgs
var _views: PackedStringArray
var _rows: PackedStringArray
var _take: Take
var _row: int = 0
var _tick: int = 0
var _strips: Array[Image] = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_views = _args.text("--view", "tilt70,tilt").split(",")
	_rows = _args.text("--rows", "0,1,2,3,4,5,6,7").split(",")
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if _args.has("--sheets"):
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_crop)


func _process(_delta: float) -> void:
	if _take == null and not _open():
		return
	if _tick > AWAY + 25:
		_tick = 0
		_row += 1
		if _row == _rows.size():
			_row = 0
			if not _next():
				return
	_take.play(_rows[_row].to_int() * PI * 0.25, _tick)
	_tick += 1


func _open() -> bool:
	if _views.is_empty():
		get_tree().quit(0)
		return false
	ViewMode.select(_views[0])
	_take = Take.new()
	add_child(_take)
	var act: String = "none:" + _args.text("--gun", "pistol")
	var ok: bool = _take.open(act, int(_args.number("--ppm", 64.0)))
	if not ok:
		Log.error("armed-body", "no street, or no such gun")
		get_tree().quit(1)
	return ok


## Saves the view's picture and goes to the next view; false when it closed this one.
func _next() -> bool:
	if _args.has("--sheets"):
		_save()
	elif _views.size() == 1:
		return true
	_views.remove_at(0)
	_take.close()
	_take.free()
	_take = null
	return false


func _crop() -> void:
	if _take == null or not SHOTS.has(_tick - 1):
		return
	var from: Vector2i = Vector2i(_take.on_screen()) - Vector2i(CROP.x >> 1, CROP.y - FOOT)
	_strips.append(get_viewport().get_texture().get_image().get_region(Rect2i(from, CROP)))


func _save() -> void:
	var size: Vector2i = Vector2i(CROP.x * SHOTS.size(), CROP.y * _rows.size())
	var out: Image = Image.create(size.x, size.y, false, _strips[0].get_format())
	for i: int in _strips.size():
		@warning_ignore("integer_division")
		var cell: Vector2i = Vector2i(i % SHOTS.size(), i / SHOTS.size()) * CROP
		out.blit_rect(_strips[i], Rect2i(Vector2i.ZERO, CROP), cell)
	_strips.clear()
	var dir: String = _args.text("--sheets")
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(dir)
	var file: String = "strip_%s_%s.png" % [_args.text("--gun", "pistol"), _views[0]]
	Log.info("armed-body", "%s (%s)" % [file, error_string(out.save_png(dir.path_join(file)))])


## The course's street with this scene's own hands.
class Take:
	extends HalvesRun

	func play(heading: float, tick: int) -> void:
		var arena: CombatArena = _session.stage.arena
		var dir: Vector2 = Vector2.from_angle(heading)
		if tick == 0:
			arena.rivet.pos = _home
		hands.aim = dir
		hands.move = dir if tick >= RUNS.x and tick <= RUNS.y else Vector2.ZERO
		hands.press = &""
		if tick in [0, DRAWS, AWAY]:
			var armed: bool = arena.gun != null
			if armed != (tick == DRAWS):
				hands.press = &"weapon_next"
		elif tick == RELOADS and arena.gun != null:
			arena.gun.trigger.ammo = 1
			hands.press = &"reload"
		elif FIRES.has(tick) or FIRES.has(tick - 1):
			hands.press = &"fire"
		_session.step()
		_view.focus = arena.rivet.pos
