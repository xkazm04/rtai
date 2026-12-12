class_name ServoGlint
extends RefCounted
## n38 gap 1 (render only): with the floor zones hidden a dive drone tells its own dive. Its spark
## swells while it hovers, and once its strike point locks a short vermilion sight-beam leaves its
## nose along the dive line, on the drone and never painted on the floor.

## The sight-beam's length (m) and its width at 32 px/m.
const BEAM_M: float = 1.4
const BEAM_W: float = 3.0


static func draw(c: CanvasItem, s: ServoSwarm, d: ServoDrone, px: float, verm: Color) -> void:
	if d.state != ServoDrone.State.HOVER and d.state != ServoDrone.State.DIVE:
		return
	var p: Vector2 = d.pos * px
	var lock: bool = ServoDive.locked(s, d)
	c.draw_circle(p, px * (0.16 if lock else 0.1), Color(verm, 0.9))
	if lock:
		var to: Vector2 = (d.strike - d.pos).limit_length(BEAM_M)
		c.draw_line(p, p + to * px, Color(verm, 0.95), BEAM_W * px / 32.0)
