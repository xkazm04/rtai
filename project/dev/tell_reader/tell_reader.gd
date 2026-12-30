extends Node
## Stills of one kind out of a real fight (tools/tells/tells.mjs): plays any scene with an arena as
## its child, follows every foe of the kind (TellTrack) and keeps the frame when it is in a known
## part of its wind-up, its blow, its recovery, or when nobody of the kind does anything. The
## truth goes into stills.json. By environment, because an entry refuses flags it does not know:
##   GTAI_TELLS_SCENE  res:// path       GTAI_TELLS_KIND   a foe's or a boss's id
##   GTAI_TELLS_OUT    absolute folder   GTAI_TELLS_PHASE  a boss's phase from 1 (0 = any)
##   GTAI_TELLS_TICKS  the longest run   GTAI_TELLS_BLOWS  enough once so many blows came
## Every still is taken twice: as the player sees it, and in bare/ without red gun tips and rings.
## Rivet's hp and the boss's are topped up every tick and the kind's foes are tougher, so the fight
## stays in the phase asked for and gives enough blows.

const NEEDS_WINDOW: bool = true
const WAIT_FRAMES: int = 1200
const WALK_EVERY: int = 40
## Nobody of the kind did anything for so long: a walk, not a recovery.
const WALK_AFTER: int = 30
const ENOUGH_QUIET: int = 9
const EDGE_PX: float = 60.0
## The boss's bar and the wave's box cover what is higher than this.
const TOP_PX: float = 170.0
## A walk is only asked about as near to Rivet as wind-ups begin in this run, or the distance alone
## would tell the two apart.
const SPARE_M: float = 1.0

var _kind: StringName = &""
var _out: String = ""
var _phase: int = 0
var _ticks: int = 3600
var _blows: int = 12
var _eyes: DoctorEyes = DoctorEyes.new()
var _tracks: Dictionary[int, TellTrack] = {}
var _set: TellSet = TellSet.new()
var _open: bool = false
var _done: bool = false
var _frames: int = 0
var _first: int = -1
var _last: int = -1
var _busy: int = 0  # the last tick somebody of the kind did something
var _walked: int = 0
var _reach_m: float = 0.0  # the farthest a wind-up began from Rivet
var _quiet: Dictionary[StringName, int] = {&"walk": 0, &"recovery": 0}
var _keep: Dictionary = {}  # this frame's row, taken once it is drawn
var _boss_hp: float = -1.0


func _ready() -> void:
	var scene: String = OS.get_environment("GTAI_TELLS_SCENE")
	_kind = StringName(OS.get_environment("GTAI_TELLS_KIND"))
	_out = OS.get_environment("GTAI_TELLS_OUT")
	_phase = OS.get_environment("GTAI_TELLS_PHASE").to_int()
	if OS.has_environment("GTAI_TELLS_TICKS"):
		_ticks = OS.get_environment("GTAI_TELLS_TICKS").to_int()
	if OS.has_environment("GTAI_TELLS_BLOWS"):
		_blows = OS.get_environment("GTAI_TELLS_BLOWS").to_int()
	var packed: PackedScene = load(scene) as PackedScene if ResourceLoader.exists(scene) else null
	var bare: String = _out.path_join("bare")
	var made: bool = _out.is_absolute_path() and DirAccess.make_dir_recursive_absolute(bare) == OK
	if packed == null or _kind == &"" or not made:
		Log.error("tells", "needs GTAI_TELLS_SCENE, GTAI_TELLS_KIND and GTAI_TELLS_OUT (abs dir)")
		get_tree().quit(2)
		return
	process_priority = 1000  # after the scene: the state read is the one this frame draws
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	add_child(packed.instantiate())


func _process(_delta: float) -> void:
	_keep = {}
	_frames += 1
	if _done:
		return
	if not _open:
		_open = _eyes.open(self) and _eyes.stage != null
		if not _open and _frames > WAIT_FRAMES:
			Log.error("tells", "no arena with a view after %d frames" % _frames)
			_finish(1)
		return
	if not is_instance_valid(_eyes.world):
		_finish(0)
		return
	var tick: int = _eyes.tick()
	if _first < 0:
		_first = tick
	if tick == _last:
		return
	_last = tick
	TellState.keep_up(_eyes.stage, _kind)
	if _in_phase():
		_boss_hp = TellState.keep_boss(_eyes.stage, _boss_hp)
		_watch(tick)
	if tick - _first >= _ticks or _enough():
		_finish(0)


