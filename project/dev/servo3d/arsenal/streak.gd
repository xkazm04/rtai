extends RefCounted
## Connect successive measured blade poses. Interpolate the angular samples to
## preserve the tip radius on a short, fast swing and taper both borders.
const STEEL := Color(1.43, 2.4, 1.98)
const EDGE := Color(.028, 2.37, 1.92)
const SMOKE := Color(.009, .557, 1.24)
var _root: Array[Vector3] = []
var _edge: Array[Vector3] = []
var _clock: int = -1
var _brush: DuelFx3D
var _fade: float
var _power: float


func reset() -> void:
	_root.clear()
	_edge.clear()
	_clock = -1


func draw(d: DuelState3D, g: ServoGrip3D, brush: DuelFx3D) -> void:
	var age: int = d.gear.age(d) - d.gear.stroke.contact
	if not d.swing or age < -5 or age > 9:
		reset()
		return
	_brush = brush
	if _clock != d.tick:
		_clock = d.tick
		_edge.push_front(g.edge)
		_root.push_front(g.root.lerp(g.edge, .181))
		if _edge.size() > 6:
			@warning_ignore("return_value_discarded")
			_edge.pop_back()
			@warning_ignore("return_value_discarded")
			_root.pop_back()
	_fade = smoothstep(-5., -1., age) * (1. - smoothstep(4, 10, age))
	_power = 1.35 if d.combo == 3 else 1.
	for i: int in range(1, _edge.size()):
		_sweep(i)


func _sweep(i: int) -> void:
	var p: Vector3 = _root[i - 1]
	var q: Vector3 = _edge[i - 1]
	var a: Vector3 = q - p
	var b: Vector3 = _edge[i] - _root[i]
	if a.dot(b) < -.985 * a.length() * b.length():
		return
	for j: int in range(1, 5):
		var unit: float = j * .25
		var span := minf(5.5, float(_edge.size()) - 1.)
		var u: float = (1. - (i - 1. + unit) / span) * _fade
		var r: Vector3 = _root[i - 1].lerp(_root[i], unit)
		var s: Vector3 = r + a.slerp(b, unit)
		_strip(p.lerp(q, .082), q, r.lerp(s, .082), s, u)
		p = r
		q = s


func _strip(p: Vector3, q: Vector3, r: Vector3, s: Vector3, t: float) -> void:
	var tint := Color(SMOKE, t * t * .22 * _power)
	var cut := .73 - .59 * t
	p = p.lerp(q, cut)
	r = r.lerp(s, cut)
	_brush.wedge(p, q, s, tint, tint)
	_brush.wedge(p, s, r, tint, tint)
	var a: Vector3 = p.lerp(q, .43 - .31 * t)
	var b: Vector3 = r.lerp(s, .43 - .31 * t)
	var glow := Color(EDGE, t * t * .315)
	_brush.wedge(a, q, s, glow, glow)
	_brush.wedge(a, s, b, glow, glow)
	_brush.beam(q, s, t * .068 * _power, Color(EDGE, t * .6))
	_brush.beam(q, s, t * .031 * _power, Color(STEEL, t))
	_brush.beam(p.lerp(q, .87), r.lerp(s, .87), .015 * t, Color(EDGE, t))
