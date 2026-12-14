class_name DentCarBomb
extends RefCounted
## n39 ghosts, round 2: Dent's one-press drop on a street that has cars. A live car his ram
## lane touches (its centre within reach_m of the lane: the lane's half-width and the car's own)
## goes up as his car bomb on the ram tick: the dent block's own blast (blast_radius_m,
## blast_damage, weapon dent_blast) at the car, on hostiles only: never Rivet, never a boss.
## The car is a wreck. Parked cars are where a squad takes cover, so the men behind it are the
## ones it takes: aim the lane ALONG a car, not at a man. One car per ram (the nearest to the
## lane). Nothing on a stage without cars (the gauntlet parks them under --street-cars),
## nothing with the lane's flag off. ghost_n39.json dent_car.

## Cars blown and the kills their blasts made (a run's count).
var blasts: int = 0
var kills: int = 0
## View only: the last blown car's spot (m), the blast's radius (m) and its tick.
var last_at: Vector2 = Vector2.ZERO
var last_m: float = 0.0
var last_tick: int = -1


## The live car the lane from `from` to `to` would set off (null = none in reach).
static func pick(cars: Array[VehicleBody], from: Vector2, to: Vector2, reach: float) -> VehicleBody:
	var best: VehicleBody = null
	var best_d: float = reach
	for car: VehicleBody in cars:
		if car.state == VehicleBody.State.WRECK:
			continue
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(car.pos, from, to)
		var d: float = near.distance_to(car.pos)
		if d < best_d or (d <= best_d and best == null):
			best = car
			best_d = d
	return best


## After Dent's ram landed (TonnageDump._land): returns the kills the blown car made.
func run(ghost: GhostDeploy, dent: DentStage) -> int:
	var dump: TonnageDump = ghost.dump
	var flung: VehicleBody = dump.fling.land()  # n40: the curb car Dent threw to the spot
	if flung != null and flung.state == VehicleBody.State.WRECK:
		return 0  # shot to a wreck in the air: it has blown already, no second blast
	if (not dump.dread.enabled and flung == null) or ghost.form != DentStage.GHOST or dent == null:
		return 0
	if dump.stage_now.vehicles == null:
		return 0
	var reach: float = dump.dread.tuning.car_reach_m
	var car: VehicleBody = flung
	if car == null:
		car = pick(dump.stage_now.cars(), ghost.origin, ghost.spot, reach)
	if car == null:
		return 0
	var arena: CombatArena = dump.stage_now.arena
	var r: float = dent.num(&"blast_radius_m")
	var before: int = arena.kills
	for h: Fighter in arena.hostiles:
		var to: Vector2 = h.pos - car.pos
		if not h.alive() or not h.exposed or to.length() > r + h.radius_m:
			continue
		if ghost.strike.is_boss(dump.stage_now, h):
			continue  # a soul's new strikes never touch a boss
		var dir: Vector2 = to.normalized() if to.length() > 0.01 else ghost.facing
		arena.hit_dir = dir
		arena.hit_at = h.pos
		arena.damage(h, dent.num(&"blast_damage"), arena.rivet.id, &"dent_blast")
	var rules: VehicleDamage = dump.stage_now.vehicles.rules
	car.hp_lost = maxf(car.hp_lost, rules.hp)
	car.state = rules.state_for(car.hp_lost, car.soul_hijacked)
	car.vel = Vector2.ZERO
	last_at = car.pos
	last_m = r
	last_tick = dump.stage_now.tick
	blasts += 1
	kills += arena.kills - before
	return arena.kills - before
