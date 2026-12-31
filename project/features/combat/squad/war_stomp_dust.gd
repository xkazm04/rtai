class_name WarStompDust
extends Node2D
## n45 war-stomp (render only, `--war-stomp-n45`): what the war machine's foot does to the ground.
## While the foot is held up its weight shakes loose stones about the standing leg; as it lands
## dust rolls out and stones fly as far as the blow hits (`EnemyWeapon.splash_radius_m`), and the
## slab stays cracked for a while. It lies under the bodies, so nobody it hits is hidden. The
## stomp's rocket burst, soot, rubble and flash are not drawn (`FightAreas.stomps`). The cannon's
## shell throws the same dust and stones, under the game's own blast.

const INK: Color = BossView.INK_INK
const DUST: Color = Color("#cdbfa5")
const DUST_DARK: Color = Color("#a89c86")
const STONE: Color = Color("#a39a9c")
## The rolls that run out to the edge, and those that fill the ground behind them.
const PUFFS: int = 13
const INNER: int = 9
## The stomp's reach (m), which these numbers were made for.
const STOMP_M: float = 3.5
const LOBES: float = 5.0
const EDGE: float = 3.0
const STONES: int = 18
const CRACKS: int = 11
## The shortest puff and stone, as a share of the reach (the longest is all of it).
const LEAST_K: float = 0.86
## The dust's run: most of it is out in its first picture, which the hit's own freeze holds.
const RUN: float = 7.0
const HEAD_START: float = 5.0
const DUST_TICKS: float = 34.0
const FLY: float = 20.0
const HOP_M: float = 1.0
## Stones and cracks are gone before it can stomp again (its cooldown is 72 ticks).
const KEEP: int = 72
const FADE: float = 30.0
const SHAKE_M: float = 0.16


class Blow:
	extends RefCounted
	var at: Vector2
	var reach: float
	var tick: int
	var shell: bool


var arena: CombatArena
var _blows: Array[Blow] = []


## Does nothing with the switch off.
static func attach(parent: Node, fight: CombatArena) -> void:
	if not WarStomp.on():
		return
	var dust: WarStompDust = WarStompDust.new()
	dust.arena = fight
	dust.z_as_relative = false
	dust.z_index = RenderLayers.z(&"actors") - 1 + RigDepthSort.ground_dz()
	if fight.squad_ai.rockets.burst.connect(dust._on_burst) != OK:
		Log.error("war_stomp", "the ground does not hear the stomp")
	parent.add_child(dust)


## A value in [0, 1) from a spot and an index: the same blow looks the same every frame.
static func odd(at: Vector2, i: int) -> float:
	return WeaponFxDebris.hash01(at.x * 1.37 + at.y * 0.71, i)


## How far thing `i` of `count` goes from the foot, as an offset (m), for a hit of `reach`.
static func run(at: Vector2, i: int, count: int, reach: float) -> Vector2:
	var way: float = TAU * (float(i) + 0.75 * odd(at, i)) / float(count)
	return Vector2.from_angle(way) * reach * lerpf(LEAST_K, 1.0, odd(at, i + 50))


## `count` things were made for the stomp's reach; a wider blow has more of them.
static func many(count: int, reach: float) -> int:
	return roundi(float(count) * maxf(reach / STOMP_M, 1.0))


## Share of its way the dust has come `age` ticks after the blow.
static func out(age: float) -> float:
	var k: float = clampf((age + HEAD_START) / (RUN + HEAD_START), 0.0, 1.0)
	return 1.0 - (1.0 - k) * (1.0 - k)


func _on_burst(at: Vector2, reach: float, shot: Shot) -> void:
	var shell: bool = WarShell.is_shell(shot)
	if shot.weapon != WarStomp.ID and not shell:
		return
	var b: Blow = Blow.new()
	b.at = at
	b.reach = reach
	b.tick = arena.tick
	b.shell = shell
	_blows.append(b)
	if shell:  # its blast stays the game's own
		return
	PlayerShock.areas_of(arena).stomps.append(Vector3(at.x, at.y, reach))


func _process(_delta: float) -> void:
	_blows = _blows.filter(func(b: Blow) -> bool: return arena.tick - b.tick < KEEP)
	queue_redraw()


func _draw() -> void:
	WarShell.shadows(self, arena)
	for b: Blow in _blows:
		var age: float = float(arena.tick - b.tick)
		if not b.shell:
			_cracks(b, 1.0 - smoothstep(KEEP - FADE, KEEP, age))
		if age < DUST_TICKS:
			_dust(b, age)
		_stones(b, age)
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if h.alive() and WarStomp.stomps(mind) and mind.agent.state == EnemyAgent.State.WINDUP:
			_shaken(h.pos, mind.walker.attack.splash_radius_m, mind.agent)


## Stones hop where they lie, harder the longer the foot is up.
func _shaken(at: Vector2, reach: float, e: EnemyAgent) -> void:
	var t: float = 1.0 - float(e.timer) / float(e.arch.alt_telegraph_ticks)
	var hard: float = smoothstep(WarStomp.LOAD, 1.0, t)
	for i: int in STONES:
		var spot: Vector2 = at + run(at, i, STONES, reach) * sqrt(lerpf(0.06, 1.0, odd(at, i + 90)))
		var beat: float = absf(sin(float(e.timer) * 0.42 + TAU * odd(at, i + 20)))
		var up: float = SHAKE_M * hard * beat * 2.0
		_stone(Vector3(spot.x, spot.y, up), 0.55 * minf(t * 8.0, 1.0), i, at, 0.0)


