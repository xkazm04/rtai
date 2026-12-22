class_name FoeSigCharge
extends FoeSig
## The thug takes a route around blocked sight and charges straight in when Rivet is visible.

const RING_BAND_M: float = 0.5
const RING_OFFSET_M: float = 0.3
const RING_SPEED: float = 0.6


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	e.state = mind.motion
	if not e.sees or SquadSight.walled(e, pit, map):  # n43: round the car, not at it
		return mind.walk_to(SquadSight.where(e, pit), map)  # n39: the last seen spot
	if mind.destination().is_finite():
		mind.forget_route()
	if pit.tactics != null and pit.tactics.parry.wary(e, pit):  # n39: out of the guard's arc
		return pit.tactics.strafe(e, pit, e.arch.attack_m + RING_OFFSET_M)
	if not e.token and e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + RING_BAND_M:
		if pit.tactics != null and pit.tactics.slots.slotted(e.id):  # n39: wait at its own slot
			return pit.tactics.strafe(e, pit, e.arch.attack_m + RING_OFFSET_M)
		return _circle(e, pit.rivet_pos)
	return e.pos.direction_to(pit.rivet_pos) * e.arch.speed_mps


## Token-less: orbit Rivet at the claw ring so the thug is in place when the token comes.
func _circle(e: EnemyAgent, rivet: Vector2) -> Vector2:
	var radial: Vector2 = e.pos - rivet
	var dist: float = radial.length()
	if dist < 0.001:
		return Vector2.ZERO
	var out: Vector2 = radial / dist
	var side: float = 1.0 if e.id % 2 == 0 else -1.0
	var tangent: Vector2 = out.orthogonal() * side
	var ring: float = e.arch.attack_m + RING_OFFSET_M
	var fix: float = clampf(ring - dist, -1.0, 0.0)
	return (tangent * RING_SPEED + out * fix * RING_SPEED) * e.arch.speed_mps


func separation(push: Vector2, toward: Vector2) -> Vector2:
	return push.slide(toward.normalized()) if toward != Vector2.ZERO else Vector2.ZERO
