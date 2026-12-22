class_name HoldMarks
extends Node2D
## n43 claw: the hit marks of a finisher that takes hold, drawn on the street UNDER the bodies. The
## ring, stars and sparks of the grab used to cover the claw and the man in it, the one picture the
## finisher is about. Same marks, same ticks; only the layer differs, and only for marks born while
## he holds, near him. The two mark layers (StanceMarks, ImpactFx) hand theirs over with takes().

const KEY: StringName = &"hold_marks"
const NEAR_M: float = 4.5

var _hold: ClawHold
var _stars: Array[StanceMarks.Burst] = []
var _clashes: Array[ClashBurst] = []


## Opens the layer for this hold (one node an arena, beside Rivet's rig).
static func open(hold: ClawHold, rig: CutRig) -> void:
	var m: HoldMarks = _of(hold.arena)
	if m == null:
		m = HoldMarks.new()
		ClashArt.under_bodies(m)
		rig.add_sibling(m)
		hold.arena.set_meta(KEY, m)
	m._hold = hold


## True when `burst` (either layer's) belongs under the bodies; from then on it is drawn here.
static func takes(arena: CombatArena, burst: RefCounted) -> bool:
	var m: HoldMarks = _of(arena)
	return m != null and m._take(burst)


## The clashes that stay in front of the bodies: all of them unless a man is held.
static func front(arena: CombatArena, all: Array[ClashBurst]) -> Array[ClashBurst]:
	if _of(arena) == null:
		return all
	return all.filter(func(b: ClashBurst) -> bool: return not takes(arena, b))


## True for a mark at `at` (m) born on `tick` while he holds a man there (the claw's three rakes,
## ClawMarks, are left out: they mark a spot the man has already left).
static func covers(arena: CombatArena, tick: int, at: Vector2) -> bool:
	var m: HoldMarks = _of(arena)
	return m != null and m._born_in_hold(tick, at)


## How far a stance mark has run, 0..1 (StanceMarks' own clock).
static func share(b: StanceMarks.Burst, now: int) -> float:
	return (now - b.tick) / float(StanceMarks.RING_TICKS if b.wave else StanceMarks.BURST_TICKS)


static func _of(arena: CombatArena) -> HoldMarks:
	if not arena.has_meta(KEY):
		return null
	var held: Variant = arena.get_meta(KEY)
	return held if is_instance_valid(held) else null


func _take(burst: RefCounted) -> bool:
	if burst is StanceMarks.Burst:
		var star: StanceMarks.Burst = burst
		if not _born_in_hold(star.tick, star.at):
			return false
		_stars.append(star)
		return true
	var clash: ClashBurst = burst
	if _clashes.has(clash):
		return true
	if not _born_in_hold(clash.tick, clash.at):
		return false
	_clashes.append(clash)
	return true


func _born_in_hold(tick: int, at: Vector2) -> bool:
	var age: int = tick - _hold.at_tick
	if age < 0 or (_hold.released >= 0 and age >= _hold.released):
		return false
	return at.distance_to(_hold.arena.rivet.pos) < NEAR_M


func _process(_delta: float) -> void:
	var now: int = _hold.arena.tick
	_stars = _stars.filter(func(b: StanceMarks.Burst) -> bool: return share(b, now) < 1.0)
	_clashes = _clashes.filter(func(b: ClashBurst) -> bool: return not b.done(now - b.tick))
	queue_redraw()


func _draw() -> void:
	var now: int = _hold.arena.tick
	for b: StanceMarks.Burst in _stars:
		_star(b, share(b, now))
	for c: ClashBurst in _clashes:
		ClashArt.draw(self, c, SimConst.PX_PER_M, now)


## StanceMarks' own ring and star, in street pixels at the same width on screen.
func _star(b: StanceMarks.Burst, t: float) -> void:
	var thin: float = 1.0 / maxf(get_global_transform_with_canvas().get_scale().x, 0.1)
	var grow: float = 1.0 - pow(1.0 - t, 3.0) if b.wave else 0.6 + 0.4 * t
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 33:
		var r: float = b.size_m * grow * (1.0 if b.wave or i % 4 == 0 else 0.35)
		if b.wave or i % 2 == 0:
			@warning_ignore("return_value_discarded")
			pts.append((b.at + Vector2.from_angle(TAU * i / 32.0) * r) * SimConst.PX_PER_M)
	var wide: float = 6.0 * (1.0 - t) + 1.0 if b.wave else 4.0
	draw_polyline(pts, Color(ClashArt.ink, 1.0 - t), (wide + 3.0) * thin, true)
	draw_polyline(pts, Color(ClashArt.cream, 1.0 - t * t), wide * thin, true)
