class_name PassTally
extends RefCounted
## n45 car-manners (dev): the street round one parked car, read off the snapshot every EVERY ticks:
## how long each car stands behind it, which get past, and how near a passing car comes to one it
## meets. An encounter is a car on the wrong lane line and one coming at it on that line, by their
## two slots: the least gap between their noses (m), the least time to contact at the speeds they
## have (s), the hardest braking of the one that has the lane (m/s2), and whether their hulls
## touch.

enum { GAP, TTC, BRAKE, DEEP }

const EVERY: int = 3  # ticks between two looks
const DT: float = EVERY * SimClock.TICK_DT
const HALF_L: float = 2.45
const HALF_W: float = 1.075
const LOOK_M: float = 60.0
const QUEUE_M: float = 40.0
const PAST_M: float = 8.0
const STILL_MPS: float = 0.3
const MISS_S: float = 0.7
const MISS_M: float = 2.0
const FACE_M: float = 14.0
const DEEP_M: float = 0.3

var waits: Array[float] = []
var meets: Dictionary[String, PackedFloat64Array] = {}
var face_worst_s: float = 0.0
var stand_offs: int = 0  # over 5 s
var vanished: int = 0
var queue_s: float = 0.0
var out_s: float = 0.0
var at: Vector2
var worst: Array[String] = []
var near: PassClose = PassClose.new()
var other_y: float
var _first: Dictionary[int, int] = {}
var _speed: Dictionary[int, float] = {}
var _face: Dictionary[String, int] = {}


func _init(parked: Vector2) -> void:
	at = parked
	other_y = parked.y - 2.0 * CitySimState.LANE_OFF[0]


func see(snap: PackedFloat64Array, tick: int) -> void:
	var out: Array[int] = []
	var coming: Array[int] = []
	var here: Dictionary[int, bool] = {}
	var off: Array[int] = []
	var rows: Array[PackedFloat64Array] = []
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(snap[k + 1])
		if kind != SimConst.K_CAR and kind != SimConst.K_PCAR:
			continue
		var dx: float = snap[k + 4] - at.x
		if absf(dx) > LOOK_M or absf(snap[k + 5] - at.y) > 8.0:
			continue
		here[int(snap[k])] = true
		rows.append(PassClose.row(snap, k))
		if snap[k + 6] > 0.5:
			_queue(int(snap[k]), dx, snap[k + 5], snap[k + 8], tick)
			if absf(snap[k + 5] - at.y) > 1.0 and absf(dx) < 30.0:
				out.append(k)
			if absf(snap[k + 5] - at.y) > 0.3 and absf(dx) < 30.0:
				off.append(k)
		elif snap[k + 6] < -0.5 and absf(snap[k + 5] - other_y) < 1.8:
			coming.append(k)
	out_s += DT if not out.is_empty() else 0.0
	for a: int in out:
		for b: int in coming:
			_meet(snap, a, b, tick)
	for a: int in off:
		for b: int in coming:
			near.meet(PassClose.row(snap, a), PassClose.row(snap, b), tick)
	rows.append(PackedFloat64Array([-1, at.x, at.y, 1.0, 0.0, 0.0, HALF_L, HALF_W]))
	near.touch(rows, tick)
	_gone(here)
	for b: int in coming:
		_speed[int(snap[b])] = snap[b + 8]


## Car `slot`, dx metres past the parked one, heading its way.
func _queue(slot: int, dx: float, y: float, v: float, tick: int) -> void:
	if dx < 0.0 and dx > -QUEUE_M and v < STILL_MPS and absf(y - at.y) < 1.8:
		queue_s += DT
		if not _first.has(slot):
			_first[slot] = tick
	elif dx > PAST_M and _first.has(slot):
		waits.append(snappedf((tick - _first[slot]) * SimClock.TICK_DT, 0.1))
		@warning_ignore("return_value_discarded")
		_first.erase(slot)


