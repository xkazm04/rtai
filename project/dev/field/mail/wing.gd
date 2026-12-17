class_name MailWing
extends RefCounted
## Swept panels, fins, mounted weapons and attachments for the wake.

const TIP := Vector3(5.74, .115, 2.069)
const GUN := Vector3(1.89, -.072, -.664)
const KEEL := Color("1c1c2a")
const MARK := Color("941618")
const SEAMS := Color("605864")
var m: MailMetal
var base: Color
var paint: Color
var enemy: bool
var ace: bool


func _init(parts: MailMetal, body: Color, band: Color, hostile: bool) -> void:
	m = parts
	base = body
	paint = band
	enemy = hostile


func build(s: float) -> void:
	_wing(s)
	_tail(s)
	if enemy:
		_blade(s)
	else:
		_details(s)


func _wing(s: float) -> void:
	var cuts: Array[float] = [0., .084, .241, .247, .46, .463, .624, .631, .867, .88, 1.]
	var bands: Array[float] = [0., .075, .098, .225, .382, .398, .554, .687, .748, .815, .929, 1.]
	for i: int in range(1, bands.size()):
		var a := bands[i - 1]
		var b := bands[i]
		var ink := base
		if i in [2, 5, 11]:
			ink = KEEL
		if i in [3, 6, 8]:
			ink = paint
		if i in [7, 9, 10]:
			ink = MARK if enemy else KEEL
		if ace:
			ink = paint if i in [3, 6, 9, 10] else base
			if i in [5, 7, 11]:
				ink = KEEL
		for j: int in range(1, cuts.size()):
			var c := cuts[j - 1]
			var d := cuts[j]
			var color := KEEL if j in [3, 5, 9] else ink
			if i == 10 and not ace:
				color = paint if j < 8 else KEEL
			if j == 1:
				color = m.TIN if i % 2 else m.SLATE
				if ace:
					color = MailCommander.GOLD
			_panel(s, Vector4(a, b, c, d), color)
		_seal(s, Vector2(a, b))
	m.drum(TIP * Vector3(s, 1., 1.) + Vector3.FORWARD * .154, .044, .426, paint, m.FACE)


func _plan(s: float, u: float, v: float, top: float) -> Vector3:
	if not enemy:
		u += (v - .52) * .148 * smoothstep(.22, .451, u) * (1. - smoothstep(.752, 1., u))
	var z := lerpf(-2.31 + u * 3.952, 1.343 + .726 * u, v)
	var rise := u * .115 + .141 * (1. - u * .69) * top * (1. - v * .33)
	return Vector3(s * lerpf(.631, TIP.x, u), rise, z)


func _panel(s: float, r: Vector4, color: Color) -> void:
	for h: float in [-1., 1.]:
		var a := r.x if s * h > 0. else r.y
		var b := r.y if s * h > 0. else r.x
		m.quad(
			_plan(s, a, r.z, h),
			_plan(s, a, r.w, h),
			_plan(s, b, r.w, h),
			_plan(s, b, r.z, h),
			color
		)


func _seal(s: float, a: Vector2) -> void:
	for v: float in [0., 1.]:
		m.quad(
			_plan(s, a.x, v, 1.),
			_plan(s, a.y, v, 1.),
			_plan(s, a.y, v, -1.),
			_plan(s, a.x, v, -1.),
			KEEL
		)


func _tail(s: float) -> void:
	var p := Vector3(s * .843, .4, .72)
	var tip := Vector3(s * 1.386, 1.914, 1.581)
	if enemy:
		tip.x *= 1.457
		tip.y *= .736
	for h: float in [-1., 1.]:
		var d := Vector3(h * .062, 0., 0.)
		var a := p + d + Vector3.FORWARD * .928
		var b := p + d + Vector3.BACK * .943
		var c := tip + d + Vector3.BACK * .312
		var e := tip + d + Vector3.FORWARD * .256
		var q := a.lerp(e, .785)
		var r := b.lerp(c, .785)
		m.quad(a, b, r, q, base)
		m.quad(q, r, c, e, paint)
		_tail_mark(a, b, c, e, h)
		m.stripe(b, c, Vector3.RIGHT, .048, KEEL)
		m.stripe(a, e, Vector3.RIGHT, .077, paint)
	m.box(tip, Vector3(.147, .109, .611), KEEL, .044)
	m.box(tip + Vector3.BACK * .284, Vector3(.164, .116, .094), MailNozzle.BRASS, .022)
	if not enemy:
		m.box(tip + Vector3.BACK * .346, Vector3(.105, .07, .07), MailNozzle.RED, .012)


