class_name YieldTally
extends RefCounted
## n45 car-manners (dev): what traffic does round Rivet on foot, every EVERY ticks: how often he is
## run down and what it costs him, what the police cost him, how many cars stand within NEAR_M, how
## long the one that waits longest does, and how many get through the street.

const EVERY: int = 3  # ticks between two looks
const DT: float = EVERY * SimClock.TICK_DT
const NEAR_M: float = 60.0
const STILL_MPS: float = 0.3
const LONG_S: float = 10.0
const PAST_M: float = 12.0

var knocks: int = 0
var hurt: Dictionary[String, float] = {}
var car_s: float = 0.0
var still_s: float = 0.0
var metres: float = 0.0
var passed: int = 0
var longest_s: float = 0.0
var long_waits: int = 0
var in_road_s: float = 0.0
var ring_s: float = 0.0
var hits: Array[String] = []
var _snap: PackedFloat64Array = PackedFloat64Array()
var _me: Vector2 = Vector2.INF
var _pace: float = 0.0  # m/s over the last look
var _still: Dictionary[int, int] = {}
var _side: Dictionary[int, float] = {}


func on_knock(heading: Vector2, speed: float, _damage: float) -> void:
	knocks += 1
	hits.append("%s %.1f m/s, he ran %.1f" % [_who(heading), speed, _pace])


## The car that hit him: the nearest one with that heading, traffic or police.
func _who(heading: Vector2) -> String:
	var best: float = INF
	var who: String = "?"
	for k: int in range(0, _snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if _snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(_snap[k + 1])
		if kind != SimConst.K_CAR and kind != SimConst.K_PCAR:
			continue
		var way: Vector2 = Vector2(_snap[k + 6], _snap[k + 7])
		var d: float = Vector2(_snap[k + 4], _snap[k + 5]).distance_to(_me)
		if d < best and way.dot(heading) > 0.9:
			best = d
			who = "police" if kind == SimConst.K_PCAR else "traffic"
	return who


func on_damaged(who: Fighter, amount: float, weapon: StringName, rivet: Fighter) -> void:
	if who == rivet:
		var had: float = hurt.get(String(weapon), 0.0)
		hurt[String(weapon)] = snappedf(had + amount, 0.1)


func see(snap: PackedFloat64Array, me: Vector2, mark: Vector2) -> void:
	var dt: float = DT
	_pace = me.distance_to(_me) / dt if _me != Vector2.INF else 0.0
	_snap = snap
	_me = me
	in_road_s += dt if absf(me.y - (mark.y - CitySimState.LANE_OFF[0])) < 4.0 else 0.0
	var ring: int = 0
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(snap[k + 1])
		if kind != SimConst.K_CAR and kind != SimConst.K_PCAR:
			continue
		var d: Vector2 = Vector2(snap[k + 4], snap[k + 5]) - mark
		if d.length() > NEAR_M:
			continue
		var slot: int = int(snap[k])
		var still: bool = snap[k + 8] < STILL_MPS
		car_s += dt
		metres += snap[k + 8] * dt
		still_s += dt if still else 0.0
		ring += 1 if still and Vector2(snap[k + 4], snap[k + 5]).distance_to(me) < 8.0 else 0
		_wait(slot, still)
		_through(slot, d)
	ring_s += ring * dt


func _wait(slot: int, still: bool) -> void:
	var had: int = _still.get(slot, 0)
	_still[slot] = had + 1 if still else 0
	var s: float = float(_still[slot]) * DT
	longest_s = maxf(longest_s, s)
	if still and absf(s - LONG_S) < DT * 0.5:
		long_waits += 1


## A car in his street that comes from one side of the mark to the other has got through.
func _through(slot: int, d: Vector2) -> void:
	if absf(d.y) > 6.0 or absf(d.x) < PAST_M:
		return
	var side: float = signf(d.x)
	if _side.get(slot, side) != side:
		passed += 1
	_side[slot] = side


func to_dict() -> Dictionary:
	return {
		"knocks": knocks,
		"hits": hits,
		"hurt": hurt,
		"in_road_s": snappedf(in_road_s, 0.1),
		"cars": snappedf(car_s, 0.1),
		"still_s": snappedf(still_s, 0.1),
		"mean_mps": snappedf(metres / maxf(car_s, 0.001), 0.01),
		"passed": passed,
		"longest_s": snappedf(longest_s, 0.1),
		"over_10_s": long_waits,
		"ring_s": snappedf(ring_s, 0.1),
	}
