class_name ServoKneel
extends RefCounted
## Servo broken (--stance, BossFight.State.DOWN): the same collapse as his defeat (ServoFall's
## curves), played back as he gets up, with current arcing over the shut-down rack. No grey, no
## spill, no smoke: he is down, not done. Render only.

const ARCS: int = 5
const REACH_M: float = 3.4
const RING_M: float = 4.6
const EASE_TICKS: float = 7.0
const TOPPLE_RAD: float = 0.5
const OFF: Color = Color(0.55, 0.55, 0.62)


## Where on ServoFall's curves he is, or -1 while he stands.
static func ticks(f: BossFight) -> int:
	if f.state != BossFight.State.DOWN:
		return -1
	return mini(f.t, maxi(f.down_ticks - f.t, 0))


## How far he has gone over, 0 standing .. 1 down.
static func depth(f: BossFight) -> float:
	return 1.0 - exp(-float(maxi(ticks(f), 0)) / EASE_TICKS)


## The facing he is drawn with: he topples round his own feet.
static func topple(f: BossFight, fwd: Vector2) -> Vector2:
	return fwd.rotated(TOPPLE_RAD * depth(f))


## His lights are out: a dark body among lit ones. A hit still flashes him.
static func tint(f: BossFight, lit: Color) -> Color:
	return lit.lerp(OFF, depth(f)) if lit == Color.WHITE else lit


## Round him on the floor: a ring that closes as he recovers (the time left to hit him), and the
## current jumping off his rack past his outline, where it shows.
static func call_out(c: CanvasItem, f: BossFight, px: float) -> void:
	if f.state != BossFight.State.DOWN:
		return
	var o: Vector2 = f.body.pos
	var left: float = 1.0 - float(f.t) / float(maxi(f.down_ticks, 1))
	var r: float = lerpf(f.body.radius_m, RING_M, left) * px
	c.draw_arc(o * px, r, 0.0, TAU, 48, Ink.INK, 10.0, true)
	c.draw_arc(o * px, r, 0.0, TAU, 48, Ink.CREAM, 5.0, true)
	var beat: int = int(float(f.t) / 4.0)
	for i: int in ARCS:
		var a: float = float((beat * 5 + i * 11) % 17) / 17.0 * TAU
		var from: Vector2 = o + Vector2.from_angle(a) * REACH_M * 0.5
		var to: Vector2 = o + Vector2.from_angle(a + 0.35) * REACH_M
		var kink: Vector2 = (to - from).orthogonal() * (0.25 if i % 2 == 0 else -0.25)
		var line: PackedVector2Array = [from * px, ((from + to) * 0.5 + kink) * px, to * px]
		c.draw_polyline(line, Ink.INK, 9.0)
		c.draw_polyline(line, Ink.AMBER, 5.0)
