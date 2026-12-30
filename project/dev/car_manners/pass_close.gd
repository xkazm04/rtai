class_name PassClose
extends RefCounted
## n45 swing-back (dev): what a near miss was. For a car off its lane and one that comes at it: the
## air between their hulls while they go by each other. `scrape` = under SCRAPE_M at a closing speed
## over MOVING, or under LATE_M after a course (both as they roll now) that met within COURSE_S:
## only a late brake or luck kept them apart. `close` = under CLOSE_M and neither: they pass.
## `courses` = such a course that ended with more air: they saw each other in time. Also every
## touch between two cars of the street, and with the parked one.

const SCRAPE_M: float = 0.25
const LATE_M: float = 1.0
const CLOSE_M: float = 2.0
const MOVING: float = 1.0
const COURSE_S: float = 0.7
const STEP_S: float = 0.1
const TOUCH_M: float = 0.05

var touches: Dictionary[String, String] = {}
var pairs: Dictionary[String, PackedFloat64Array] = {}  # least air, course met (1/0), tick, speed


## Rows as TrafficOverlapTally.depth reads them; [5] is the speed.
static func row(s: PackedFloat64Array, k: int) -> PackedFloat64Array:
	return PackedFloat64Array(
		[s[k], s[k + 4], s[k + 5], s[k + 6], s[k + 7], s[k + 8], PassTally.HALF_L, PassTally.HALF_W]
	)


static func at_later(r: PackedFloat64Array, t: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = r.duplicate()
	out[1] += r[3] * r[5] * t
	out[2] += r[4] * r[5] * t
	return out


static func corners(r: PackedFloat64Array) -> PackedVector2Array:
	var f: Vector2 = Vector2(r[3], r[4]) * r[6]
	var s: Vector2 = Vector2(-r[4], r[3]) * r[7]
	var at: Vector2 = Vector2(r[1], r[2])
	return PackedVector2Array([at + f + s, at + f - s, at - f - s, at - f + s])


## Metres of air between two hulls; 0 when they touch.
static func air(a: PackedFloat64Array, b: PackedFloat64Array) -> float:
	if TrafficOverlapTally.depth(a, b) > 0.0:
		return 0.0
	var least: float = INF
	var ca: PackedVector2Array = corners(a)
	var cb: PackedVector2Array = corners(b)
	for k: int in 4:
		for e: int in 4:
			var pb: Vector2 = Geometry2D.get_closest_point_to_segment(ca[k], cb[e], cb[(e + 1) % 4])
			var pa: Vector2 = Geometry2D.get_closest_point_to_segment(cb[k], ca[e], ca[(e + 1) % 4])
			least = minf(least, minf(pb.distance_to(ca[k]), pa.distance_to(cb[k])))
	return least


func meet(a: PackedFloat64Array, b: PackedFloat64Array, tick: int) -> void:
	if absf(a[1] - b[1]) > 20.0:
		return
	var name: String = "%d:%d" % [int(a[0]), int(b[0])]
	var m: PackedFloat64Array = pairs.get(name, PackedFloat64Array([INF, 0.0, tick, 0.0]))
	var gap: float = air(a, b)
	var closing: Vector2 = Vector2(a[3], a[4]) * a[5] - Vector2(b[3], b[4]) * b[5]
	if gap < m[0]:
		m[0] = gap
		m[2] = tick if m[1] == 0.0 else m[2]
		m[3] = closing.length()
	if m[1] == 0.0 and closing.length() > MOVING and _course(a, b):
		m[1] = 1.0
		m[2] = tick
	pairs[name] = m


static func _course(a: PackedFloat64Array, b: PackedFloat64Array) -> bool:
	for k: int in range(1, roundi(COURSE_S / STEP_S) + 1):
		var t: float = k * STEP_S
		if TrafficOverlapTally.depth(at_later(a, t), at_later(b, t)) > 0.0:
			return true
	return false


## Every car of the street this look, and the parked one last.
func touch(rows: Array[PackedFloat64Array], tick: int) -> void:
	for a: int in rows.size():
		for b: int in range(a + 1, rows.size()):
			if absf(rows[a][1] - rows[b][1]) > 6.0 or absf(rows[a][2] - rows[b][2]) > 6.0:
				continue
			var deep: float = TrafficOverlapTally.depth(rows[a], rows[b])
			var name: String = "%d:%d" % [int(rows[a][0]), int(rows[b][0])]
			if deep > TOUCH_M and not touches.has(name):
				var v: Vector2 = Vector2(rows[a][5], rows[b][5])
				touches[name] = "t%d %.2f m v %.1f %.1f" % [tick, deep, v.x, v.y]


func to_dict() -> Dictionary:
	var scrapes: Array[String] = []
	var passes: Array[String] = []
	var courses: Array[String] = []
	for name: String in pairs:
		var m: PackedFloat64Array = pairs[name]
		var said: String = "%s t%d air %.2f at %.1f m/s" % [name, int(m[2]), m[0], m[3]]
		if (m[1] > 0.0 and m[0] < LATE_M) or (m[0] < SCRAPE_M and m[3] > MOVING):
			scrapes.append(said + (" course" if m[1] > 0.0 else ""))
		elif m[0] < CLOSE_M:
			passes.append(said)
		if m[1] > 0.0 and m[0] >= LATE_M:
			courses.append(said)
	return {"scrapes": scrapes, "close": passes, "courses": courses, "all_touches": touches}
