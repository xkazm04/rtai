class_name ThroneModel
extends RefCounted
## A lacquered deck with a raised cabin, rolled bumpers and open wheel arches.
## The walls and roof use the same approved cuts at every angle.

const FINISH: String = "res://dev/throne_study/throne_ink.gdshader"
const GOLD: Color = KingCarTrim.GOLD
const DARK: Color = KingCarTrim.GOLD_DARK
const HI: Color = KingCarTrim.GOLD_HI
const BLACK: Color = KingBodyView.CAR_BLACK
const ROOF: float = KingCarStack.ROOF_M
const L: float = KingBodyView.CAR_LEN_M * 0.5
const W: float = KingBodyView.CAR_W_M * 0.5
const SIDES: int = 24


static func finish() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(FINISH) as Shader
	for name: String in ["roof", "side", "front", "rear"]:
		var art: Texture2D = load(KingCarWalls.DIR % [55, "car_" + name]) as Texture2D
		material.set_shader_parameter(name, art)
	return material


static func coach() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	# The sill and the painted body follow the spring. The two footplates do not.
	m.bar(Vector3(0, 0.58, 0), Vector3(L - 0.05, 0.37, W - 0.28), Ink.INK)
	for sign_z: float in [-1.0, 1.0]:
		for foot: float in KingCarStack.WHEELS_K:
			_guard(m, foot * L * 2.0, sign_z)
	for end: float in [-1.0, 1.0]:
		_bumper(m, end)
	_panels(m)
	return m.mesh()


## Low footplates fixed to the frame, under the leaning coach. The brass rail is
## continuous, the shorter black strip slides out under a rider hanging off his side.
static func boards() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	for side: float in [-1.0, 1.0]:
		var seat: Vector3 = Vector3(0.15, 0.18, side * 1.55)
		m.bar(Vector3(0.0, 0.18, side * 1.05), Vector3(1.20, 0.05, 0.32), Ink.INK)
		_tread(m, seat, 1.35, 0.38, 0.12)
		for x: float in [-0.90, -0.75, -0.60, -0.45]:
			m.bar(seat + Vector3(x, 0.013, 0.0), Vector3(0.032, 0.012, 0.22), DARK)
	return m.mesh()


static func slide() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	var mid: Vector3 = Vector3(KingRigs.RIDERS[2].x, 0.09, 1.405)
	_tread(m, mid, 0.65, 0.485, 0.1)
	for x: float in [-0.45, 0.45]:
		m.bar(mid + Vector3(x, 0.013, 0.0), Vector3(0.028, 0.01, 0.4), DARK)
	return m.mesh()


static func _tread(m: ThronePanels, seat: Vector3, x: float, z: float, bevel: float) -> void:
	var base: PackedVector3Array = ThronePanels.ring(seat - Vector3.UP * 0.05, x, z, bevel)
	var edge: PackedVector3Array = ThronePanels.ring(seat - Vector3.UP * 0.02, x, z, bevel)
	var trim: PackedVector3Array = ThronePanels.ring(seat, x - 0.02, z - 0.02, bevel)
	var centre: PackedVector3Array = ThronePanels.ring(
		seat + Vector3.UP * 0.015, x - 0.065, z - 0.065, bevel
	)
	m.band(base, edge, Ink.INK)
	m.band(edge, trim, GOLD)
	m.band(trim, centre, DARK)
	m.lid(centre, KingCarStack.SIDE)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var stud: Vector3 = Vector3(sx * (x - 0.16), 0.023, sz * (z - 0.135))
			m.bar(seat + stud, Vector3(0.045, 0.012, 0.045), GOLD)


static func _panels(m: ThronePanels) -> void:
	var base: PackedVector3Array = ThronePanels.ring(Vector3.UP * 0.33, L, W, 0.21)
	var belt: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.02, L, W, 0.21)
	var shoulder: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.10, L, W, 0.18)
	var edge: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.22, L - 0.08, W - 0.08, 0.15)
	m.band(base, belt, BLACK, true)
	m.band(belt, shoulder, DARK)
	m.band(shoulder, edge, BLACK, true)
	m.lid(edge, BLACK, true)
	# Sloping windscreen and cabin sides. The painted ring on the bonnet stays at mount height.
	var sill: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, 1.22, 0), 3.04, 1.15, 0.13)
	var lip: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, 1.38, 0), 2.93, 1.03, 0.13)
	var crown: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, ROOF, 0), 2.89, 0.99, 0.13)
	m.band(sill, lip, KingCarStack.GLASS, true)
	m.band(lip, crown, GOLD)
	m.lid(crown, BLACK, true)


static func _bumper(m: ThronePanels, s: float) -> void:
	var mid: Vector3 = Vector3((L + 0.04) * s, 0.26, 0.0)
	m.bar(mid, Vector3(0.16, 0.15, 1.19), Ink.INK)
	m.bar(mid + Vector3(0.03 * s, 0.03, 0), Vector3(0.14, 0.09, 1.15), GOLD)
	m.bar(mid + Vector3(0.04 * s, 0.16, 0), Vector3(0.10, 0.025, 1.10), DARK)
	m.bar(mid + Vector3(0.08 * s, 0.19, 0), Vector3(0.035, 0.015, 1.06), HI)
	for side: float in [-1.0, 1.0]:
		var lug: Vector3 = mid + Vector3(0.12 * s, 0.08, 0.62 * side)
		m.bar(lug, Vector3(0.13, 0.2, 0.10), Ink.INK)
		m.bar(lug + Vector3.UP * 0.20, Vector3(0.10, 0.02, 0.06), GOLD)


## Raised rolled lip over a wheel, with a gilt ridge on each outer curve.
static func _guard(m: ThronePanels, x: float, s: float) -> void:
	for i: int in 12:
		var a: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, PI * float(i) / 12.0)
		var b: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, PI * float(i + 1) / 12.0)
		var p: Vector3 = Vector3(x, KingCarStack.TYRE_M.x, 1.53 * s)
		var q: Vector3 = Vector3(x, KingCarStack.TYRE_M.x, 1.16 * s)
		m.enamel = Ink.INK
		m.quad(p + a * 0.51, p + b * 0.51, p + b * 0.64, p + a * 0.64)
		m.enamel = KingCarStack.SIDE
		m.quad(p + a * 0.64, p + b * 0.64, q + b * 0.7, q + a * 0.7)
		m.enamel = GOLD
		m.quad(p + a * 0.64, p + b * 0.64, p + b * 0.69, p + a * 0.69)


## One spinning wheel shared by all four hubs. Raised spokes turn with the tyre.
static func wheel() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	var radius: float = KingCarStack.TYRE_M.x
	var half: float = KingCarStack.TYRE_M.y * 0.5
	for i: int in SIDES:
		var a: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, TAU * float(i) / SIDES)
		var b: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, TAU * float(i + 1) / SIDES)
		var end: Vector3 = Vector3.BACK * half
		m.enamel = KingCarStack.TYRE
		m.quad(a * radius - end, b * radius - end, b * radius + end, a * radius + end)
		for s: float in [-1.0, 1.0]:
			var p: Vector3 = end * s
			m.enamel = KingCarStack.SIDE_LOW
			m.quad(p + a * radius, p + b * radius, p + b * 0.32, p + a * 0.32)
			var cap: Vector3 = p * 1.16
			m.enamel = GOLD if i % 3 == 0 else DARK
			m.quad(p + a * 0.32, p + b * 0.32, cap + b * 0.17, cap + a * 0.17)
			m.enamel = HI
			m.triangle(cap + a * 0.17, cap + b * 0.17, cap * 1.3)
	return m.mesh()
