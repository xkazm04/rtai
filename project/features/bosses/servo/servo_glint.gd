class_name ServoGlint
extends RefCounted
## n38 gap 1 (render only): with the floor zones hidden the bodies tell where things land. A dive
## drone's spark swells while it hovers, and once its strike point locks a short vermilion
## sight-beam leaves its nose along the dive line. n38 c13: a carrying drone's release latch
## blinks vermilion through its last DROP_TICKS over the drop point (it falls straight down under
## the drone), and a hop or vault is aimed by his visor: a thin scan line from him to where he
## comes down, firming as the crouch runs, the swarm call's own beam.

## The sight-beam's length (m) and its width at 32 px/m.
const BEAM_M: float = 1.4
const BEAM_W: float = 3.0
const DROP_TICKS: int = 24
const DROP_STEADY: int = 8
## The latch light's radius (m): 0.14 was a speck at 32 px/m.
const LATCH_M: float = 0.24
const LEAPS: Array[StringName] = [&"rotor_hop", &"bay_hop", &"rotor_vault"]


static func draw(c: CanvasItem, s: ServoSwarm, d: ServoDrone, px: float, verm: Color) -> void:
	if not d.dive:
		_latch(c, s, d, px, verm)
		return
	if d.state != ServoDrone.State.HOVER and d.state != ServoDrone.State.DIVE:
		return
	var p: Vector2 = d.pos * px
	var lock: bool = ServoDive.locked(s, d)
	c.draw_circle(p, px * (0.16 if lock else 0.1), Color(verm, 0.9))
	if lock:
		var to: Vector2 = (d.strike - d.pos).limit_length(BEAM_M)
		c.draw_line(p, p + to * px, Color(verm, 0.95), BEAM_W * px / 32.0)


## A carrying drone about to let go: its latch blinks, then holds, over the drop point.
static func _latch(c: CanvasItem, s: ServoSwarm, d: ServoDrone, px: float, verm: Color) -> void:
	if latch_on(s, d):
		c.draw_circle(d.pos * px, px * LATCH_M, Color(verm, 0.95))


## The latch light is lit this tick: the last DROP_TICKS of a carrying hover, blinking, then
## steady for the last DROP_STEADY.
static func latch_on(s: ServoSwarm, d: ServoDrone) -> bool:
	var left: int = s.tuning.hover_ticks - d.timer
	if not d.carrying() or d.state != ServoDrone.State.HOVER or left > DROP_TICKS:
		return false
	return left <= DROP_STEADY or posmod(left, 8) >= 4


## His landing told by his visor (a hop, the bay hop, the vault): a scan line to where he lands.
static func leap(c: CanvasItem, f: BossFight, mark: Vector2, px: float, verm: Color) -> void:
	var at: Vector2 = leap_at(f, mark)
	if not at.is_finite():
		return
	var k: float = clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)
	var col: Color = Color(verm, 0.45 + 0.5 * k)
	c.draw_line(f.body.pos * px, at * px, col, (1.0 + (BEAM_W - 1.0) * k) * px / 32.0)


## Where `f`'s leap comes down, or Vector2.INF: no leap told, or the vault not placed yet.
static func leap_at(f: BossFight, mark: Vector2) -> Vector2:
	if f.attack == null or f.state != BossFight.State.WINDUP or not LEAPS.has(f.attack.id):
		return Vector2.INF
	var at: Vector2 = mark if f.attack.id == &"bay_hop" else f.origin
	return at if at.distance_to(f.body.pos) >= 0.5 else Vector2.INF
