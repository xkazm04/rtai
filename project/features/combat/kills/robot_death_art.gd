class_name RobotDeathArt
extends RefCounted
## n35 deaths: the drawn bits every robot type death shares (sparks, smoke, oil, flames, thrown
## plates, dust), painted on `ci` inside its _draw at `ppm`. Colour law: no red on a machine; oil
## and soot are ink-dark, fire is amber, sparks are hot cream. Deterministic: every scatter comes
## from hash01(seed, i), never an RNG. Ages are 60 Hz ticks, sizes metres.

const INK: Color = Color("#17131B")
const CREAM: Color = Color("#F2E8D5")
const AMBER: Color = Color("#edab42")
const SPARK: Color = Color("#fff1c4")
const OIL: Color = Color("#1b1a20")
const SOOT: Color = Color("#2b2624")
const SMOKE: Color = Color("#5d5a58")
const STEEL: Color = Color("#545c67")
const PALE_SMOKE: Color = Color("#9a9590")
const EDGE: Color = Color("#b5afa1")
## Gravity for thrown parts (m/s^2) and the ticks a spark lives.
const G: float = 14.0
const SPARK_LIFE: int = 10
const PLATE: PackedVector2Array = [
	Vector2(-0.5, -0.3), Vector2(0.3, -0.45), Vector2(0.55, 0.1), Vector2(-0.2, 0.42)
]

var ci: CanvasItem
var ppm: float = 32.0
var salt: int = 0
## n36 routes2 W2: 0 = soot smoke, 1 = pale grey (smoke).
var pale: float = 0.0


static func on(p_ci: CanvasItem, p_ppm: float, p_salt: int) -> RobotDeathArt:
	var a: RobotDeathArt = RobotDeathArt.new()
	a.ci = p_ci
	a.ppm = p_ppm
	a.salt = p_salt
	return a


