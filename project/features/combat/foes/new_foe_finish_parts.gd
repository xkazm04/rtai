class_name NewFoeFinishParts
extends RefCounted
## n40 foes: the part each kind's finisher kill throws (NewFoeFinishFx.paint_over): code-drawn
## steel and ink, like the winch's cable and the snapper's tongs in life. No blood (machines), no
## fire colour (nothing burns), nothing teal or vermilion.

const INK: Color = Color("#17171a")
const STEEL: Color = Color("#8f9197")
const BONE: Color = Color("#efe6d0")
const SPRING_TICKS: int = 22
const CABLE_OUT: int = 10
const CANISTER_ROLL: int = 30


static func paint(fx: NewFoeFinishFx, a: int) -> void:
	if a < 0:
		return
	match fx.archetype:
		NewFoes.POUNCER:
			_springs(fx, a)
		NewFoes.WINCH:
			_cable(fx, a)
		NewFoes.LOBBER:
			_cook_off(fx, a)
		NewFoes.SNAPPER:
			_tongs(fx, a)


static func height(fx: NewFoeFinishFx) -> float:
	return NewFoeCard.HEIGHT_M.get(fx.archetype, 2.0) * fx.ppm


## The blow's direction on screen (the camera halves depth).
static func screen_dir(fx: NewFoeFinishFx) -> Vector2:
	return Vector2(fx.dir.x, fx.dir.y * 0.5).normalized()


## The pouncer: both hock springs burst out of the legs, tumble through the air and lie.
static func _springs(fx: NewFoeFinishFx, a: int) -> void:
	var k: float = RobotDeathFx.span(a, 0, SPRING_TICKS)
	var d: Vector2 = screen_dir(fx)
	var hip: float = 0.35 * height(fx)
	for sgn: float in [-1.0, 1.0]:
		var out: Vector2 = d.rotated(sgn * 1.1)
		var ground: Vector2 = fx.rest() + out * 2.6 * fx.ppm * RobotDeathFx.ease_out(k)
		var z: float = sin(PI * k) * 0.9 * fx.ppm + hip * (1.0 - k)
		var spin: float = sgn * float(mini(a, SPRING_TICKS)) * 0.45
		coil(fx.over, ground - Vector2(0.0, z), spin, 0.34 * fx.ppm)


## A coil spring seen side on, centred on `at`, its axis turned `rad`, `length` px long.
static func coil(ci: CanvasItem, at: Vector2, rad: float, length: float) -> void:
	var axis: Vector2 = Vector2.RIGHT.rotated(rad)
	var side: Vector2 = axis.orthogonal() * length * 0.22
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 15:
		var t: float = float(i) / 14.0 - 0.5
		@warning_ignore("return_value_discarded")
		pts.append(at + axis * t * length + (side if i % 2 == 0 else -side))
	ci.draw_polyline(pts, INK, 5.0)
	ci.draw_polyline(pts, STEEL, 2.2)


## The winch: the cable whips out of the drum along the blow, then drops slack on the street with
## its hook at the end.
static func _cable(fx: NewFoeFinishFx, a: int) -> void:
	var d: Vector2 = screen_dir(fx)
	var arm: float = 0.5 * height(fx)
	var drop: float = RobotDeathFx.span(a, CABLE_OUT - 2, CABLE_OUT + 14)
	var reach: float = 2.6 * fx.ppm * RobotDeathFx.ease_out(RobotDeathFx.span(a, 0, CABLE_OUT))
	var from: Vector2 = fx.rest() - Vector2(0.0, arm * (1.0 - drop))
	var line: PackedVector2Array = PackedVector2Array()
	for i: int in 13:
		var t: float = float(i) / 12.0
		var wave: float = sin(t * PI * 3.0 - float(a) * 0.9) * 0.28 * fx.ppm * (1.0 - drop) * t
		var sag: float = sin(PI * t) * 0.12 * fx.ppm * drop
		@warning_ignore("return_value_discarded")
		line.append(from + d * reach * t + d.orthogonal() * wave + Vector2(0.0, sag))
	fx.over.draw_polyline(line, INK, 6.0)
	fx.over.draw_polyline(line, STEEL, 2.6)
	var tip: Vector2 = line[line.size() - 1]
	for spread: float in [-0.9, 0.0, 0.9]:
		var prong: Vector2 = tip + d.rotated(spread * 0.7) * 12.0
		fx.over.draw_line(tip, prong, INK, 6.0)
		fx.over.draw_line(tip, prong, STEEL, 2.6)


