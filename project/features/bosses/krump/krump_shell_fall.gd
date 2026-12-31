class_name KrumpShellFall
extends RefCounted
## n45 shell-shadow (render only, `--shell-shadow-n45`): a shell of Krump's airstrike looks as big
## as what it hits. Before, a case the size of Rivet's arm came down on a flat shadow that showed a
## third to 60 % of the reach. Now the case is a bomb, its shadow is as deep as it is wide (the
## floor's scale is the same both ways), the air it pushes ahead drives grit out over the floor,
## each streak its own way and time, as far as the shell hits, and it throws the earth up that far.
## No ring, disc or edge marks the reach. Rivet is thrown away from it, not along Krump's aim.

const FLAG: String = "--shell-shadow-n45"
## The grit before the shell lands tells by an area: held off by the owner (31 December).
const GRIT_FLAG: String = "--shell-grit-n45"
## The case, as shares of its reach: 1.15 m across and 3.1 m long for the first shell.
const WIDE_K: float = 0.32
const LONG_K: float = 0.86
## From this share of the fall on the grit runs; one streak's run in ticks.
const GUST_AT: float = 0.35
const GUST_TICKS: float = 15.0
const GRITS: int = 30
const GRIT_FROM_K: float = 0.42
const GRIT_M: float = 1.2
const GRIT: Color = Color("#ddd3bf")
## The earth it throws up: its spikes, the ticks it takes to be out and to be gone. It is
## nearly out in its first picture: the hit's own freeze holds that one.
const SPIKES: int = 17
const OUT_TICKS: float = 3.0
const EARTH_TICKS: float = 22.0
const EARTH: Color = Color("#a89c86")
const IN_K: float = 0.55
## The shortest streak and spike, as a share of the reach (the longest is all of it).
const LEAST_K: float = 0.88

## Tests force it (-1 = read the launch flags).
static var forced: int = -1

var _fight: BossFight = null


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## A value in [0, 1) from a spot and an index: the same shell looks the same every frame.
static func odd(at: Vector2, i: int) -> float:
	return WeaponFxDebris.hash01(at.x * 1.37 + at.y * 0.71, i)


## How far streak `i` of a shell on `at` runs, as an offset (m), for a hit of `reach`.
static func grit(at: Vector2, i: int, reach: float) -> Vector2:
	var way: float = TAU * (float(i) + 0.8 * odd(at, i)) / float(GRITS)
	return Vector2.from_angle(way) * reach * lerpf(LEAST_K, 1.0, odd(at, i + 50))


## The thrown earth's outline (m, from the shell's middle) `age` ticks after it went off.
static func earth(at: Vector2, reach: float, age: float) -> PackedVector2Array:
	var k: float = clampf((age + 2.4) / OUT_TICKS, 0.0, 1.0)
	var out: float = 1.0 - (1.0 - k) * (1.0 - k)
	var pts: PackedVector2Array = []
	for i: int in SPIKES:
		var way: float = TAU * (float(i) + 0.5 * odd(at, i + 100)) / float(SPIKES)
		var tip: float = lerpf(LEAST_K, 1.0, odd(at, i + 140)) * out
		pts.append_array([Vector2.from_angle(way) * reach * tip])
		var dip: float = IN_K * lerpf(0.9, 1.25, odd(at, i + 180)) * out
		pts.append_array([Vector2.from_angle(way + PI / SPIKES) * reach * dip])
	return pts


## One shell `k` (0..1) of the way down onto `at` (px); `r` = what it hits (px).
func fall(ci: CanvasItem, at: Vector2, k: float, r: float, tick: int) -> void:
	var dark: Color = Color(KrumpDraw.INK, 0.12 + 0.4 * k)
	ci.draw_circle(at, r * KrumpTells.SHADOW_K * (0.3 + 0.7 * k), dark)
	if k > GUST_AT and LaunchArgs.on(GRIT_FLAG):
		_gust(ci, at, smoothstep(GUST_AT, 0.75, k), r, tick)
	_case(ci, at + Vector2(0.0, -KrumpTells.FALL_M * (1.0 - k) * KrumpDraw.PX), r)


## The earth thrown up, under the blast itself.
func throw(ci: CanvasItem, b: KrumpShellBurst.Burst, age: int) -> void:
	if age >= EARTH_TICKS:
		return
	var fade: float = 1.0 - smoothstep(0.45, 1.0, float(age) / EARTH_TICKS)
	var pts: PackedVector2Array = []
	for p: Vector2 in earth(b.at, b.reach, float(age)):
		pts.append_array([KrumpDraw.px(b.at + p)])
	ci.draw_colored_polygon(pts, Color(EARTH, fade))
	pts.append_array([pts[0]])
	ci.draw_polyline(pts, Color(KrumpDraw.INK, fade), 4.0)


