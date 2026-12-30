class_name DoctorSolidRules
extends RefCounted
## Two solid things in one place: a car in a car, in a wall or in a prop, a person in a car or in a
## wall; and a car painted over somebody who stands in front of it. Each has to last a moment:
## a shunt, a vault and a fall go through such pictures and nobody minds.

const HOLD_TICKS: int = 20
const CAR_SHARE: float = 0.06
const CAR_WALL_M: float = 0.45
const PERSON_CAR_M: float = 0.3
const PERSON_WALL_M: float = 0.4
const PERSON_TALL_M: float = 1.7
## This much of a person has to be painted over.
const COVERED_M: float = 0.55

var _findings: DoctorFindings
## rule + bodies -> the ticks it has lasted, and the last tick it was seen.
var _held: Dictionary[String, Vector2i] = {}


func _init(findings: DoctorFindings) -> void:
	_findings = findings


func check(s: DoctorSample) -> void:
	for i: int in s.cars.size():
		var a: DoctorThing = s.cars[i]
		if not s.in_picture(a.pos, -1.0):
			continue
		for k: int in s.cars.size():
			if k > i or (k < i and not s.in_picture(s.cars[k].pos, -1.0)):
				_car_in_car(s, a, s.cars[k])
		if not a.fixed:
			_car_in_wall(s, a)
			_car_in_prop(s, a)
		for p: DoctorThing in s.people:
			if p.alive and p.pos.distance_to(a.pos) < a.half.x + 2.0:
				_person_in_car(s, a, p)
				_painted_over(s, a, p)
	for p: DoctorThing in s.people:
		if p.alive and s.in_picture(p.pos):
			_findings.looked(&"person_in_wall")
			var deep: float = s.depth_in_wall(p.pos)
			if deep > PERSON_WALL_M:
				_hold(&"person_in_wall", [p], "%s stands %.1f m inside a wall" % [p.who, deep], s)
	for key: String in _held.keys():
		if _held[key].y != s.tick:
			@warning_ignore("return_value_discarded")
			_held.erase(key)


func _car_in_car(s: DoctorSample, a: DoctorThing, b: DoctorThing) -> void:
	_findings.looked(&"car_in_car")
	var share: float = DoctorThing.shared(a, b)
	if share > CAR_SHARE:
		var what: String = "%s and %s: %d %% of one in the other" % [a.who, b.who, share * 100.0]
		_hold(&"car_in_car", [a, b], what, s, 40.0 + share * 100.0)


func _car_in_wall(s: DoctorSample, a: DoctorThing) -> void:
	_findings.looked(&"car_in_wall")
	var inside: int = 0
	var points: PackedVector2Array = a.hull(CAR_WALL_M)
	for i: int in 4:
		for at: Vector2 in [points[i], points[i].lerp(points[(i + 1) % 4], 0.5)]:
			inside += int(s.depth_in_wall(at) > 0.0)
	if inside > 0:
		_hold(&"car_in_wall", [a], "%s is in a building" % a.who, s, 40.0 + inside * 10.0)


func _car_in_prop(s: DoctorSample, a: DoctorThing) -> void:
	var hull: PackedVector2Array = a.hull(CAR_WALL_M)
	for i: int in s.props.size():
		var r: Rect2 = s.props[i].grow(-0.1)
		if not r.has_area() or r.get_center().distance_to(a.pos) > a.half.x + r.size.length():
			continue
		_findings.looked(&"car_in_prop")
		var box: PackedVector2Array = [
			r.position,
			r.position + Vector2(r.size.x, 0.0),
			r.end,
			r.position + Vector2(0.0, r.size.y)
		]
		if not Geometry2D.intersect_polygons(hull, box).is_empty():
			_hold(&"car_in_prop", [a], "%s stands in a %s" % [a.who, s.prop_names[i]], s, 35.0)


func _person_in_car(s: DoctorSample, a: DoctorThing, p: DoctorThing) -> void:
	_findings.looked(&"person_in_car")
	var deep: float = a.depth_of(p.pos)
	if deep > PERSON_CAR_M and not p.busy:
		_hold(&"person_in_car", [a, p], "%s stands %.1f m inside %s" % [p.who, deep, a.who], s)


## He stands south of the car (nearer to the camera) and the car's card is painted over him.
func _painted_over(s: DoctorSample, a: DoctorThing, p: DoctorThing) -> void:
	if not a.over_people:
		return
	_findings.looked(&"painted_over")
	var edge: float = -INF
	var hull: PackedVector2Array = a.hull(0.1)
	for i: int in 4:
		var u: Vector2 = hull[i]
		var v: Vector2 = hull[(i + 1) % 4]
		if minf(u.x, v.x) <= p.pos.x and p.pos.x <= maxf(u.x, v.x) and u.x != v.x:
			edge = maxf(edge, lerpf(u.y, v.y, (p.pos.x - u.x) / (v.x - u.x)))
	var covered: float = PERSON_TALL_M - (p.pos.y - edge)
	if edge > -INF and p.pos.y > edge and covered > COVERED_M:
		var what: String = "%s is painted over %s, who stands in front" % [a.who, p.who]
		_hold(&"painted_over", [p, a], what, s, 25.0 + 30.0 * covered)


func _hold(
	rule: StringName, who: Array[DoctorThing], what: String, s: DoctorSample, bad: float = 60.0
) -> void:
	var key: String = rule
	for t: DoctorThing in who:
		key += "|" + t.id
	var was: Vector2i = _held.get(key, Vector2i(s.tick, s.tick))
	_held[key] = Vector2i(was.x, s.tick)
	if s.tick - was.x >= HOLD_TICKS:
		var f: DoctorFinding = _findings.report(rule, who, what, bad, s.tick)
		f.bad = maxi(f.bad, 1)