func _stones(b: Blow, age: float) -> void:
	var k: float = clampf((age + 2.0) / FLY, 0.0, 1.0)
	var far: float = 1.0 - (1.0 - k) * (1.0 - k)
	var fade: float = 1.0 - smoothstep(KEEP - FADE, KEEP, age)
	for i: int in many(STONES, b.reach):
		var hop: float = 4.0 * k * (1.0 - k) * HOP_M * lerpf(0.5, 1.0, odd(b.at, i + 30))
		var way: Vector2 = run(b.at, i, many(STONES, b.reach), b.reach)
		way *= 1.0 if i % 3 == 0 else sqrt(lerpf(0.12, 0.9, odd(b.at, i + 90)))
		var spot: Vector2 = b.at + way * far
		_stone(Vector3(spot.x, spot.y, hop), fade, i, b.at, k * 5.0)


## One chip of the slab over the floor spot (x, y), z metres up, turned by `turn`; `size` fades it
## by shrinking.
func _stone(place: Vector3, size: float, i: int, seed_at: Vector2, turn: float) -> void:
	if size <= 0.02:
		return
	var r: float = lerpf(0.13, 0.3, pow(odd(seed_at, i + 110), 2.0)) * size
	var spot: Vector2 = Vector2(place.x, place.y)
	if place.z > 0.03:
		draw_circle(_px(spot), r * 0.8 * BossView.INK_PX_PER_M, Color(INK, 0.3))
	var pts: PackedVector2Array = []
	for c: int in 5:
		var way: float = TAU * float(c) / 5.0 + turn + float(i)
		var arm: float = r * lerpf(0.7, 1.2, odd(seed_at, i * 7 + c + 130))
		pts.append_array([_px(spot + Vector2(0.0, -place.z) + Vector2.from_angle(way) * arm)])
	_ink(pts, STONE, 2.5)


## Thin jagged cracks from the sole, the longest half as long as the reach.
func _cracks(b: Blow, fade: float) -> void:
	for i: int in CRACKS:
		var way: Vector2 = run(b.at, i, CRACKS, b.reach) * lerpf(0.2, 0.5, odd(b.at, i + 170))
		var side: Vector2 = way.orthogonal() * 0.16
		var pts: PackedVector2Array = []
		for s: int in 5:
			var off: float = (odd(b.at, i * 5 + s + 190) - 0.5) * 2.0 * minf(float(s), 1.0)
			pts.append_array([_px(b.at + way * (0.12 + 0.22 * float(s)) + side * off)])
		for s: int in 4:
			var wide: float = 5.0 - 1.1 * float(s)
			draw_line(pts[s], pts[s + 1], Color(INK, 0.8 * fade), wide)


## Rolls of dust, each its own way and size. The outer ones stand with their front at the end of
## their run; the inner ones fill the ground behind, so it is a cloud and no wreath.
func _dust(b: Blow, age: float) -> void:
	var thin: float = smoothstep(0.25, 1.0, age / DUST_TICKS)
	var fade: float = 1.0 - thin * thin
	var rolls: Array[PackedVector2Array] = []
	var lows: Array[PackedVector2Array] = []
	for i: int in many(PUFFS, b.reach) + many(INNER, b.reach):
		var roll: Vector3 = roll_at(b.at, i, b.reach, age)
		var mid: Vector2 = Vector2(roll.x, roll.y)
		var front: Vector2 = b.at.direction_to(mid) * roll.z
		rolls.append(_roll(mid, front, i, b.at))
		var low: Vector2 = mid + Vector2(0.05, 0.25) * roll.z
		lows.append(_roll(low, front * 0.55, i + 3, b.at))
	for roll: PackedVector2Array in rolls:  # all the ink first: one cloud, one outline
		draw_polyline(roll + PackedVector2Array([roll[0]]), Color(INK, fade), EDGE * 2.0, true)
	for roll: PackedVector2Array in rolls:
		draw_colored_polygon(roll, Color(DUST, fade))
	for low: PackedVector2Array in lows:
		draw_colored_polygon(low, Color(DUST_DARK, fade * 0.45))


## Roll `i` of a blow on `at`, `age` ticks after it: its middle (x, y) and how big it is (m).
static func roll_at(at: Vector2, i: int, reach: float, age: float) -> Vector3:
	var outer: int = many(PUFFS, reach)
	var fills: bool = i >= outer
	var way: Vector2 = run(at, i, many(INNER, reach) if fills else outer, reach)
	way *= lerpf(0.4, 0.72, odd(at, i + 250)) if fills else 1.0
	if reach > STOMP_M and fills:  # the shell's own blast covers the middle
		way *= 1.25
	var thin: float = smoothstep(0.25, 1.0, age / DUST_TICKS)
	var r: float = lerpf(0.5, 0.9, odd(at, i + 210)) * (1.0 - 0.7 * thin)
	var mid: Vector2 = (
		at
		+ (
			way.normalized()
			* maxf(way.length() * out(age + (2.0 if reach > STOMP_M else 0.0)) - r, 0.01)
		)
	)
	return Vector3(mid.x, mid.y, r)


## A lobed roll about `mid`, half `front` long the way it runs and three quarters as deep.
func _roll(mid: Vector2, front: Vector2, i: int, seed_at: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	var turn: float = TAU * odd(seed_at, i + 270)
	for l: int in 30:
		var way: float = TAU * float(l) / 30.0
		var arm: float = 0.78 + 0.22 * absf(sin(way * LOBES * 0.5 + turn))
		var off: Vector2 = front * cos(way) + front.orthogonal() * 0.8 * sin(way)
		pts.append_array([_px(mid + off * arm)])
	return pts


func _ink(pts: PackedVector2Array, fill: Color, wide: float) -> void:
	draw_colored_polygon(pts, fill)
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(INK, fill.a), maxf(wide, 1.0), true)


static func _px(at_m: Vector2) -> Vector2:
	return BossView.ink_px(at_m)
