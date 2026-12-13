class_name RivetBeatPose
extends RefCounted
## n39 rivet: what a RivetBeats beat looks like, as numbers (the curves; RivetBeatsDraw draws
## them). Every curve is a function of the beat, its age in ticks and its direction only.

## The collar's last ticks: it gutters twice and goes dark.
const DYING: PackedFloat32Array = [
	1.0, 1.0, 0.9, 0.0, 0.0, 0.0, 0.7, 0.7, 0.6, 0.0, 0.0, 0.0, 0.0, 0.4, 0.3
]
## A turned blow's contact point lies this far past his body's edge (m): at his crossed claws.
const CLASH_OUT_M: float = 0.8
const STRUCK_OUT_M: float = 0.15


## Where a blow or a round he turned met his guard, for every view that marks it (the star, the
## impact layer's flare, the sparks). The duel reports `at` on his body's edge, so a 1.7 m flare
## sat on his chest and hid the brace it answers (filmed under --n39=on); the clash is at arm's
## length. `at` unchanged with the flag off.
static func clash_at(r: Fighter, at: Vector2) -> Vector2:
	if not RivetBeats.on():
		return at
	var away: Vector2 = at - r.pos
	var dir: Vector2 = away.normalized() if away.length_squared() > 0.0001 else r.facing
	return r.pos + dir * (r.radius_m + CLASH_OUT_M)


## Where a blow that cost him hp struck him, for the impact layer's flare: on the side it came
## from (`along` is the way it travelled), so the body it throws the other way stays in sight
## (the flare sat on his chest and covered the whole reaction). His feet with the flag off.
static func struck_at(r: Fighter, along: Vector2) -> Vector2:
	return r.pos - along * (r.radius_m + STRUCK_OUT_M) if RivetBeats.on() else r.pos


## The lean about his planted boots (m at RivetLean.SNAP_REF of his height, screen axes).
static func push(f: RivetBeats) -> Vector2:
	var k: float = 0.0
	match f.beat:
		RivetBeats.Beat.BLOCK:
			k = -0.20 * out(f, 10) * f.weight
		RivetBeats.Beat.PARRY:
			k = -0.12 * out(f, 8)
		RivetBeats.Beat.PERFECT:
			k = 0.22 * smoothstep(0.0, 2.0, f.age + 1.0)
		RivetBeats.Beat.READY:
			k = 0.26 * ready(f)
		RivetBeats.Beat.WIND:
			k = -0.30 * smoothstep(0.0, 5.0, f.age + 1.0)
		RivetBeats.Beat.LUNGE:
			k = 0.42
		RivetBeats.Beat.IMPACT:
			k = (0.46 + (0.04 if f.age % 2 == 0 else -0.04) * hold(f)) * impact(f)
		RivetBeats.Beat.HURT:
			k = 0.40 * out(f, 14) * f.weight
	return f.dir * k


## The whole figure's slide off his sim position (m, screen axes).
static func slide(f: RivetBeats) -> Vector2:
	var k: float = 0.0
	match f.beat:
		RivetBeats.Beat.BLOCK:
			k = -0.10 * out(f, 8) * f.weight
		RivetBeats.Beat.PARRY:
			k = -0.05 * out(f, 8)
		RivetBeats.Beat.PERFECT:
			k = 0.06 * out(f, 7)
		RivetBeats.Beat.WIND:
			k = -0.12 * smoothstep(0.0, 5.0, f.age + 1.0)
		RivetBeats.Beat.LUNGE:
			k = 0.20
		RivetBeats.Beat.IMPACT:
			k = 0.20 * impact(f)
		RivetBeats.Beat.HURT:
			k = 0.12 * out(f, 10) * f.weight
	return f.dir * k