## Once: hears what a shell does to Rivet.
func listen(f: BossFight, arena: CombatArena) -> void:
	if _fight != null or arena == null:
		return
	_fight = f
	if arena.damaged.connect(_struck) != OK:
		Log.error("krump", "Rivet's stagger does not hear the shells")


## A shell threw him: his body answers away from it (`hurt_dir` is read by views only).
func _struck(who: Fighter, _hp: float, _by: StringName, _at: Vector2, _k: float) -> void:
	if who.kind != Fighter.Kind.RIVET:
		return
	var from: Vector2 = shell_on(_fight, who)
	if from != Vector2.INF and from.distance_to(who.pos) > 0.01:
		who.hurt_dir = from.direction_to(who.pos)


## The middle of the shell that lands on `who` this tick (INF: none does).
static func shell_on(f: BossFight, who: Fighter) -> Vector2:
	var s: KrumpStrikes = (f.moves as KrumpMoves).strikes
	for at: Vector2 in s.burst if f.late_hit > 0.0 else [] as Array[Vector2]:
		if at.distance_to(who.pos) <= s.table.strike_radius_m + who.radius_m:
			return at
	var own: bool = f.attack != null and f.attack.id == KrumpMoves.AIRSTRIKE
	return f.origin if own and f.state == BossFight.State.ACTIVE and f.landed else Vector2.INF


func _gust(ci: CanvasItem, at: Vector2, hard: float, r: float, tick: int) -> void:
	var spot: Vector2 = at / KrumpDraw.PX
	for i: int in GRITS:
		var u: float = fposmod(float(tick) / GUST_TICKS + odd(spot, i + 20), 1.0)
		var run: Vector2 = grit(spot, i, r)
		var tip: float = lerpf(GRIT_FROM_K, 1.0, 1.0 - (1.0 - u) * (1.0 - u))
		var tail: float = maxf(tip - GRIT_M * KrumpDraw.PX / r * (1.0 - 0.6 * u), GRIT_FROM_K)
		var fade: float = hard * minf(u * 5.0, 1.0) * (1.0 - u * u * u)
		var wide: float = lerpf(4.0, 8.0, odd(spot, i + 80))
		ci.draw_line(at + run * tail, at + run * tip, Color(KrumpDraw.INK, 0.8 * fade), wide + 5.0)
		ci.draw_line(at + run * tail, at + run * tip, Color(GRIT, fade), wide)


## The bomb, nose down on `nose`: fins, an olive case with its dark side, a brass band.
func _case(ci: CanvasItem, nose: Vector2, r: float) -> void:
	var w: float = r * WIDE_K * 0.5
	var h: float = r * LONG_K
	var fin: PackedVector2Array = [
		nose + Vector2(-w * 0.5, -h * 0.74),
		nose + Vector2(-w * 1.35, -h),
		nose + Vector2(w * 1.35, -h),
		nose + Vector2(w * 0.5, -h * 0.74),
	]
	_ink(ci, fin, KrumpDraw.DOWN.darkened(0.35))
	var case: PackedVector2Array = [nose]
	for p: Vector2 in (
		[Vector2(0.62, 0.12), Vector2(1.0, 0.3), Vector2(1.0, 0.55)] as Array[Vector2]
	):
		case.append_array([nose + Vector2(w * p.x, -h * p.y)])
	case.append_array([nose + Vector2(w * 0.45, -h * 0.84), nose + Vector2(-w * 0.45, -h * 0.84)])
	for p: Vector2 in (
		[Vector2(1.0, 0.55), Vector2(1.0, 0.3), Vector2(0.62, 0.12)] as Array[Vector2]
	):
		case.append_array([nose + Vector2(-w * p.x, -h * p.y)])
	_ink(ci, case, KrumpDraw.OLIVE)
	var dark: PackedVector2Array = [nose, case[1], case[2], case[3], case[4]]
	dark.append_array([nose + Vector2(w * 0.1, -h * 0.84), nose + Vector2(w * 0.3, -h * 0.3)])
	ci.draw_colored_polygon(dark, KrumpDraw.DOWN)
	ci.draw_rect(Rect2(nose + Vector2(-w, -h * 0.42), Vector2(w * 2.0, h * 0.06)), KrumpDraw.BRASS)
	ci.draw_polyline(case + PackedVector2Array([nose]), KrumpDraw.INK, 4.0)


static func _ink(ci: CanvasItem, pts: PackedVector2Array, fill: Color) -> void:
	ci.draw_colored_polygon(pts, fill)
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), KrumpDraw.INK, 4.0)
