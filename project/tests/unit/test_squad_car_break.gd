extends GutTest

const CAR: Rect2 = Rect2(-2.3, -0.95, 4.6, 1.9)
const FRONT: Vector2 = Vector2(0, -9)

var arena: CombatArena
var pit: EnemyPit
var cars: SquadCars
var map: GuardRouteMap


func before_each() -> void:
	LaunchArgs.parse(["--n40=on", "--squad-n41=on"])
	arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(3).stream(&"combat"))
	arena.walls = ArenaWalls.new()
	arena.walls.boxes = [CAR]
	arena.walls.kinds = ["cover_low"]
	map = GuardRouteMap.new(Rect2(-20, -14, 40, 28), [CAR], null, 0.4)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	pit = arena.squad_ai.pit
	pit.rivet_pos = FRONT
	cars = pit.tactics.n40.cars
	cars.note(arena, pit)


func after_each() -> void:
	LaunchArgs.parse()


func _cop(x: float, y: float = 1.7) -> SquadMind:
	var at: Vector2 = Vector2(x, y)
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	var e: EnemyAgent = mind.agent
	e.pos = at
	pit.agents.append(e)
	pit.tick += posmod(-e.id - pit.tick, SquadCars.LOOK_TICKS)
	var velocity: Vector2 = cars.order(mind, pit, map)
	assert_true(velocity.is_finite())
	assert_true(cars.held.has(e.id))
	return mind


func _lift() -> void:
	arena.walls.boxes.clear()
	arena.walls.kinds.clear()
	pit.tick += 1
	cars.note(arena, pit)


func test_two_held_spots_split_when_taken_and_expire() -> void:
	var a: SquadMind = _cop(-1.3)
	var b: SquadMind = _cop(1.3)
	assert_eq(cars.scatter.braced.size(), 2)
	_lift()
	assert_true(cars.held.is_empty())
	assert_true(cars.scatter.braced.is_empty())
	assert_eq(cars.scatter.losses, 2)
	assert_lt(cars.order(a, pit, map).x, 0.0)
	assert_gt(cars.order(b, pit, map).x, 0.0)
	assert_eq(cars.scatter.sent, 2)
	assert_true(cars.scatter.reactions[a.agent.id].paired)
	assert_true(cars.scatter.reactions[b.agent.id].paired)
	assert_ne(a.agent.goal, b.agent.goal)
	assert_true(a.plan_pending)
	pit.tick += SquadCarBreak.RUN_TICKS
	cars.note(arena, pit)
	assert_true(cars.scatter.exits.is_empty())
	assert_eq(cars.order(a, pit, map), Vector2.INF)


func test_replacing_a_box_in_place_drops_the_old_claim() -> void:
	var a: SquadMind = _cop(-1.3)
	arena.walls.boxes[0] = Rect2(Vector2(15, 2), CAR.size)
	cars.note(arena, pit)
	assert_false(cars.held.has(a.agent.id))
	assert_eq(cars.scatter.losses, 1)


func test_en_route_loses_path_without_a_stumble() -> void:
	var a: SquadMind = _cop(-1.3, 5)
	_lift()
	assert_true(cars.held.is_empty())
	assert_true(a.plan_pending)
	assert_eq(cars.scatter.losses, 0)
	assert_eq(cars.order(a, pit, map), Vector2.INF)


func test_no_legal_exit_releases_the_order() -> void:
	var a: SquadMind = _cop(-1.3)
	_lift()
	pit.bounds = Rect2(-2, 1, 1, 1)
	assert_eq(cars.order(a, pit, map), Vector2.INF)
	assert_true(cars.scatter.exits.is_empty())
	assert_eq(cars.scatter.blocked, 1)
	assert_true(cars.scatter.reactions.has(a.agent.id))
	assert_false(cars.scatter.reactions[a.agent.id].paired)
	pit.tick += SquadCarBreak.CATCH_TICKS
	cars.note(arena, pit)
	assert_true(cars.scatter.reactions.is_empty())


