extends Node
## n45 rounds-seen: how well a round stands off what lies behind it. Plays a fight as its child
## and, on every EVERY-th tick with a round in the picture, stops it and draws that one tick three
## times: the rounds as before, the rounds with `--rounds-seen-n45=on`, and no rounds at all. What
## differs between a picture and the last is the round. The fight is the same for all three.
##   GTAI_ROUNDS_SCENE  res:// path of the fight     GTAI_ROUNDS_OUT    absolute folder
##   GTAI_ROUNDS_FROM   first tick (default 200)     GTAI_ROUNDS_COUNT  stops (default 10)
##   GTAI_ROUNDS_EVERY  least ticks between stops (default 90)
##   GTAI_ROUNDS_WANT   any | foe | rivet | both: whose rounds must be in the picture
##   GTAI_ROUNDS_COST   1: at the first stop, what forty rounds cost to draw (RoundsCost)
## tools/dev/run.mjs with --any-flag starts it; the fight takes the flags. rounds.json lists each
## stop's rounds in screen px, and how many ticks each round was in the picture.

const NEEDS_WINDOW: bool = true
const MOST_TICKS: int = 9000
const NAMES: PackedStringArray = ["off", "on", "none"]
## A round younger than this many metres still lies in its muzzle flash.
const OUT_M: float = 1.6

var _out: String = OS.get_environment("GTAI_ROUNDS_OUT")
var _next: int = 200
var _count: int = 10
var _every: int = 90
var _want: String = OS.get_environment("GTAI_ROUNDS_WANT")
var _world: World = null
var _fx: FxView = null
var _busy: bool = false
var _seen_tick: int = -1
var _stops: Array[Dictionary] = []
var _lives: Dictionary[Shot, Dictionary] = {}


func _ready() -> void:
	process_priority = 1000
	process_mode = Node.PROCESS_MODE_ALWAYS
	_next = _number("GTAI_ROUNDS_FROM", _next)
	_count = _number("GTAI_ROUNDS_COUNT", _count)
	_every = _number("GTAI_ROUNDS_EVERY", _every)
	var scene: PackedScene = load(OS.get_environment("GTAI_ROUNDS_SCENE")) as PackedScene
	if scene == null or DirAccess.make_dir_recursive_absolute(_out) != OK:
		Log.error("rounds_seen", "needs GTAI_ROUNDS_SCENE and GTAI_ROUNDS_OUT")
		get_tree().quit(2)
		return
	RenderingServer.render_loop_enabled = false
	var fight: Node = scene.instantiate()
	fight.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(fight)


static func _number(key: String, plain: int) -> int:
	return OS.get_environment(key).to_int() if OS.has_environment(key) else plain


func _process(_delta: float) -> void:
	if _busy or not _found():
		return
	var tick: int = _world.context().clock.tick()
	if tick == _seen_tick:
		return
	_seen_tick = tick
	var rows: Array[Dictionary] = _rounds()
	if _stops.size() >= _count or tick > MOST_TICKS:
		_finish()
	elif tick >= _next and _enough(rows):
		_next = tick + _every
		_busy = true
		_stop(tick, rows)


func _found() -> bool:
	if _fx == null:
		_fx = _find(self, func(n: Node) -> bool: return n is FxView) as FxView
		_world = _find(self, func(n: Node) -> bool: return n is World) as World
	return _fx != null and _fx.stage != null and _world != null and _world.context() != null


static func _find(node: Node, is_it: Callable) -> Node:
	if is_it.call(node):
		return node
	for child: Node in node.get_children():
		var found: Node = _find(child, is_it)
		if found != null:
			return found
	return null


## Every round that is in the picture now, in screen px; each one's ticks in it are counted.
func _rounds() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var to: Transform2D = _fx.get_global_transform_with_canvas()
	var frame: Rect2 = Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	for s: Shot in _fx.stage.arena.shots:
		var at: Vector2 = to * Ink.px(s.pos + ShotLift.up_m())
		if not frame.has_point(at):
			continue
		var id: String = String(s.weapon if s.spec == null else s.spec.id)
		if not _lives.has(s):
			_lives[s] = {"rivet": s.from_rivet, "weapon": id, "ticks": 0}
		_lives[s]["ticks"] += 1
		if s.origin.distance_to(s.pos) < OUT_M:
			continue
		var dir: Vector2 = s.vel.normalized()
		var row: Dictionary = {"rivet": s.from_rivet, "weapon": id, "x": at.x, "y": at.y}
		row.merge({"dx": dir.x, "dy": dir.y, "px_per_m": to.get_scale().x * Ink.PX_PER_M})
		rows.append(row)
	return rows


func _enough(rows: Array[Dictionary]) -> bool:
	var his: bool = rows.any(func(r: Dictionary) -> bool: return r["rivet"])
	var theirs: bool = rows.any(func(r: Dictionary) -> bool: return not r["rivet"])
	match _want:
		"foe":
			return theirs
		"rivet":
			return his
		"both":
			return his and theirs
	return his or theirs


func _stop(tick: int, rows: Array[Dictionary]) -> void:
	get_tree().paused = true
	RenderingServer.render_loop_enabled = true
	var arena: CombatArena = _fx.stage.arena
	var shots: Array[Shot] = arena.shots
	var none: Array[Shot] = []
	for name: String in NAMES:
		_turn(name == "on")
		arena.shots = none if name == "none" else shots
		for _frame: int in 3:
			_fx.queue_redraw()
			await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		if image.save_png("%s/t%05d_%s.png" % [_out, tick, name]) != OK:
			Log.error("rounds_seen", "cannot save tick %d" % tick)
	arena.shots = shots
	if _stops.is_empty() and OS.has_environment("GTAI_ROUNDS_COST"):
		await RoundsCost.measure(_fx, _turn)
	LaunchArgs.parse()
	_stops.append({"tick": tick, "rounds": rows})
	RenderingServer.render_loop_enabled = false
	get_tree().paused = false
	_busy = false


static func _turn(on: bool) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	@warning_ignore("return_value_discarded")
	args.append("--rounds-seen-n45=" + ("on" if on else "off"))
	LaunchArgs.parse(args)


func _finish() -> void:
	_busy = true
	var doc: Dictionary = {"stops": _stops, "lives": _lives.values()}
	var file: FileAccess = FileAccess.open(_out.path_join("rounds.json"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(doc))
	Log.info("rounds_seen", "%d stops, %d rounds" % [_stops.size(), _lives.size()])
	RenderingServer.render_loop_enabled = true
	get_tree().quit(0 if ok else 1)