## The lobber: the canister in its scoop cooks off in a cream flash and a soot puff, and the
## basket's canisters roll out over the street.
static func _cook_off(fx: NewFoeFinishFx, a: int) -> void:
	var at: Vector2 = fx.rest() - Vector2(0.0, 0.6 * height(fx))
	var k: float = RobotDeathFx.ease_out(RobotDeathFx.span(a, 0, 14))
	var soot: float = 1.0 - RobotDeathFx.span(a, 4, 60)
	if soot > 0.0:
		var r: float = lerpf(0.35, 0.95, RobotDeathFx.span(a, 0, 40)) * fx.ppm
		fx.over.draw_circle(at, r, Color(RobotDeathArt.SOOT, 0.4 * soot))
	if a < 14:
		var flash: float = 1.0 - k
		fx.over.draw_circle(
			at, lerpf(0.2, 0.7, k) * fx.ppm, Color(RobotDeathArt.CREAM, 0.85 * flash)
		)
		fx.over.draw_arc(
			at, lerpf(0.3, 1.2, k) * fx.ppm, 0.0, TAU, 28, Color(INK, flash), 3.0, true
		)
	var d: Vector2 = screen_dir(fx)
	var roll: float = RobotDeathFx.ease_out(RobotDeathFx.span(a, 0, CANISTER_ROLL))
	for turn: float in [-1.3, 0.35, 1.6]:
		var ground: Vector2 = fx.rest() + d.rotated(turn) * (0.6 + 1.3 * roll) * fx.ppm
		var hop: float = sin(PI * RobotDeathFx.span(a, 0, 12)) * 0.45 * fx.ppm
		var c: Vector2 = ground - Vector2(0.0, hop + 0.12 * fx.ppm)
		var r: float = 0.15 * fx.ppm
		fx.over.draw_circle(c, r + 2.0, INK)
		fx.over.draw_circle(c, r, RobotDeathArt.CREAM)
		fx.over.draw_line(c - Vector2(r, 0.0), c + Vector2(r, 0.0), INK, 2.5)


## The snapper: its jaw claps shut in a bone-white burst, and the tongs shoot out along the blow
## and collapse flat on the street.
static func _tongs(fx: NewFoeFinishFx, a: int) -> void:
	var d: Vector2 = screen_dir(fx)
	var h: float = height(fx)
	if a < 10:
		var head: Vector2 = fx.rest() + d * 0.5 * fx.ppm - Vector2(0.0, 0.85 * h)
		var k: float = RobotDeathFx.span(a, 0, 10)
		for i: int in 7:
			var ray: Vector2 = Vector2.RIGHT.rotated(TAU * i / 7.0 + 0.3)
			var p0: Vector2 = head + ray * (0.15 + 0.3 * k) * fx.ppm
			fx.over.draw_line(p0, p0 + ray * 0.25 * fx.ppm, Color(BONE, 1.0 - k), 3.0)
	var drop: float = RobotDeathFx.span(a, 6, 20)
	var out: float = RobotDeathFx.ease_out(RobotDeathFx.span(a, 0, 8))
	var length: float = lerpf(1.9, 1.2, drop) * out * fx.ppm
	var from: Vector2 = fx.rest() - Vector2(0.0, 0.45 * h * (1.0 - drop))
	var to: Vector2 = from + d * length
	lattice(fx.over, from, to, lerpf(5.0, 9.0, drop))


## Lazy tongs from `from` to `to`, `half_w` px either side of the line, the clamp shut at `to`.
static func lattice(ci: CanvasItem, from: Vector2, to: Vector2, half_w: float) -> void:
	var span: Vector2 = to - from
	if span.length() < 2.0:
		return
	var side: Vector2 = span.normalized().orthogonal() * half_w
	var a: PackedVector2Array = PackedVector2Array()
	var b: PackedVector2Array = PackedVector2Array()
	for i: int in 7:
		var at: Vector2 = from + span * (float(i) / 6.0)
		@warning_ignore("return_value_discarded")
		a.append(at + (side if i % 2 == 0 else -side))
		@warning_ignore("return_value_discarded")
		b.append(at - (side if i % 2 == 0 else -side))
	for strut: PackedVector2Array in [a, b]:
		ci.draw_polyline(strut, INK, 5.0)
		ci.draw_polyline(strut, STEEL, 2.0)
	ci.draw_circle(to, 6.0, INK)
	ci.draw_circle(to, 3.5, BONE)
