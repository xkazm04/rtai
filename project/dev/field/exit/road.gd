class_name ExitRoad04
extends RefCounted
## The same metre coordinate drives handling, the overhead map and both ribbons of tarmac.
## Longitudinal distance always increases, even where the carriageways part over the bay.

const FINISH := 2736.
const FORK := 1120.
const JOIN := 1540.
const EDGE := 8.
const START := -30

var _centres := PackedVector3Array()


func _init() -> void:
	var p := Vector3.ZERO
	for i: int in range(START, 3200):
		var yaw: float = heading(i + .5)
		p.y = 3. * sin(i * .016) + 4.5 * sin(i * .009)
		@warning_ignore("return_value_discarded")
		_centres.append(p)
		p += Vector3(sin(yaw), 0, -cos(yaw))


static func heading(s: float) -> float:
	var coast: float = .63 * sin(s * .014) + .36 * sin(s * .022 - .81)
	coast += .18 * sin(s * .033 + .1)
	var fork: float = smoothstep(FORK - 145, FORK, s) * (1. - smoothstep(JOIN, JOIN + 145, s))
	return lerpf(coast, .08, fork)


static func width(s: float) -> float:
	return EDGE * (.5 + .5 * smoothstep(0., 58., minf(s - FORK, JOIN - s)))


static func split(s: float) -> bool:
	return s >= FORK and s <= JOIN


static func lane(s: float, side: int, x: float) -> float:
	if side == 0 or not split(s):
		return x
	var w: float = width(s)
	return (w + 28. * _bay(s)) * side + x * w / EDGE


static func bend(s: float, side: int) -> float:
	var k: float = (angle(s + 5., side) - angle(s - 5., side)) * 6.5
	return clampf(k, -1., 1.)


static func angle(s: float, side: int) -> float:
	var spur: float = (_bay(s + 1.) - _bay(s - 1.)) * 14. * side
	return heading(s) + atan(spur)


static func _bay(s: float) -> float:
	var t: float = clampf((s - FORK) / (JOIN - FORK), 0., 1.)
	return pow(sin(t * PI), 2.)


func point(s: float, side: int = 0, x: float = 0.) -> Vector3:
	var d: float = clampf(s - START, 0., _centres.size() - 2.)
	var i: int = floori(d)
	var p: Vector3 = _centres[i].lerp(_centres[i + 1], d - i)
	var bank: float = -bend(s, side) * .124
	var shift: float = lane(s, side, x)
	p += Vector3(cos(heading(s)), 0, sin(heading(s))) * shift
	p.y += sin(bank) * x
	if side:
		p.y -= _bay(s) * 7. * side
	return p


func frame(s: float, side: int = 0, x: float = 0.) -> Transform3D:
	var slope: float = (point(s + 1., side).y - point(s - 1., side).y) * .5
	var yaw := Basis(Vector3.UP, -angle(s, side))
	var axes: Basis = yaw * Basis(Vector3.RIGHT, atan(slope))
	axes *= Basis(Vector3.BACK, -bend(s, side) * .124)
	return Transform3D(axes, point(s, side, x))