func test_a_wreck_stays_solid_and_loses_the_post() -> void:
	var car: VehicleBody = VehicleBody.new(1, null, Vector2.ZERO, Vector2.RIGHT)
	var fleet: VehicleService = VehicleService.new()
	fleet.cars = [car]
	arena.set_meta(SquadCarBoxes.STREET, fleet)
	cars.note(arena, pit)
	var a: SquadMind = _cop(1.3)
	car.state = VehicleBody.State.WRECK
	cars.note(arena, pit)
	assert_false(cars.held.has(a.agent.id))
	assert_true(cars.boxes.is_empty())
	assert_true(arena.walls.boxes.has(CAR))
	assert_eq(cars.scatter.losses, 1)


func test_off_keeps_the_old_behavior() -> void:
	LaunchArgs.parse(["--n40=on"])
	cars = SquadCars.new()
	assert_null(cars.scatter)
	cars.note(arena, pit)
	var a: SquadMind = _cop(1.3)
	_lift()
	assert_eq(cars.order(a, pit, map), Vector2.INF)
	assert_false(cars.held.has(a.agent.id))


func test_order_keeps_speed_health_and_attack_clock() -> void:
	var a: SquadMind = _cop(-1.3)
	var e: EnemyAgent = a.agent
	e.cooldown = 7
	e.token = true
	var hp: float = e.hp
	var speed: float = e.arch.speed_mps
	var until: int = a.stun_until
	_lift()
	var desired: Vector2 = cars.order(a, pit, map)
	assert_true(desired.is_finite())
	assert_lte(desired.length(), speed + 0.0001)
	assert_eq(e.arch.speed_mps, speed)
	assert_eq(e.cooldown, 7)
	assert_true(e.token)
	assert_eq(e.hp, hp)
	assert_eq(a.stun_until, until)


func test_neighbor_on_exit_prompts_a_diagonal_step() -> void:
	var a: SquadMind = _cop(1.3)
	var near: Vector2 = a.agent.pos + Vector2.RIGHT * SquadCarBreak.STEP_M
	pit.agents.append(EnemyAgent.make(98, a.agent.arch, near))
	_lift()
	var desired: Vector2 = cars.order(a, pit, map)
	assert_true(desired.is_finite())
	assert_gt(desired.y, 0.0)
	assert_gte(a.agent.goal.distance_to(near), SquadCarBreak.FREE_M)


func test_seized_car_drops_the_claim_even_before_the_wall_is_removed() -> void:
	var a: SquadMind = _cop(-1.3)
	var car: VehicleBody = VehicleBody.new(1, null, Vector2.ZERO, Vector2.RIGHT)
	var fleet: VehicleService = VehicleService.new()
	fleet.cars = [car]
	arena.set_meta(SquadCarBoxes.STREET, fleet)
	car.soul_hijacked = true
	cars.note(arena, pit)
	assert_true(cars.boxes.is_empty())
	assert_false(cars.held.has(a.agent.id))
	assert_true(cars.scatter.exits.has(a.agent.id))
	assert_true(cars.order(a, pit, map).is_finite())


func test_dead_or_removed_members_never_exit() -> void:
	var a: SquadMind = _cop(1.3)
	pit.agents.clear()
	_lift()
	assert_false(cars.held.has(a.agent.id))
	assert_eq(cars.scatter.losses, 0)


func test_north_south_car_uses_its_long_side_and_releases_to_opposite_ends() -> void:
	var box: Rect2 = SquadCarBoxes.of(Vector2.ZERO, Vector2.UP)
	arena.walls.boxes = [box]
	map = GuardRouteMap.new(Rect2(-20, -14, 40, 28), [box], null, 0.4)
	arena.guard_map = map
	pit.rivet_pos = Vector2.RIGHT * 9.0
	cars.note(arena, pit)
	var a: SquadMind = _cop(-1.65, -1.3)
	var b: SquadMind = _cop(-1.65, 1.3)
	assert_eq(cars.scatter.braced.size(), 2)
	assert_lt(cars.held[a.agent.id].x, box.position.x)
	assert_lt(cars.held[b.agent.id].x, box.position.x)
	assert_almost_eq(cars.held[a.agent.id].y, -SquadCars.END_M, 0.00001)
	assert_almost_eq(cars.held[b.agent.id].y, SquadCars.END_M, 0.00001)
	_lift()
	assert_lt(cars.order(a, pit, map).y, 0.0)
	assert_gt(cars.order(b, pit, map).y, 0.0)
	assert_true(cars.scatter.reactions[a.agent.id].paired)
