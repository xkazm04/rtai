class_name DoctorTorn
extends RefCounted
## A body drawn in parts that come apart. Rivet acting on the move is two halves of two drawings
## (RivetHalves): his upper body and the legs that run under it. Both outlines are read as they
## are drawn; when air shows between them all round for more than a moment, he is torn.

## Pixels of air (of the view's own, 720 high in the doctor's window) that a player sees. Halves
## that are joined read up to 2.9; the slam's raise off its legs read 8 to 31.
const TORN_PX: float = 4.0
## The raise is two samples long.
const HOLD_TICKS: int = 2

var _findings: DoctorFindings
var _since: int = -1
var _worst: float = 0.0


func _init(findings: DoctorFindings) -> void:
	_findings = findings


func check(s: DoctorSample) -> void:
	for p: DoctorThing in s.people:
		if p.parts < 2:
			continue
		_findings.looked(&"torn")
		if p.gap_px <= TORN_PX or not s.in_picture(p.pos):
			_since = -1
			continue
		_since = s.tick if _since < 0 else _since
		if s.tick - _since < HOLD_TICKS:
			continue
		var what: String = "%s comes apart: %d px of air between his halves" % [p.who, p.gap_px]
		var f: DoctorFinding = _findings.report(&"torn", [p], what, 50.0 + p.gap_px, s.tick)
		if p.gap_px > _worst:  # the still shows the widest tear
			_worst = p.gap_px
			f.what = what
			if not _findings.fresh.has(f):
				_findings.fresh.append(f)


## Reads Rivet's rig into `t`: how many drawn parts he is in now and the air between them.
static func read(t: DoctorThing, rig: CutRig) -> void:
	if rig == null or rig.head_card == null or not rig.head_card.is_visible_in_tree():
		return
	var upper: Sprite2D = rig.head_card.get_node_or_null(RivetHalves.POSE) as Sprite2D
	if upper == null or not upper.visible:
		upper = rig.head_card
	var legs: Sprite2D = rig.head_card.get_node_or_null(RivetHalves.LEGS) as Sprite2D
	if legs == null or not legs.is_visible_in_tree():
		return
	if not RivetHalfSheet.on(upper) or not RivetHalfSheet.on(legs):
		return
	t.parts = 2
	t.gap_px = apart(_drawn(upper), _drawn(legs), TORN_PX)


## The triangles of a half as they stand in the view, three points each.
static func _drawn(card: Sprite2D) -> PackedVector2Array:
	var half: RivetHalfSheet = card.get_meta(RivetHalfSheet.META)
	var at: Transform2D = card.get_global_transform_with_canvas()
	var out: PackedVector2Array = []
	for i: int in half._cut.triangles:
		@warning_ignore("return_value_discarded")
		out.append(at * half._corners[i])
	return out


## The air between two shapes of triangles; 0 when they cross. It stops looking as soon as they
## are found within `near` of each other.
static func apart(a: PackedVector2Array, b: PackedVector2Array, near: float) -> float:
	var best: float = INF
	for pair: Array in [[a, b], [b, a]]:
		var points: PackedVector2Array = pair[0]
		var shape: PackedVector2Array = pair[1]
		for p: Vector2 in points:
			best = minf(best, _off(p, shape, near))
			if best <= near:
				return best
	return 0.0 if _cross(a, b) else best


static func _off(p: Vector2, shape: PackedVector2Array, near: float) -> float:
	var best: float = INF
	for i: int in range(0, shape.size() - 2, 3):
		var u: Vector2 = shape[i]
		var v: Vector2 = shape[i + 1]
		var w: Vector2 = shape[i + 2]
		if Geometry2D.point_is_inside_triangle(p, u, v, w):
			return 0.0
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, u, v)))
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, v, w)))
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, w, u)))
		if best <= near:
			return best
	return best


## Two thin shapes can cross with no corner of either inside the other.
static func _cross(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for i: int in a.size():
		var to: Vector2 = a[i - i % 3 + (i + 1) % 3]
		for k: int in b.size():
			var end: Vector2 = b[k - k % 3 + (k + 1) % 3]
			if Geometry2D.segment_intersects_segment(a[i], to, b[k], end) != null:
				return true
	return false
