class_name ThroneModel
extends RefCounted
## A lacquered deck with a raised cabin, rolled bumpers and open wheel arches.
## The walls and roof use the same approved cuts at every angle.

const FINISH: String = "res://features/bosses/king/throne_ink.gdshader"
const GOLD: Color = KingCarTrim.GOLD
const DARK: Color = KingCarTrim.GOLD_DARK
const HI: Color = KingCarTrim.GOLD_HI
const BLACK: Color = KingBodyView.CAR_BLACK
const ROOF: float = KingCarStack.ROOF_M
const L: float = KingBodyView.CAR_LEN_M * 0.5
const W: float = KingBodyView.CAR_W_M * 0.5
const SIDES: int = 24
const SILL_M: float = 0.33
const STEP_HALF: Vector2 = Vector2(0.65, 0.51)


static func finish() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(FINISH) as Shader
	for name: String in ["roof", "side", "front", "rear"]:
		var art: Texture2D = load(KingCarWalls.DIR % [55, "car_" + name]) as Texture2D
		material.set_shader_parameter(name, art)
	return material


static func coach() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	_panels(m)
	_headlamps(m)
	return m.mesh()


static func chassis() -> ArrayMesh:
	var m: ThronePanels = boards()
	var pan: PackedVector3Array = ThronePanels.ring(Vector3.UP * 0.19, L - 0.08, W - 0.08, 0.20)
	var seam: PackedVector3Array = ThronePanels.ring(Vector3.UP * SILL_M, L, W, 0.21)
	m.band(pan, seam, BossView.INK_INK)
	m.lid(seam, BossView.INK_INK)
	for sign_z: float in [-1.0, 1.0]:
		for foot: float in KingCarStack.WHEELS_K:
			_guard(m, foot * L * 2.0, sign_z)
	for end: float in [-1.0, 1.0]:
		_bumper(m, end)
	return m.mesh()


## Low footplates fixed to the frame, under the leaning coach. The brass rail is
## continuous, the shorter black strip slides out under a rider hanging off his side.
static func boards() -> ThronePanels:
	var m: ThronePanels = ThronePanels.new()
	for side: float in [-1.0, 1.0]:
		var seat: Vector3 = Vector3(0.15, 0.18, side * 1.55)
		m.bar(Vector3(0.15, 0.18, side * 1.05), Vector3(1.20, 0.05, 0.32), BossView.INK_INK)
		_tread(m, seat, 1.35, 0.38, 0.12)
		for x: float in [-0.90, -0.75, -0.60, -0.45]:
			m.bar(seat + Vector3(x, 0.013, 0.0), Vector3(0.032, 0.012, 0.22), DARK)
	return m


static func slide() -> ArrayMesh:
	var m: ThronePanels = ThronePanels.new()
	var mid: Vector3 = Vector3(KingRigs.RIDERS[2].x, 0.09, 1.43)
	_tread(m, mid, STEP_HALF.x, STEP_HALF.y, 0.1)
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
	m.band(base, edge, BossView.INK_INK)
	m.band(edge, trim, GOLD)
	m.band(trim, centre, DARK)
	m.lid(centre, KingCarStack.SIDE)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var stud: Vector3 = Vector3(sx * (x - 0.16), 0.023, sz * (z - 0.135))
			m.bar(seat + stud, Vector3(0.045, 0.012, 0.045), GOLD)


static func _panels(m: ThronePanels) -> void:
	var base: PackedVector3Array = ThronePanels.ring(Vector3.UP * SILL_M, L, W, 0.21)
	var belt: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.02, L, W, 0.21)
	var shoulder: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.10, L, W, 0.18)
	var edge: PackedVector3Array = ThronePanels.ring(Vector3.UP * 1.22, L - 0.08, W - 0.08, 0.15)
	m.band(base, belt, BLACK, true)
	m.band(belt, shoulder, DARK)
	m.band(shoulder, edge, BLACK)
	m.lid(edge, BLACK)
	for sign_z: float in [-1.0, 1.0]:
		var sill_bar: Vector3 = Vector3(0, 1.24, (W - 0.10) * sign_z)
		m.bar(sill_bar, Vector3(2.84, 0.018, 0.025), DARK)
		for end_x: float in [-2.95, 2.92]:
			var pin: Vector3 = Vector3(end_x, 1.24, 1.06 * sign_z)
			m.bar(pin, Vector3(0.10, 0.035, 0.08), BossView.INK_INK)
			m.bar(pin + Vector3.UP * 0.028, Vector3(0.065, 0.03, 0.055), GOLD)
	_cowl(m)
	# Sloping windscreen and cabin sides. The painted ring on the bonnet stays at mount height.
	var sill: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, 1.22, 0), 3.04, 1.15, 0.13)
	var lip: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, 1.38, 0), 2.93, 1.03, 0.13)
	var crown: PackedVector3Array = ThronePanels.ring(Vector3(-0.15, ROOF, 0), 2.89, 0.99, 0.13)
	m.glass = true
	m.band(sill, lip, KingCarStack.GLASS, true)
	m.glass = false
	m.band(lip, crown, DARK)
	m.lid(crown, BLACK, true)


