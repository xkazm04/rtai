extends "res://dev/solid_bodies/solid_gauge.gd"
## n45 stumble: which men are shouldered aside in a street fight, how far, for how long, and from
## which side of their own body. Flags of solid_gauge.gd; one "shoves" log line a fight.

const GAP: int = 6  # ticks between two pushes of one shove

var _open: Dictionary[int, Array] = {}  # id -> [kind, first tick, last tick, way, facing, state]
var _rows: Array[String] = []
var _sum: Dictionary[int, Vector2] = {}


func _run_headless() -> void:
	_set_crowd()
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_watch(session.stage.arena)
	for id: int in _open:
		_close(id)
	var line: String = "shoves %s %d ticks %d: %s"
	Log.info("stumble", line % [job, run.wave, session.tick(), ";".join(_rows)])
	waves.done = true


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
