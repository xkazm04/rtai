extends RefCounted
## wk 04 AI-07: what the city police did to Rivet in one dev/sim/police_run.gd episode, read from
## the sim's snapshot after each step (read-only: no sim calls but snapshot and flow stats).
## Rounds are the snapshot's projectile records: a slot that was not live last tick is a new
## round; a round "crosses Rivet" when its path this tick passes within RIVET_R of him. A crew
## is a new foot cop within CREW_M of a stopped police car; the car bailed out when it stopped
## farther than the tune's car_stop_m + BAIL_SLACK_M from the last-seen point. ticks_to_heat0
## counts from the last sighting while the heat was up to the first tick at heat 0.

const RIVET_R: float = 0.6
const CAR_NEAR_M: float = 15.0
const CREW_M: float = 4.0
const BAIL_SLACK_M: float = 1.0
const STILL_MPS: float = 0.5

var seen_ticks: int = 0
var hot_ticks: int = 0
var car_near_ticks: int = 0
var rounds_fired: int = 0
var rounds_through: int = 0
## wk 04 AI-08: tells (M_AIM) that ended in a round (the cop walks on), while hot.
var rounds_told: int = 0
var peds_killed_hot: int = 0
var crews_out: int = 0
var bail_outs: int = 0
var roadblock_tick: int = -1
var last_seen_tick: int = -1
var heat0_tick: int = -1
var heat_by_s: Array[int] = []
var cop_dist: Array[float] = []
var _rounds: Dictionary[int, Vector2] = {}
var _crossed: Dictionary[int, bool] = {}
var _modes: Dictionary[int, int] = {}
var _cops: Dictionary[int, bool] = {}
var _cop_modes: Dictionary[int, int] = {}
var _unloaded: Dictionary[int, bool] = {}
var _stop_m: float = 12.0


func _init(stop_m: float) -> void:
	_stop_m = stop_m


## One tick after the step. `hot`: the heat was raised (the episode runs).
func sample(tick: int, hot: bool, rivet: Vector2, heat: CityHeat, snap: PackedFloat64Array) -> void:
	var level: int = heat.meter.level
	if hot:
		hot_ticks += 1
		if hot_ticks % SimClock.TICK_RATE == 1:
			heat_by_s.append(level)
		seen_ticks += int(heat.seen)
		if heat.seen and level > 0:
			last_seen_tick = tick
			heat0_tick = -1
		elif level == 0 and heat0_tick < 0 and last_seen_tick >= 0:
			heat0_tick = tick
		if roadblock_tick < 0 and heat.roadblock.placed > 0:
			roadblock_tick = tick
	var rows: Array[PackedFloat64Array] = _actors(snap, rivet, hot, level, heat.last_seen)
	if hot:
		_rounds_of(snap, rows.size() * SimConst.SNAP_STRIDE, rivet)


func _actors(
	snap: PackedFloat64Array, rivet: Vector2, hot: bool, level: int, point: Vector2
) -> Array[PackedFloat64Array]:
	var rows: Array[PackedFloat64Array] = []
	var cars: Array[PackedFloat64Array] = []
	var near_cop: float = INF
	var car_near: bool = false
	var cops: Dictionary[int, bool] = {}
	var fresh: Array[Vector2] = []
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var row: PackedFloat64Array = snap.slice(k, k + SimConst.SNAP_STRIDE)
		rows.append(row)
		var slot: int = int(row[0])
		var kind: int = int(row[1])
		var mode: int = int(row[2])
		var p: Vector2 = Vector2(row[4], row[5])
		if kind == SimConst.K_PED and mode == SimConst.M_DEAD and _modes.get(slot, -1) != mode:
			peds_killed_hot += int(hot and level > 0)
		_modes[slot] = mode if kind == SimConst.K_PED else -1
		if kind == SimConst.K_PCAR:
			car_near = car_near or p.distance_to(rivet) <= CAR_NEAR_M
			if row[8] < STILL_MPS:
				cars.append(row)
		elif kind == SimConst.K_COP and mode != SimConst.M_DEAD:
			var told: bool = _cop_modes.get(slot, -1) == SimConst.M_AIM and mode == SimConst.M_WALK
			rounds_told += int(hot and told)
			_cop_modes[slot] = mode
			cops[slot] = true
			near_cop = minf(near_cop, p.distance_to(rivet))
			if not _cops.has(slot):
				fresh.append(p)
	if hot:
		car_near_ticks += int(car_near)
		if near_cop < INF:
			cop_dist.append(near_cop)
		_crews(fresh, cars, point)
	_cops = cops
	return rows


func _crews(fresh: Array[Vector2], cars: Array[PackedFloat64Array], point: Vector2) -> void:
	for p: Vector2 in fresh:
		for c: PackedFloat64Array in cars:
			var at: Vector2 = Vector2(c[4], c[5])
			if at.distance_to(p) > CREW_M:
				continue
			crews_out += 1
			var slot: int = int(c[0])
			if not _unloaded.has(slot):
				_unloaded[slot] = true
				bail_outs += int(at.distance_to(point) > _stop_m + BAIL_SLACK_M)
			break


func _rounds_of(snap: PackedFloat64Array, from: int, rivet: Vector2) -> void:
	var live: Dictionary[int, Vector2] = {}
	for k: int in range(
		from, snap.size() - SimConst.SNAP_PROJ_STRIDE + 1, SimConst.SNAP_PROJ_STRIDE
	):
		var slot: int = int(snap[k]) - SimConst.SNAP_PROJ_BASE
		var p: Vector2 = Vector2(snap[k + 1], snap[k + 2])
		var before: Vector2 = _rounds.get(slot, p)
		if not _rounds.has(slot):
			rounds_fired += 1
			@warning_ignore("return_value_discarded")
			_crossed.erase(slot)
		live[slot] = p
		if not _crossed.has(slot) and _seg_dist(before, p, rivet) <= RIVET_R:
			_crossed[slot] = true
			rounds_through += 1
	_rounds = live


static func _seg_dist(a: Vector2, b: Vector2, p: Vector2) -> float:
	var ab: Vector2 = b - a
	var l2: float = ab.length_squared()
	if l2 < 1e-9:
		return a.distance_to(p)
	var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return (a + ab * t).distance_to(p)


static func pct(xs: Array[float], q: float) -> float:
	if xs.is_empty():
		return -1.0
	var s: Array[float] = xs.duplicate()
	s.sort()
	return snappedf(s[mini(s.size() - 1, maxi(0, ceili(q * s.size()) - 1))], 0.01)


func to_dict() -> Dictionary:
	return {
		"hot_ticks": hot_ticks,
		"seen_ticks": seen_ticks,
		"heat_by_s": heat_by_s,
		"cop_dist_p10": pct(cop_dist, 0.1),
		"cop_dist_p50": pct(cop_dist, 0.5),
		"pcar_near_ticks": car_near_ticks,
		"rounds_fired": rounds_fired,
		"rounds_through_rivet": rounds_through,
		"rounds_told": rounds_told,
		"peds_killed_hot": peds_killed_hot,
		"crews_out": crews_out,
		"bail_outs": bail_outs,
		"roadblock_tick": roadblock_tick,
		"last_seen_tick": last_seen_tick,
		"heat0_tick": heat0_tick,
		"ticks_to_heat0": heat0_tick - last_seen_tick if heat0_tick >= 0 else -1,
	}