## A stepped gold lip and the vertical slots above the sunburst grille.
static func _cowl(m: ThronePanels) -> void:
	m.bar(Vector3(3.095, 1.235, 0), Vector3(0.14, 0.02, 1.04), DARK)
	m.bar(Vector3(3.15, 1.255, 0), Vector3(0.045, 0.012, 1.02), GOLD)
	m.bar(Vector3(2.98, 1.245, 0), Vector3(0.13, 0.025, 0.55), BossView.INK_INK)
	for i: int in range(-4, 5):
		var pos: Vector3 = Vector3(2.99, 1.27, 0.113 * float(i))
		m.bar(pos, Vector3(0.115, 0.035, 0.028), GOLD if i % 2 == 0 else DARK)
	for side: float in [-1.0, 1.0]:
		var pos: Vector3 = Vector3(3.0, 1.245, 0.8 * side)
		m.bar(pos, Vector3(0.095, 0.035, 0.2), KingCarStack.SIDE)
		m.bar(pos + Vector3.UP * 0.035, Vector3(0.045, 0.02, 0.15), HI)


static func _bumper(m: ThronePanels, s: float) -> void:
	var mid: Vector3 = Vector3((L + 0.04) * s, 0.26, 0.0)
	m.bar(mid, Vector3(0.16, 0.15, 1.19), BossView.INK_INK)
	m.bar(mid + Vector3(0.03 * s, 0.03, 0), Vector3(0.14, 0.09, 1.15), GOLD)
	m.bar(mid + Vector3(0.04 * s, 0.16, 0), Vector3(0.10, 0.025, 1.10), DARK)
	m.bar(mid + Vector3(0.08 * s, 0.19, 0), Vector3(0.035, 0.015, 1.06), HI)
	for side: float in [-1.0, 1.0]:
		var lug: Vector3 = mid + Vector3(0.12 * s, 0.08, 0.62 * side)
		m.bar(lug, Vector3(0.13, 0.2, 0.10), BossView.INK_INK)
		m.bar(lug + Vector3.UP * 0.20, Vector3(0.10, 0.02, 0.06), GOLD)


## Recessed ivory discs with gilded bezels align with the painted headlights.
static func _headlamps(m: ThronePanels) -> void:
	for s: float in [-1.0, 1.0]:
		var start: Vector3 = Vector3(L + 0.01, 0.66, s * 0.88)
		for i: int in 16:
			var a: Vector3 = Vector3.UP.rotated(Vector3.RIGHT, TAU * float(i) / 16.0)
			var b: Vector3 = Vector3.UP.rotated(Vector3.RIGHT, TAU * float(i + 1) / 16.0)
			var gold: Vector3 = start + Vector3.RIGHT * 0.13
			var glass: Vector3 = gold + Vector3.RIGHT * 0.045
			m.enamel = BossView.INK_INK
			m.quad(start + a * 0.23, start + b * 0.23, gold + b * 0.22, gold + a * 0.22)
			m.enamel = GOLD
			m.quad(gold + a * 0.22, gold + b * 0.22, glass + b * 0.15, glass + a * 0.15)
			m.enamel = KingCarStack.LAMP
			m.triangle(glass + a * 0.15, glass + b * 0.15, glass + Vector3.RIGHT * 0.07)


## Raised rolled lip over a wheel, with a gilt ridge on each outer curve.
static func _guard(m: ThronePanels, x: float, s: float) -> void:
	for i: int in 12:
		var a: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, PI * float(i) / 12.0)
		var b: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, PI * float(i + 1) / 12.0)
		var p: Vector3 = Vector3(x, KingCarStack.TYRE_M.x, 1.53 * s)
		var q: Vector3 = Vector3(x, KingCarStack.TYRE_M.x, 1.08 * s)
		m.enamel = BossView.INK_INK
		m.triangle(q, q + a * 0.7, q + b * 0.7)
		m.quad(p + a * 0.51, p + b * 0.51, p + b * 0.64, p + a * 0.64)
		m.enamel = KingCarStack.SIDE
		m.quad(p + a * 0.64, p + b * 0.64, q + b * 0.7, q + a * 0.7)
		var pin: Vector3 = p.lerp(q, 0.24)
		m.enamel = DARK if i < 10 else GOLD
		m.quad(pin + a * 0.67, pin + b * 0.67, p + b * 0.65, p + a * 0.65)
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
			m.enamel = HI if i < 12 else GOLD
			m.quad(cap + a * 0.17, cap + b * 0.17, cap * 1.25 + b * 0.1, cap * 1.25 + a * 0.1)
			m.enamel = DARK
			m.triangle(cap * 1.25 + a * 0.1, cap * 1.25 + b * 0.1, cap * 1.35)
	return m.mesh()
