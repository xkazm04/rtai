class_name ServoTread
extends RefCounted
## Servo's legs and their contact with the floor on the rig's canvas (n37 grounding; render only):
## each planted foot sits on its own ink contact shadow, a stepping foot lifts off it and comes
## down in a puff of dust, a landing from the air kicks a wide one. The struts run from the hips
## (which ride with the upper body) to the feet ServoLegs holds on the floor.

const HIP_OUT_M: float = 0.6
const HIP_AHEAD_M: float = 0.5
const SHADOW_M: float = 0.46
const PUFF_TICKS: int = 14
const LAND_TICKS: int = 26
## In the air the feet hang this share of the body's extra height under it.
const HANG_K: float = 0.55


## `o` the drawn body centre on the ground (m), `up` the upper body's lift (canvas metres) and
## `up1` that of a standing body (ServoArt.stand), `fly` ServoHover.level.
static func draw(rig: ServoRig, legs: ServoLegs, o: Vector2, fwd: Vector2, tint: Color) -> void:
	var px: float = rig.px
	var side: Vector2 = fwd.orthogonal()
	_dust(rig, legs, px)
	var per_m: Vector2 = rig.up1 / ServoArt.STAND_M
	for i: int in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var foot: Vector2 = legs.pos[i]
		var h: float = legs.height(i)
		if legs.t[i] == ServoLegs.FLYING:
			h = (
				maxf((rig.up.length() - rig.up1.length()) * HANG_K, 0.0)
				/ maxf(per_m.length(), 0.001)
			)
		var k: float = 1.0 - 0.6 * clampf(h / ServoLegs.STEP_UP_M, 0.0, 1.0)
		if legs.t[i] != ServoLegs.FLYING:
			rig.draw_circle(
				foot * px, SHADOW_M * px * (0.6 + 0.4 * k), Color(Color.BLACK, 0.42 * k)
			)
		var hip: Vector2 = o + rig.up + side * s * HIP_OUT_M + fwd * HIP_AHEAD_M
		var toe: Vector2 = foot + per_m * h
		var knee: Vector2 = (hip + toe) * 0.5 + side * s * ServoRig.KNEE_OUT_M
		rig.strut(&"thigh", hip, knee, tint, ServoRig.LEG_W_K)
		rig.strut(&"shin", knee, toe, tint, ServoRig.LEG_W_K)


## The footfalls' dust: a small puff where a step came down, a wide ring where he landed.
static func _dust(rig: ServoRig, legs: ServoLegs, px: float) -> void:
	var dust: Color = PaletteTokens.shared().color(&"paper")
	for fall: Vector3 in legs.falls:
		var big: bool = fall.z < 0.0
		var life: int = LAND_TICKS if big else PUFF_TICKS
		var u: float = float(rig.fight.now() - int(absf(fall.z))) / float(life)
		if u < 0.0 or u >= 1.0:
			continue
		var at: Vector2 = Vector2(fall.x, fall.y)
		var r: float = (0.45 + 1.3 * u) if big else (0.3 + 0.45 * u)
		var n: int = 9 if big else 4
		for j: int in n:  # an uneven ring of blobs, each its own size and reach
			var odd: float = 0.75 + 0.5 * absf(sin(float(j) * 2.4 + fall.x * 3.0))
			var off: Vector2 = Vector2.from_angle(TAU * float(j) / float(n) + fall.x)
			var blob: float = (0.3 if big else 0.2) * odd * (1.0 - 0.5 * u) * px
			rig.draw_circle((at + off * r * odd) * px, blob, Color(dust, 0.6 * (1.0 - u)))
