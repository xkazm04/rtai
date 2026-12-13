class_name DentFuse
extends RefCounted
## n39 ghosts, round 2: Dent's overload as a decision. With the lane's flag on a seized car
## ploughs through bodies without blowing (an armed car goes off on a wall, on the melee
## command or when the fuse is full), and the blast grows with the fuse: min_k of the table's
## blast radius on the tick it arms, max_k at full heat (ghost_n39.json dent_fuse). Blow it
## early and small where the knot stands, or steer on through more of them for the big one
## and risk the wall. The damage is the table's, untouched. Flag off: the base's fixed blast
## on the first contact.

var enabled: bool = SoulsN39.on()
var tuning: SoulsN39 = SoulsN39.shipped()
## The last blast's radius (m; 0 = none yet).
var blast_m: float = 0.0
## Bodies an armed car went through without blowing (telemetry).
var ploughed: int = 0


## 0..1 through the armed part of the fuse (0 until it arms).
func grown(dent: DentStage) -> float:
	var arm: float = dent.num(&"arm_k")
	if arm >= 1.0:
		return 1.0
	return clampf(inverse_lerp(arm, 1.0, dent.heat), 0.0, 1.0)


## The radius (m) a blast of the seized car would have on this tick.
func radius_m(dent: DentStage) -> float:
	var base: float = dent.num(&"blast_radius_m")
	if not enabled:
		return base
	return base * lerpf(tuning.fuse_min_k, tuning.fuse_max_k, grown(dent))


## The radius to draw: the live fuse while a car is held, else the last blast's.
func shown_m(dent: DentStage) -> float:
	if dent.car != null or blast_m <= 0.0:
		return radius_m(dent)
	return blast_m


## True when this tick's contact sets an armed car off (`body` = it struck somebody).
func sets_off(dent: DentStage, body: bool, wall: bool) -> bool:
	if not enabled:
		return body or wall
	if body and dent.heat >= dent.num(&"arm_k"):
		ploughed += 1
	return wall


## View only: how the held car bucks on tick `tick` (x, y = a sideways shudder in metres, z = a
## wobble of its heading in radians); nothing with the flag off, no car, or reduced motion.
func buck(dent: DentStage, tick: int, calm: bool) -> Vector3:
	if not enabled or dent.car == null or calm:
		return Vector3.ZERO
	var heat: float = clampf(dent.heat, 0.0, 1.0)
	var side: Vector2 = dent.car.head.orthogonal() * sin(tick * 1.9) * lerpf(0.01, 0.07, heat)
	var wobble: float = sin(tick * (0.7 + heat)) * deg_to_rad(lerpf(0.6, 5.0, heat))
	return Vector3(side.x, side.y, wobble)


## The blast goes off: its radius (m), remembered for the views.
func blow(dent: DentStage) -> float:
	blast_m = radius_m(dent)
	return blast_m