func _tail_mark(a: Vector3, b: Vector3, c: Vector3, e: Vector3, h: float) -> void:
	var depth := Vector3.RIGHT * .006 * h
	var dark := paint if enemy else KEEL
	var d := a.lerp(e, .62) + depth
	var f := b.lerp(c, .62) + depth
	var g := a.lerp(e, .691) + depth
	var j := b.lerp(c, .691) + depth
	m.quad(d, f, j, g, dark)
	var u := a.lerp(e, .331) + depth
	var v := b.lerp(c, .331) + depth
	var l := a.lerp(e, .491) + depth
	var r := b.lerp(c, .491) + depth
	m.quad(u.lerp(v, .474), u.lerp(v, .61), l.lerp(r, .964), l.lerp(r, .842), dark)
	m.quad(u.lerp(v, .474), u.lerp(v, .61), l.lerp(r, .413), l.lerp(r, .266), dark)
	if a.x < 0:
		var dot := d.lerp(f, .781) + Vector3.BACK * .072
		m.box(dot, Vector3(.037, .068, .126), MailNozzle.BRASS, .012)


func _details(s: float) -> void:
	_service(s)
	var pod := GUN * Vector3(s, 1., 1.)
	m.drum(pod, .126, 1.691, m.TIRES, m.FACE)
	m.drum(pod + Vector3.BACK * .247, .15, 1.31, base, m.FACE)
	m.drum(pod + Vector3.BACK * .483, .159, .148, paint, m.FACE)
	for i: int in 16:
		var x := i * .034 + .247
		for v: float in [.234, .617]:
			m.drum(_plan(s, x, v, 1.), .014, .016, SEAMS)
	for i: int in 4:
		var a := _plan(s, .227, .294 + i * .064, 1.04)
		m.box(a, Vector3(.17, .032, .063), KEEL, .019)


func _service(s: float) -> void:
	var mid := _plan(s, .411, .748, 1.16)
	m.box(mid, Vector3(.481, .034, .241), SEAMS, .044)
	m.box(mid + Vector3.UP * .013, Vector3(.445, .038, .194), base, .036)
	for k: int in 2:
		var step := Vector3(k * .292 - .146, .037, .0)
		m.box(mid + step, Vector3(.067, .017, .024), KEEL, .007)
	var latch := _plan(s, .786, .882, 1.21)
	m.box(latch, Vector3(.462, .073, .174), KEEL, .034)
	m.box(latch + Vector3.UP * .023, Vector3(.412, .071, .086), MailNozzle.BRASS, .017)
	if s > .0:
		return
	for k: int in 3:
		var x := .296 + .042 * k
		m.quad(
			_plan(s, x, .31, 1.09),
			_plan(s, x + .024, .348, 1.09),
			_plan(s, x + .024, .573, 1.09),
			_plan(s, x, .538, 1.09),
			paint
		)


func _blade(s: float) -> void:
	var p := Vector3(.76 * s, .0, .0)
	m.box(p, Vector3(.42, .662, 2.85), paint, .122)
	m.box(p + Vector3.FORWARD * 1.04, Vector3(.391, .576, 1.03), KEEL, .083)
	var gun := Vector3(s * 2.13, -.116, .01)
	m.drum(gun, .132, 2.647, MARK, m.FACE)
	m.drum(gun + Vector3.FORWARD * 1.292, .143, .371, m.TIRES, m.FACE)
	m.drum(gun + Vector3.FORWARD * 1.478, .103, .077, SEAMS, m.FACE)
	m.drum(gun + Vector3.FORWARD * 1.514, .077, .034, KEEL, m.FACE)
	for i: int in 4:
		var x := Vector3((.917 - i * .041) * s, .296, -1.046)
		m.box(x, Vector3(.016, .068, .768), paint, .004)
	var stripe := m.HONEY if ace else paint
	for i: int in 3:
		var p0 := _plan(s, .363 + .026 * i, .186, 1.08)
		var p1 := _plan(s, .363 + .026 * i, .674, 1.08)
		m.stripe(p0, p1, Vector3.UP, .066, stripe)
	var end := _plan(s, .961, .63, 1.)
	m.box(end, Vector3(.271, .071, .38), KEEL, .026)
	m.box(end + Vector3.UP * .043, Vector3(.169, .029, .36), stripe, .011)
