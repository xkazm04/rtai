class_name TrafficOverlapTally
extends RefCounted
## n45 traffic: what a player would call wrong about the street's cars, counted from positions only
## (dev; traffic_overlap_probe feeds it every SAMPLE_TICKS ticks). A car is a row [key, x, y, hx,
## hy, v, half length, half width, group]; groups: the sim's cars, Rivet's service cars, the kerb.
## Overlap = the drawn boxes' shallowest penetration (separating axes) over DEEP_M. Askew = under
## SLOW_MPS and over ASKEW_DEG off the street's axes for more than ASKEW_S.

enum { SIM, SERVICE, KERB }

const SAMPLE_TICKS: int = 6
const DEEP_M: float = 0.3
const SLOW_MPS: float = 0.5
const ASKEW_DEG: float = 15.0
const ASKEW_S: float = 3.0
const GROUPS: Array[String] = ["sim", "service", "kerb"]

var pair_seconds: Dictionary[String, float] = {}
var pairs: Dictionary[String, bool] = {}
var askew: Dictionary[String, String] = {}
var askew_seconds: float = 0.0
var worst: Array[String] = []
var _askew_for: Dictionary[int, float] = {}


func sample(rows: Array[PackedFloat64Array], tick: int) -> void:
	var dt: float = SAMPLE_TICKS * SimClock.TICK_DT
	for a: int in rows.size():
		_askew(rows[a], dt)
		if rows[a][8] != SIM:
			continue
		for b: int in rows.size():
			if b == a or (rows[b][8] == SIM and b < a):
				continue
			if absf(rows[a][1] - rows[b][1]) > 7.0 or absf(rows[a][2] - rows[b][2]) > 7.0:
				continue
			var d: float = depth(rows[a], rows[b])
			if d <= DEEP_M:
				continue
			var kind: String = "sim-" + GROUPS[int(rows[b][8])]
			pair_seconds[kind] = pair_seconds.get(kind, 0.0) + dt
			var name: String = "%s:%d:%d" % [kind, int(rows[a][0]), int(rows[b][0])]
			if not pairs.has(name) and worst.size() < 12:
				worst.append(_line(tick, name, d, rows[a], rows[b]))
			pairs[name] = true


static func _line(
	tick: int, name: String, d: float, a: PackedFloat64Array, b: PackedFloat64Array
) -> String:
	var where: String = "%.1f,%.1f h %.2f,%.2f v %.1f"
	var one: String = where % [a[1], a[2], a[3], a[4], a[5]]
	var two: String = where % [b[1], b[2], b[3], b[4], b[5]]
	return "t%d %s depth %.2f: %s | %s" % [tick, name, d, one, two]


func _askew(r: PackedFloat64Array, dt: float) -> void:
	if r[8] != SIM:
		return
	var key: int = int(r[0])
	var off: float = rad_to_deg(asin(clampf(minf(absf(r[3]), absf(r[4])), 0.0, 1.0)))
	if r[5] >= SLOW_MPS or off <= ASKEW_DEG:
		@warning_ignore("return_value_discarded")
		_askew_for.erase(key)
		return
	_askew_for[key] = _askew_for.get(key, 0.0) + dt
	if _askew_for[key] > ASKEW_S:
		askew_seconds += dt
		if not askew.has(str(key)):
			askew[str(key)] = "%.1f,%.1f h %.2f,%.2f" % [r[1], r[2], r[3], r[4]]


## The shallowest penetration of two oriented boxes in metres; 0 or less when they are apart.
static func depth(a: PackedFloat64Array, b: PackedFloat64Array) -> float:
	var least: float = INF
	for r: PackedFloat64Array in [a, b]:
		for axis: Vector2 in [Vector2(r[3], r[4]), Vector2(-r[4], r[3])]:
			var gap: float = absf((b[1] - a[1]) * axis.x + (b[2] - a[2]) * axis.y)
			least = minf(least, _reach(a, axis) + _reach(b, axis) - gap)
	return least


static func _reach(r: PackedFloat64Array, axis: Vector2) -> float:
	var along: float = absf(r[3] * axis.x + r[4] * axis.y)
	var across: float = absf(-r[4] * axis.x + r[3] * axis.y)
	return r[6] * along + r[7] * across


func to_dict() -> Dictionary:
	var by: Dictionary[String, int] = {}
	for name: String in pairs:
		var kind: String = name.get_slice(":", 0)
		by[kind] = by.get(kind, 0) + 1
	return {
		"pairs": by,
		"pair_seconds": pair_seconds,
		"askew_cars": askew.size(),
		"askew_seconds": snappedf(askew_seconds, 0.1),
		"askew": askew,
		"first": worst,
	}
