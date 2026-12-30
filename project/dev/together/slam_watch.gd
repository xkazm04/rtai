extends Node
## n45 together: finds Rivet's slams on the run in a real fight and cuts him out of the picture.
## Any arena or street scene as its child. Environment:
##   GTAI_SLAM_SCENE  res:// path   GTAI_SLAM_OUT  a .png (absolute)   GTAI_SLAM_TICKS  how long
## Top rows: the raise on running legs, every third tick. Last rows: him acting on the run
## otherwise. The log names the ticks, for tools/film/take.mjs --unit=tick.

const NEEDS_WINDOW: bool = true
const SIDE: int = 150
const COLS: int = 10
const SLAMS: int = 40
const RUNS: int = 20
const RUN_GAP: int = 40
const EVERY: int = 3

var _eyes: DoctorEyes = DoctorEyes.new()
var _open: bool = false
var _slams: Array[Image] = []
var _runs: Array[Image] = []
var _ticks: Array[int] = []
var _last: int = -100
var _last_run: int = -100
var _want: Array[Image] = []


func _ready() -> void:
	process_priority = 1000
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	add_child((load(OS.get_environment("GTAI_SLAM_SCENE")) as PackedScene).instantiate())


func _process(_delta: float) -> void:
	_want = []
	_open = _open or _eyes.open(self)
	if not _open:
		return
	var now: int = _eyes.tick()
	if now % 60 == 0:
		@warning_ignore("return_value_discarded")
		_eyes.sample(self)  # finds the cast
	if now >= OS.get_environment("GTAI_SLAM_TICKS").to_int():
		_finish()
		return
	var rivet: Fighter = _eyes.stage.arena.rivet if _eyes.stage != null else null
	if rivet == null or _eyes.cast == null:
		return
	var rig: CutRig = _eyes.cast.rigs.rig_for(rivet.id)
	if rig == null or not RivetHalves.split(rig):
		return
	if RivetBlow.of(rig) == RivetBlow.Kind.SLAM and rig.clips.strike_t >= 0.0:
		if now - _last >= EVERY:
			if now - _last > 30:
				_ticks.append(now)
			_last = now
			_want = _slams
	elif now - _last_run >= RUN_GAP:
		_last_run = now
		_want = _runs


func _drawn() -> void:
	if not _open or _eyes.stage == null:
		return
	var most: int = SLAMS if is_same(_want, _slams) else RUNS
	if not (is_same(_want, _slams) or is_same(_want, _runs)) or _want.size() >= most:
		return
	var whole: Image = get_viewport().get_texture().get_image()
	var at: Vector2 = _eyes.to_pixel(_eyes.stage.arena.rivet.pos, whole.get_size())
	var from: Vector2i = Vector2i(at) - Vector2i(SIDE >> 1, (SIDE >> 1) + 25)
	from = from.clamp(Vector2i.ZERO, whole.get_size() - Vector2i(SIDE, SIDE))
	_want.append(whole.get_region(Rect2i(from, Vector2i(SIDE, SIDE))))


func _finish() -> void:
	set_process(false)
	Log.info("slam", "slams on the run begin at ticks %s" % [_ticks])
	Log.info(
		"slam", "%d crops of them, %d of other blows on the run" % [_slams.size(), _runs.size()]
	)
	var all: Array[Image] = _slams.duplicate()
	while all.size() % COLS != 0:
		all.append(null)
	all.append_array(_runs)
	var rows: int = maxi(1, ceili(float(all.size()) / COLS))
	var sheet: Image = Image.create(SIDE * COLS, SIDE * rows, false, Image.FORMAT_RGB8)
	for i: int in all.size():
		if all[i] != null:
			all[i].convert(Image.FORMAT_RGB8)
			@warning_ignore("integer_division")
			var to: Vector2i = Vector2i(i % COLS, i / COLS) * SIDE
			sheet.blit_rect(all[i], Rect2i(0, 0, SIDE, SIDE), to)
	var saved: Error = sheet.save_png(OS.get_environment("GTAI_SLAM_OUT"))
	get_tree().quit(0 if saved == OK else 1)
