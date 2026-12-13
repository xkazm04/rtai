extends "res://dev/gauntlet/gauntlet.gd"
## n39 impact (dev only): street takes of the real gauntlet (seed, bot, wheel input, its own waves)
## for the before | after pairs. Two things on top of the gauntlet entry, both from the
## environment (gauntlet.gd refuses flags it does not know):
## - GTAI_STREET_DROP=1: a mob of robots dropped round Rivet at tick 2 and again at SECOND_TICK,
##   through the squad AI (real brains, real hits): round 1's staged crowd.
## - GTAI_STREET_WINDOWS=<a-b,c-d> (sim ticks), GTAI_STREET_OUT=<dir>, GTAI_STREET_SIZE=<WxH>,
##   GTAI_STREET_PPM=<n>: the cheap film of a REAL wave. Nothing is rendered outside the windows
##   (the run reaches wave 6 in seconds instead of 80 s of Movie Maker), every process frame
##   inside one is saved as f<n>.jpg (held frames included: a hold is real frames), track.csv
##   maps frame to tick, kills.csv lists every kill (tick, weapon, victim, kind), and the scene
##   quits after the last window. Stitch with ffmpeg at 60 fps.
## The same seed gives the same fight with --impact off and on (the layer is view only).
## Windowed with --pick-view only (the film view steps in _physics_process; headless runs the
## plain batch): Godot --fixed-fps 60 res://dev/n39_impact/street_take.tscn -- --seed=1
## --bot=average --pick-view [--n39=on].

const SECOND_TICK: int = 620
## Rendering comes back this many ticks before a window, so trails and marks are on screen.
const LEAD_TICKS: int = 90
const FIRST: Array[Vector3] = [
	Vector3(5.0, -2.0, 0),
	Vector3(6.5, 1.5, 0),
	Vector3(8.0, -0.5, 1),
	Vector3(-5.0, 1.0, 0),
	Vector3(-6.5, -1.5, 2),
	Vector3(9.5, 2.0, 1),
]
const SECOND: Array[Vector3] = [
	Vector3(6.0, 0.0, 0),
	Vector3(-6.0, 0.5, 0),
	Vector3(7.5, -2.0, 1),
	Vector3(-7.5, 2.0, 0),
	Vector3(9.0, 1.0, 2),
]
const KINDS: Array[StringName] = [&"robot_thug", &"robot_gunner", &"shield_robot"]

var _drop_mob: bool = OS.get_environment("GTAI_STREET_DROP") == "1"
var _windows: Array[Vector2i] = []
var _out: String = OS.get_environment("GTAI_STREET_OUT")
var _track: FileAccess
var _kills: FileAccess
var _frame: int = 0
var _bound: CombatArena = null


func _ready() -> void:
	if OS.has_environment("GTAI_STREET_PPM"):
		camera_ppm = float(OS.get_environment("GTAI_STREET_PPM"))
	for part: String in OS.get_environment("GTAI_STREET_WINDOWS").split(",", false):
		var ab: PackedStringArray = part.split("-")
		_windows.append(Vector2i(int(ab[0]), int(ab[-1])))
	super._ready()
	if _windows.is_empty() or session == null:
		return
	var size: PackedStringArray = OS.get_environment("GTAI_STREET_SIZE").split("x")
	if size.size() == 2:
		get_window().size = Vector2i(int(size[0]), int(size[1]))
	_track = FileAccess.open(_out.path_join("track.csv"), FileAccess.WRITE)
	_kills = FileAccess.open(_out.path_join("kills.csv"), FileAccess.WRITE)
	RenderingServer.render_loop_enabled = false
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_grab)


func _physics_process(_delta: float) -> void:
	if session == null:  # headless: the gauntlet ran as a batch in _ready, nothing to stage
		return
	var tick: int = session.tick()
	if _drop_mob and tick == 2:
		_drop(FIRST)
	elif _drop_mob and tick == SECOND_TICK:
		_drop(SECOND)
	_film(tick)
	super._physics_process(SimClock.TICK_DT)


func _film(tick: int) -> void:
	if _windows.is_empty():
		return
	var arena: CombatArena = session.stage.arena
	if arena != _bound:
		_bound = arena
		@warning_ignore("return_value_discarded")
		arena.kill_landed.connect(_on_kill)
	RenderingServer.render_loop_enabled = _window(tick, LEAD_TICKS) >= 0
	if tick > _windows[-1].y or waves.done:
		Log.info("gauntlet", "street take: %d frames, last tick %d" % [_frame, tick])
		get_tree().quit(0)


## The index of the window `tick` is in (with `lead` ticks before it), or -1.
func _window(tick: int, lead: int) -> int:
	for i: int in _windows.size():
		if tick >= _windows[i].x - lead and tick <= _windows[i].y:
			return i
	return -1


func _grab() -> void:
	if session == null or _window(session.tick(), 0) < 0:
		return
	var image: Image = get_viewport().get_texture().get_image()
	if image.save_jpg(_out.path_join("f%05d.jpg" % _frame), 0.92) == OK:
		@warning_ignore("return_value_discarded")
		_track.store_line("%d,%d" % [_frame, session.tick()])
		_frame += 1


func _on_kill(v: Fighter, weapon: StringName, _d: Vector2, _at: Vector2, kind: StringName) -> void:
	@warning_ignore("return_value_discarded")
	_kills.store_line("%d,%s,%s,%s" % [session.tick(), weapon, v.archetype, kind])
	_kills.flush()


## Each row: an offset from Rivet (x, y metres) and the kind (z, an index into KINDS).
func _drop(rows: Array[Vector3]) -> void:
	var arena: CombatArena = session.stage.arena
	for row: Vector3 in rows:
		var off: Vector2 = Vector2(row.x, row.y)
		var h: Fighter = arena.squad_ai.spawn_member(
			arena, arena.rivet.pos + off, KINDS[int(row.z)]
		)
		h.facing = -off.normalized()
	Log.info(
		"gauntlet",
		(
			"street take: %d dropped at tick %d, %d hostiles"
			% [rows.size(), arena.tick, arena.hostiles.size()]
		)
	)
