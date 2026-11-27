class_name FoeSigCharge
extends FoeSig
## The thug takes a route around blocked sight and charges straight in when Rivet is visible.


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	e.state = mind.motion
	if not e.sees:
		return mind.walk_to(pit.rivet_pos, map)
	if mind.destination().is_finite():
		mind.forget_route()
	if not e.token and e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m:
		return Vector2.ZERO
	return e.pos.direction_to(pit.rivet_pos) * e.arch.speed_mps


func separation(push: Vector2, toward: Vector2) -> Vector2:
	return push.slide(toward.normalized()) if toward != Vector2.ZERO else Vector2.ZERO