## His size about the boots: x = both axes (a pop), y = the height on top of it (a squash).
static func scale(f: RivetBeats) -> Vector2:
	var size: Vector2 = Vector2.ONE
	match f.beat:
		RivetBeats.Beat.BLOCK:
			size.y = 1.0 - 0.07 * out(f, 6) * f.weight
		RivetBeats.Beat.PARRY:
			size.x = 1.0 + 0.07 * out(f, 6)
		RivetBeats.Beat.PERFECT:
			size.x = 1.0 + 0.16 * out(f, 6)
		RivetBeats.Beat.READY:
			size.y = 1.0 - 0.05 * ready(f)
		RivetBeats.Beat.WIND:
			size.y = 1.0 - 0.12 * smoothstep(0.0, 5.0, f.age + 1.0)
		RivetBeats.Beat.LUNGE:
			size = Vector2(1.08, 1.04)
		RivetBeats.Beat.IMPACT:
			size.x = 1.0 + 0.14 * hold(f)
		RivetBeats.Beat.HURT:
			size.y = 1.0 - 0.10 * out(f, 6) * f.weight
		RivetBeats.Beat.DEATH:
			size = (
				Vector2(1.0 + 0.10 * out(f, 8), drop(f)) if not f.falls else Vector2(1.0, drop(f))
			)
		RivetBeats.Beat.TUCK:
			size.x = 1.0 - 0.14 * out(f, 5)
		RivetBeats.Beat.LAND:
			size = Vector2(1.0 + 0.06 * out(f, 6), 1.0 - 0.16 * out(f, 8))
	return size


## The collar's glow, 0..1 (vermilion: danger and his collar).
static func glow(f: RivetBeats) -> float:
	var lit: float = 0.0
	match f.beat:
		RivetBeats.Beat.PARRY:
			lit = 0.7 * out(f, 10)
		RivetBeats.Beat.PERFECT:
			lit = 1.0
		RivetBeats.Beat.READY:
			lit = ready(f) * (0.50 + 0.30 * sin(f.age * 0.55))
		RivetBeats.Beat.WIND:
			lit = 0.6
		RivetBeats.Beat.LUNGE:
			lit = 0.85
		RivetBeats.Beat.IMPACT:
			lit = out(f, 14)
		RivetBeats.Beat.DEATH:
			lit = DYING[f.age] if f.age < DYING.size() else 0.0
	return lit


## DEATH's height: he lands stretched, squashes flat, and settles (ticks 0..14).
static func drop(f: RivetBeats) -> float:
	if f.falls:  # the fall is drawn (RivetBeatRows): only the sprawl settles, when it appears
		var rows: float = RivetBeatRows.FALL_TICKS + RivetBeatRows.LAND_TICKS
		return 1.0 if f.age < rows else lerpf(0.88, 1.0, smoothstep(rows, rows + 8.0, float(f.age)))
	if f.age < 5:
		return lerpf(1.30, 0.86, f.age / 5.0)
	return lerpf(0.86, 1.0, smoothstep(5.0, 14.0, float(f.age)))


## 1 on a beat's first tick, eased to 0 at `ticks`.
static func out(f: RivetBeats, ticks: int) -> float:
	return 1.0 - smoothstep(0.0, float(ticks), float(f.age))


## READY's weight: in over 5 ticks, out over the last 10.
static func ready(f: RivetBeats) -> float:
	var left: float = RivetBeats.LENGTH[RivetBeats.Beat.READY] - f.age
	return smoothstep(0.0, 5.0, f.age + 1.0) * clampf(left / 10.0, 0.0, 1.0)


## 1 through the contact's hold inside IMPACT, 0 after it.
static func hold(f: RivetBeats) -> float:
	return 1.0 if f.age < RivetBeats.IMPACT_HOLD else 0.0


static func impact(f: RivetBeats) -> float:
	var from: float = RivetBeats.IMPACT_HOLD
	var to: float = RivetBeats.LENGTH[RivetBeats.Beat.IMPACT]
	return 1.0 - smoothstep(from, to, float(f.age))