## A stable pseudo-random share in [0, 1) for (`s`, `i`).
static func hash01(s: int, i: int) -> float:
	var h: int = (s * 73856093) ^ ((i + 1) * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float(posmod(h ^ (h >> 16), 10007)) / 10007.0


## A thrown part's ground offset (x, y metres) and height (z metres) `t` s after leaving `z0` m up
## with ground speed `v` (m/s) and climb `up` (m/s): an exponential drag on the ground, a parabola
## until it lands, then still on the ground.
static func ballistic(t: float, v: Vector2, up: float, drag: float, z0: float = 0.0) -> Vector3:
	var air: float = minf(t, land_time(up, z0))
	var z: float = maxf(z0 + up * air - 0.5 * G * air * air, 0.0)
	var k: float = maxf(drag, 0.01)
	var g: Vector2 = v * (1.0 - exp(-k * t)) / k
	return Vector3(g.x, g.y, z)


## Seconds until a part leaving `z0` m up with climb `up` (m/s) lands.
static func land_time(up: float, z0: float) -> float:
	return (up + sqrt(maxf(up * up + 2.0 * G * z0, 0.0))) / G


## The screen point (px) of a thrown part at ground point `foot` (px) and `p` (ballistic, m):
## the ground plane squashed by the tilt (half), height straight up.
static func at_px(foot: Vector2, p: Vector3, px_m: float) -> Vector2:
	return foot + Vector2(p.x, p.y * 0.5 - p.z) * px_m


func rnd(i: int) -> float:
	return hash01(salt, i)


## A burst of `n` sparks from `at` (px) into a cone of `cone` rad about `aim` (unit), `age` ticks
## after it left; each spark a cream streak with an amber tail, gone after SPARK_LIFE.
func sparks(at: Vector2, aim: Vector2, age: int, n: int, cone: float = 1.2) -> void:
	if age < 0 or age >= SPARK_LIFE:
		return
	var u: float = float(age) / SPARK_LIFE
	var w: float = maxf(1.5, 0.06 * ppm)
	for i: int in n:
		var d: Vector2 = aim.rotated((rnd(i) - 0.5) * cone)
		var reach: float = (0.35 + 0.55 * rnd(i + 40)) * ppm
		var head: Vector2 = at + d * reach * sqrt(u) + Vector2(0.0, 0.25 * ppm * u * u)
		var tail: Vector2 = head - d * reach * 0.3 * (1.0 - u)
		ci.draw_line(tail, head, Color(AMBER, 1.0 - u), w, true)
		ci.draw_line(tail.lerp(head, 0.5), head, Color(SPARK, 1.0 - u * 0.6), w * 0.6, true)


## `n` smoke puffs rising from `at`, each living `life` ticks, staggered; dark under, paler on top.
## `pale` (n36 routes2 W2: the overload's burnt wiring) lifts both tones so it reads on dark paving.
func smoke(at: Vector2, age: int, n: int, size_m: float = 0.16, life: int = 48) -> void:
	var under: Color = SOOT.lerp(PALE_SMOKE, pale)
	var top: Color = SMOKE.lerp(PALE_SMOKE.lightened(0.15), pale)
	for i: int in n:
		if age < roundi(rnd(i) * life * 0.5):
			continue
		var a: float = fmod(float(age) + rnd(i) * life, float(life)) / float(life)
		var p: Vector2 = at + Vector2((rnd(i + 9) - 0.5) * 0.3 + a * 0.25, -a * 1.2) * ppm
		var r: float = (size_m + a * size_m * 1.4) * ppm
		ci.draw_circle(p, r, Color(under, 0.6 * (1.0 - a)))
		ci.draw_circle(p + Vector2(-0.2, -0.25) * r, r * 0.6, Color(top, 0.5 * (1.0 - a)))


## Oil thrown from `z0_m` up over ground point `foot` (px) along `aim`: `n` ink drops on short
## arcs, lying as wider dots once landed.
func oil(foot: Vector2, z0_m: float, aim: Vector2, age: int, n: int) -> void:
	if age < 0:
		return
	var t: float = float(age) / 60.0
	for i: int in n:
		var d: Vector2 = aim.rotated((rnd(i) - 0.5) * 1.4)
		var v: Vector2 = d * (1.0 + 1.8 * rnd(i + 17))
		var p: Vector3 = ballistic(t, v, 0.6 + 1.6 * rnd(i + 33), 3.0, z0_m)
		var r: float = (0.035 + 0.03 * rnd(i + 51)) * ppm
		ci.draw_circle(at_px(foot, p, ppm), r * (1.6 if p.z <= 0.0 else 1.0), OIL)


## The oil pool under a wreck: an ink ellipse growing to `r_m` over 60 ticks.
func pool(at: Vector2, age: int, r_m: float) -> void:
	var g: float = smoothstep(0.0, 60.0, float(age))
	if g <= 0.0:
		return
	ci.draw_set_transform(at, 0.0, Vector2(1.0, 0.55))
	ci.draw_circle(Vector2.ZERO, r_m * g * ppm, Color(OIL, 0.85))
	ci.draw_circle(Vector2(0.4, -0.3) * r_m * ppm * g, r_m * 0.45 * g * ppm, Color(OIL, 0.9))
	ci.draw_set_transform(Vector2.ZERO)


## A torn steel plate (`size_m` across) at `at`, turned `rot`.
func plate(at: Vector2, rot: float, size_m: float) -> void:
	ci.draw_set_transform(at, rot, Vector2.ONE * size_m * ppm)
	ci.draw_colored_polygon(PLATE, STEEL)
	var rim: PackedVector2Array = PLATE.duplicate()
	@warning_ignore("return_value_discarded")
	rim.append(PLATE[0])
	ci.draw_polyline(rim, INK, 0.1, true)
	ci.draw_line(PLATE[0] * 0.7, PLATE[1] * 0.7, EDGE, 0.08, true)
	ci.draw_set_transform(Vector2.ZERO)


## A ring of grey dust puffs spreading from `at` for 24 ticks (a heavy body landing).
func dust(at: Vector2, age: int, r_m: float) -> void:
	if age < 0 or age >= 24:
		return
	var u: float = float(age) / 24.0
	for i: int in 9:
		var d: Vector2 = Vector2.RIGHT.rotated(TAU * i / 9.0)
		var p: Vector2 = at + Vector2(d.x, d.y * 0.5) * r_m * (0.4 + 0.8 * u) * ppm
		ci.draw_circle(p, (0.1 + 0.1 * u) * ppm, Color(SMOKE, 0.55 * (1.0 - u)))


## Amber flame tongues licking up from `at` (`h_m` tall at full `power`): rounded, swaying
## teardrops with cream cores, over a dark ink rim so they read on the steel.
func flames(at: Vector2, age: int, h_m: float, power: float, span_m: float = 0.5) -> void:
	if power <= 0.0:
		return
	for i: int in 4:
		var flick: float = 0.7 + 0.3 * sin(float(age) * 0.45 + i * 2.1)
		var base: Vector2 = at + Vector2((rnd(i) - 0.5) * span_m, 0.0) * ppm
		var tall: float = h_m * power * flick * (0.6 + 0.4 * rnd(i + 7)) * ppm
		var w: float = 0.26 * ppm * power * (0.8 + 0.4 * rnd(i + 11))
		var sway: float = sin(float(age) * 0.3 + i) * 0.25 * w
		ci.draw_colored_polygon(tongue(base, w * 1.25, tall * 1.08, sway), Color(INK, 0.5))
		ci.draw_colored_polygon(tongue(base, w, tall, sway), Color(AMBER, 0.9))
		ci.draw_colored_polygon(tongue(base, w * 0.5, tall * 0.5, sway * 0.5), Color(SPARK, 0.9))


## A teardrop: round base `w` wide at `base`, tip `tall` up, swayed sideways.
static func tongue(base: Vector2, w: float, tall: float, sway: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in 9:
		var a: float = PI * k / 8.0
		@warning_ignore("return_value_discarded")
		pts.append(base + Vector2(cos(a) * w, sin(a) * w * 0.6))
	@warning_ignore("return_value_discarded")
	pts.append(base + Vector2(-w * 0.6 + sway * 0.5, -tall * 0.45))
	@warning_ignore("return_value_discarded")
	pts.append(base + Vector2(sway, -tall))
	@warning_ignore("return_value_discarded")
	pts.append(base + Vector2(w * 0.6 + sway * 0.5, -tall * 0.45))
	return pts


## A flash: a hot cream disc in an amber ring, `r_m` across, fading over `ticks`.
func flash(at: Vector2, age: int, ticks: int, r_m: float) -> void:
	if age < 0 or age >= ticks:
		return
	var u: float = float(age) / float(ticks)
	ci.draw_circle(at, r_m * (0.6 + 0.6 * u) * ppm, Color(AMBER, 0.7 * (1.0 - u)))
	ci.draw_circle(at, r_m * 0.55 * (1.0 - u) * ppm, Color(SPARK, 1.0 - u))