func _in_phase() -> bool:
	var boss: BossHook = TellState.boss_of(_eyes.stage)
	return _phase == 0 or (boss != null and boss.fight.phase == _phase - 1)


func _watch(tick: int) -> void:
	var seen: Array[TellState] = TellState.read(_eyes.stage, _kind)
	var part: StringName = &""
	var whose: TellState = null
	var quiet: bool = not seen.is_empty() and not TellState.helper_busy(_eyes.stage)
	for s: TellState in seen:
		if not _tracks.has(s.id):
			_tracks[s.id] = TellTrack.new()
		var now: StringName = _tracks[s.id].step(s, tick)
		if now == &"early":
			_reach_m = maxf(_reach_m, _far(s))
		if now != &"" and _in_picture(s):
			part = now
			whose = s
		if s.doing != TellState.Doing.QUIET:
			quiet = false
			_busy = tick
	if part == &"recovery":
		part = part if quiet else &""
	elif part == &"" and quiet and tick - _busy > WALK_AFTER and tick - _walked >= WALK_EVERY:
		for s: TellState in seen:
			var near: bool = _far(s) <= _reach_m + SPARE_M and _reach_m > 0.0
			whose = s if near and _in_picture(s) else whose
		part = &"walk" if whose != null else &""
		_walked = tick if whose != null else _walked
	if part != &"":
		_note(part, whose, seen, tick)


func _in_picture(s: TellState) -> bool:
	if s.unhurt < TellState.CLEAR:
		return false
	var size: Vector2 = Vector2(get_window().size)
	var open: Rect2 = Rect2(Vector2.ZERO, size).grow_individual(
		-EDGE_PX, -TOP_PX, -EDGE_PX, -EDGE_PX
	)
	return open.has_point(_eyes.to_pixel(s.pos, size))


func _far(s: TellState) -> float:
	return s.pos.distance_to(_eyes.stage.arena.rivet.pos)


func _note(part: StringName, whose: TellState, seen: Array[TellState], tick: int) -> void:
	if _quiet.has(part):
		_quiet[part] += 1
	var size: Vector2 = Vector2(get_window().size)
	_set.size = get_window().size
	var foes: Array[Dictionary] = []
	for s: TellState in seen:
		var at: Vector2 = _eyes.to_pixel(s.pos, size)
		foes.append({"id": s.id, "x": at.x, "y": at.y, "tells": s.left, "unhurt": s.unhurt})
	var rivet: Vector2 = _eyes.to_pixel(_eyes.stage.arena.rivet.pos, size)
	var track: TellTrack = _tracks[whose.id]
	_keep = {
		"file": "%s_%05d.jpg" % [part, tick],
		"part": String(part),
		"tick": tick,
		"who": whose.id,
		"blow": track.blow,
		"what": String(whose.what),
		"left": whose.left,
		"total": track.total,
		"foes": foes,
		"rivet": [rivet.x, rivet.y],
	}


func _drawn() -> void:
	if _keep.is_empty() or _done:
		return
	var image: Image = get_viewport().get_texture().get_image()
	_set.add(_keep, image, _out)
	_draw_bare.call_deferred(str(_keep["file"]))
	_keep = {}


## The same moment once more, before anything moves: only the bodies speak.
func _draw_bare(file: String) -> void:
	var marks: Array[Node2D] = TellState.hide_marks(self)
	RenderingServer.force_draw(false)
	_set.add_bare(get_viewport().get_texture().get_image(), _out.path_join("bare"), file)
	for mark: Node2D in marks:
		mark.show()


func _enough() -> bool:
	var landed: Dictionary[int, bool] = {}
	for t: TellTrack in _tracks.values():
		landed.merge(t.landed)
	return _set.blows(landed) >= _blows and _quiet.values().min() >= ENOUGH_QUIET


## The scene ended by itself: what was kept is still a set.
func _exit_tree() -> void:
	if not _done and _open:
		_done = true
		_write()


func _finish(code: int) -> void:
	_done = true
	_write()
	get_tree().quit(code)


func _write() -> void:
	if not _set.write(_out, _kind, _phase, _last - _first, _tracks):
		Log.error("tells", "cannot write to %s" % _out)
	Log.info("tells", "%s: %d stills in %d ticks" % [_kind, _set.rows.size(), _last - _first])
