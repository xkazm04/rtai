extends "res://dev/solid_bodies/solid_gauge.gd"
## n45 stumble: which men are shouldered aside in a street fight, how far, for how long, and from
## which side of their own body. Flags of solid_gauge.gd; one "shoves" log line a fight.
## Windowed, --census-out=<file> writes a running hash of the whole stage's state: the same with the
## stumble off and on, as long as it is only drawn.

const OUT: String = "--census-out"
const GAP: int = 6  # ticks between two pushes of one shove

var _open: Dictionary[int, Array] = {}  # id -> [kind, first tick, last tick, way, facing, state]
var _rows: Array[String] = []
var _sum: Dictionary[int, Vector2] = {}
var _file: String = ""
var _state: int = 0
var _hashed: int = -1


func _invalid_arg(args: ArenaArgs) -> String:
	_file = args.text(OUT)
	@warning_ignore("return_value_discarded")
	args.values.erase(OUT)
	return super._invalid_arg(args)


func _physics_process(_delta: float) -> void:
	super._physics_process(SimClock.TICK_DT)
	if _file.is_empty() or session == null or session.tick() == _hashed:
		return
	_hashed = session.tick()
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	session.stage.write_state(out)
	_state = hash([_state, out.data_array])
	if _hashed % 20 != 0:
		return
	var view: StumbleView = find_child("StumbleView", true, false) as StumbleView
	var drawn: int = view.drawn if view != null else 0
	var file: FileAccess = FileAccess.open(_file, FileAccess.WRITE)
	if file == null or not file.store_string("%d %d stumbles %d\n" % [_hashed, _state, drawn]):
		Log.error("stumble", "cannot write %s" % _file)


func _run_headless() -> void:
	_set_crowd()
	var arena: CombatArena = session.stage.arena
	if arena.duel != null and arena.duel.stance != null:
		@warning_ignore("return_value_discarded")
		arena.duel.stance.tally.knocked.connect(_on_knocked)
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_watch(arena)
	for id: int in _open:
		_close(id)
	var line: String = "shoves %s %d ticks %d: %s"
	Log.info("stumble", line % [job, run.wave, session.tick(), ";".join(_rows)])
	waves.done = true


func _on_knocked(h: Fighter, line: Vector2) -> void:
	var told: Array = [session.tick(), run.wave, h.archetype, snappedf(line.angle(), 0.1)]
	_rows.append("thrown body at tick %d wave %d met %s, way %s" % told)


func _watch(arena: CombatArena) -> void:
	if arena.solid == null:
		return
	for h: Fighter in arena.hostiles:
		var sum: Vector2 = arena.solid.shoved.get(h.id, Vector2.ZERO)
		var by: Vector2 = sum - _sum.get(h.id, Vector2.ZERO)
		_sum[h.id] = sum
		if by != Vector2.ZERO:
			if not _open.has(h.id):
				_open[h.id] = [h.archetype, arena.tick, arena.tick, Vector2.ZERO, h.facing, h.pos]
			var row: Array = _open[h.id]
			row[2] = arena.tick
			row[3] += by
			var sum_now: Vector2 = row[3]
			if row.size() == 6 and sum_now.length() >= StumbleView.LEAST_M:
				row.append(_busy_with(h, arena))
	for id: int in _open.keys():
		var last: int = _open[id][2]
		if arena.tick - last > GAP:
			_close(id)
			@warning_ignore("return_value_discarded")
			_open.erase(id)


## What would keep the stumble from being drawn on the tick it starts.
func _busy_with(h: Fighter, arena: CombatArena) -> String:
	if not h.alive() or h.hurt_tick >= arena.tick:
		return "hurt"
	if RangedTell.left(h, arena) > 0 or h.swing_left > 0 or h.tell_left > 0:
		return "tell"
	return "free"


func _close(id: int) -> void:
	var r: Array = _open[id]
	var way: Vector2 = r[3]
	var facing: Vector2 = r[4]
	var first: int = r[1]
	var last: int = r[2]
	var ticks: int = last - first + 1
	var turn: float = rad_to_deg(facing.angle_to(way)) if way != Vector2.ZERO else 0.0
	var way_deg: float = rad_to_deg(way.angle())
	var why: String = r[6] if r.size() > 6 else "small"
	var told: Array = [first, r[0], ticks, way.length(), turn, way_deg, why]
	_rows.append("%d:%s,%d,%.2f,%.0f,%.0f,%s" % told)
