class_name RoamStage
extends ArenaStage
## Night n40 roam (--roam-fight): the free-roam city's Rivet on foot as the arena's player Rivet
## (the gauntlet's empty ArenaStage: StagePilot's walk, sprint, roll, claw, guard and parry, the
## CombatArena with the stance book under the n39 night). The city follows him (`follow`: its
## bubble, its body, what police pursue); the free-roam car service seats him (key 1): seated, the
## pilot rests, his body rides the car, and his drawn rig hides (ArenaCarSeat.SEATED). The fight
## with the police on foot is RoamPocket's (a hook stepped after the stage); the street's rounds
## that reach him are RoamRounds'. Destroyed, he goes down for the death beat and wakes at `home`
## with the heat cleared: a lost fight.

const FIGHTER_WEAPON: StringName = &""

## The free-roam cars (VehicleService of the World); null = he never sits in one.
var service: VehicleService = null
## The fight pocket (also in `hooks`).
var pocket: RoamPocket = RoamPocket.new()
## The street police's rounds that reach him (also in `hooks`).
var rounds: RoamRounds = RoamRounds.new()
## Where he wakes after a lost fight (his free-roam start).
var home: Vector2 = Vector2.ZERO
## This tick's sim cars near him (RoamCars): solid to him and to the pocket's officers.
var sim_cars: Array[Vector4] = []
## n43 hunt: those of them that drive, and those that stand.
var driving_cars: Array[Vector4] = []
var standing_cars: Array[Vector4] = []
## n45 (--chase-clean-n45): the service's cars that stand near him (his own, a cruiser whose crew is
## out, a wreck) are solid on foot, as a kerb car is; empty with the switch off.
var left_cars: Array[VehicleBody] = []
var _solid_left: bool = LaunchArgs.on("--chase-clean-n45")


## Binds the stage to `city` (Rivet where the city stands him now), seated by `p_service`. The
## caller builds it as the gauntlet does (an empty ArenaPlan, no stations, the guard brain: the
## pocket installs its own squad map).
func bind(city: CitySystem, p_service: VehicleService) -> RoamStage:
	plan.rivet_start = city.target
	service = p_service
	home = city.target
	follow = city
	cells = StageCells.shipped()
	cells.borrow(
		func(key: Vector2i) -> CityChunk:
			return city.residency.chunk_at(key) if city.residency != null else null
	)
	hooks.append(pocket)
	hooks.append(rounds)
	return self


func setup(ctx: WorldContext) -> void:
	super.setup(ctx)
	@warning_ignore("return_value_discarded")
	RoamCombat.install(self, ctx, pocket.holds_repair)  # no repair while the police are on him
	arena.rivet.weapon = FIGHTER_WEAPON  # the gauntlet's start: claws, no gun drawn
	pocket.setup(self, ctx)
	rounds.setup(self, ctx)


func step(p_tick: int, tick_input: TickInput) -> void:
	var seat: VehicleBody = service.driving if service != null else null
	arena.rivet.set_meta(ArenaCarSeat.SEATED, seat != null)
	if seat == null:
		follow.steer_by_input = false
		_see_cars(follow.sim.snapshot())
		if _solid_left and service != null:
			left_cars = RoamCars.left(service, arena.rivet.pos)
		if pilot != null and CarKnock.drops_throw(follow.body):  # n45
			pilot.throw.wound = -1
		super.step(p_tick, tick_input)
		return
	tick = p_tick
	arena.rivet.pos = seat.pos
	arena.rivet.exposed = false
	if pilot != null:
		pilot.stop()
	arena.step(p_tick)
	for hook: ArenaHook in hooks:
		hook.step(self, p_tick)
	intent.clear()


func _see_cars(snap: PackedFloat64Array) -> void:
	var at: Vector2 = arena.rivet.pos
	sim_cars = RoamCars.near(snap, at)
	if arena.settle != null:  # n43 hunt
		var rest: float = RoamCars.REST_MPS
		driving_cars = RoamCars.near(snap, at, RoamCars.NEAR_M, Vector2(rest, INF))
		standing_cars = RoamCars.near(snap, at, RoamCars.NEAR_M, Vector2(0.0, rest))


## The arena's walls and the city's cells, and the sim's cars round him (then the cells again, so a
## car never pushes a body into a building).
func _collide(p: Vector2) -> Vector2:
	var r: float = arena.tuning.rivet["radius_m"]
	var free: Vector2 = super._collide(p)
	var out: Vector2 = RoamCars.push_out(sim_cars, free, r)
	if arena.settle != null:  # n43 hunt: a car stops him, it never carries him
		out = RoamCars.block(sim_cars, arena.rivet.pos, free, r)
		# One that came to rest over him: he steps out by its side.
		out = out.move_toward(RoamCars.aside(standing_cars, out, r), BodySettle.CREEP_M)
	if not left_cars.is_empty():
		out = RoamCars.past(left_cars, arena.rivet.pos, out, r)
	return cells.push_out(out, r) if cells != null else out


func _collide_hostiles() -> void:
	super._collide_hostiles()
	for h: Fighter in arena.hostiles:
		if h.alive():
			if arena.settle != null:  # n43 hunt
				var out: Vector2 = RoamCars.push_out(standing_cars, h.pos, h.radius_m)
				out = RoamCars.aside(driving_cars, out, h.radius_m)
				h.pos = h.pos.move_toward(out, BodySettle.EASE_M)
			else:
				h.pos = RoamCars.push_out(sim_cars, h.pos, h.radius_m)
			if not left_cars.is_empty():
				var free: Vector2 = ArenaCars.push_out(left_cars, h.pos, h.radius_m)
				h.pos = h.pos.move_toward(free, BodySettle.EASE_M)
			h.pos = cells.push_out(h.pos, h.radius_m) if cells != null else h.pos


## Rivet destroyed in the street: the pocket lets its police go, and after the death beat he wakes
## at home at full hp with the heat cleared (the city's body and focus moved with him).
func _respawn() -> void:
	if death_beat.holding(arena.rivet.alive()) or arena.rivet.alive():
		return
	deaths += 1
	arena.rivet.hp = arena.rivet.max_hp
	arena.rivet.pos = home
	pocket.rivet_down(self)
	follow.focus = home
	follow.target = home
	if follow.body != null:
		follow.body.pos = home
		CarKnock.stand(follow.body)
	if pilot != null:
		pilot.stop()
	Log.info("roam", "Rivet destroyed: wakes at %s (deaths %d, tick %d)" % [home, deaths, tick])