func _gone(here: Dictionary[int, bool]) -> void:
	for slot: int in _first.keys():
		if not here.has(slot):
			vanished += 1  # taken away, or it turned off before it
			@warning_ignore("return_value_discarded")
			_first.erase(slot)


func _meet(s: PackedFloat64Array, a: int, b: int, tick: int) -> void:
	var dx: float = s[b + 4] - s[a + 4]
	if dx < -2.0 * HALF_L or dx > LOOK_M:
		return
	var row_a: PackedFloat64Array = PackedFloat64Array(
		[0, s[a + 4], s[a + 5], s[a + 6], s[a + 7], 0, HALF_L, HALF_W]
	)
	var row_b: PackedFloat64Array = PackedFloat64Array(
		[0, s[b + 4], s[b + 5], s[b + 6], s[b + 7], 0, HALF_L, HALF_W]
	)
	var deep: float = TrafficOverlapTally.depth(row_a, row_b)
	if absf(s[a + 5] - s[b + 5]) > 2.0 * HALF_W + 0.1 and deep <= 0.0:
		return  # it is back in its lane: they go by each other
	var name: String = "%d:%d" % [int(s[a]), int(s[b])]
	if not meets.has(name):
		meets[name] = PackedFloat64Array([INF, INF, 0.0, -INF])
	var m: PackedFloat64Array = meets[name]
	var gap: float = maxf(0.0, dx - 2.0 * HALF_L)
	var closing: float = s[a + 8] + s[b + 8]
	var was: float = _speed.get(int(s[b]), s[b + 8])
	m[GAP] = minf(m[GAP], gap)
	m[TTC] = minf(m[TTC], gap / closing) if closing > 1.0 else m[TTC]
	m[BRAKE] = maxf(m[BRAKE], (was - s[b + 8]) / DT)
	if deep > DEEP_M and m[DEEP] <= DEEP_M:
		worst.append(_line("touch", tick, s, a, b))
	m[DEEP] = maxf(m[DEEP], deep)
	meets[name] = m
	var still: bool = dx < FACE_M and s[a + 8] < STILL_MPS and s[b + 8] < STILL_MPS
	_face[name] = _face.get(name, 0) + 1 if still else 0
	if _face[name] == roundi(5.0 / DT):
		stand_offs += 1
		worst.append(_line("face", tick, s, a, b))
	face_worst_s = maxf(face_worst_s, _face[name] * DT)


## Where the two stand, from the parked car: the one passing | the one that has the lane.
func _line(what: String, tick: int, s: PackedFloat64Array, a: int, b: int) -> String:
	var out: String = "%s t%d" % [what, tick]
	for k: int in [a, b]:
		var p: Vector2 = Vector2(s[k + 4], s[k + 5]) - at
		out += " | %.1f,%.1f h %.2f,%.2f v %.1f" % [p.x, p.y, s[k + 6], s[k + 7], s[k + 8]]
	return out


func to_dict() -> Dictionary:
	var touch: int = 0
	var miss: int = 0
	var hard: int = 0
	var least: float = INF
	for m: PackedFloat64Array in meets.values():
		touch += 1 if m[DEEP] > DEEP_M else 0
		miss += 1 if m[DEEP] <= DEEP_M and (m[TTC] < MISS_S or m[GAP] < MISS_M) else 0
		hard += 1 if m[BRAKE] > 10.0 else 0
		least = minf(least, m[GAP])
	var out: Dictionary = near.to_dict()
	(
		out
		. merge(
			{
				"stand_offs": stand_offs,
				"past": waits.size(),
				"waits": waits,
				"left": vanished,
				"still_waiting": _first.size(),
				"queue_s": snappedf(queue_s, 0.1),
				"out_s": snappedf(out_s, 0.1),
				"worst": worst,
				"meets": meets.size(),
				"touch": touch,
				"miss": miss,
				"hard_brakes": hard,
				"least_gap_m": snappedf(least, 0.1) if least < INF else -1.0,
				"face_to_face_s": snappedf(face_worst_s, 0.1),
			}
		)
	)
	return out
