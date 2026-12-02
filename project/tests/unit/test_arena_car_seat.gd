extends GutTest
## ArenaCarSeat (w07 VC-07): with the seat on, the stage's Rivet is the cars' player: in reach he
## gets in (hidden from rounds), the car carries him, meets the stage walls, is no obstacle to
## him, and he gets out at the door exposed again; hits on his car reach him from D2 on; a car
## that blows with him inside throws him out into the blast. Off: nobody can get in.

var _bus: EventBus
var _arena: CombatArena
var _svc: VehicleService
var _cars: ArenaCars


func before_each() -> void:
	_bus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_arena = CombatArena.new(CombatTuning.shipped(), _bus, RngRegistry.new(3).stream(&"combat"))
	_arena.walls = ArenaWalls.new()
	_arena.walls.boxes.append(Rect2(Vector2(30, -5), Vector2(2, 10)))
	_arena.walls.kinds.append("wall_high")
	_arena.rivet.hp = 100.0
	_svc = VehicleService.new()
	_svc.setup(World.build_context(_bus, data, 1))
	_cars = ArenaCars.new()
	_cars.service = _svc
	_svc.world = _cars


func after_each() -> void:
	ArenaCarSeat.mode = &""


func _seat() -> void:
	ArenaCarSeat.mode = &"on"
	_cars.seat = ArenaCarSeat.make(_arena, null)


func test_off_nobody_gets_in() -> void:
	@warning_ignore("return_value_discarded")
	_svc.spawn_parked(&"sedan", Vector2(2, 0), Vector2.RIGHT)
	_arena.rivet.pos = Vector2.ZERO
	assert_null(ArenaCarSeat.make(_arena, null), "no flag in the test run")
	assert_eq(_svc.try_enter(_cars.player_pos()), -1)


func test_in_reach_he_gets_in_and_rides_hidden() -> void:
	_seat()
	var car: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(2, 0), Vector2.RIGHT)
	_arena.rivet.pos = Vector2.ZERO
	assert_eq(_svc.try_enter(_cars.player_pos()), car.id)
	assert_false(_arena.rivet.exposed, "rounds no longer reach him")
	assert_true(car.seated)
	assert_eq(_arena.rivet.pos, car.pos)
	for t: int in 60:
		_svc.step(t, TickInput.new(0, 0, -TickInput.AXIS_MAX))
	assert_gt(car.pos.x, 4.0, "he drives it")
	assert_eq(_arena.rivet.pos, car.pos, "and rides with it")
	var pushed: Vector2 = ArenaCars.push_out(_svc.cars, _arena.rivet.pos, 0.4)
	assert_eq(pushed, _arena.rivet.pos, "his own car does not push him")


func test_the_car_meets_the_stage_walls() -> void:
	_seat()
	assert_true(_cars.solid(31.0, 0.0))
	assert_false(_cars.solid(20.0, 0.0))


func test_he_gets_out_at_the_door_exposed() -> void:
	_seat()
	var car: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(2, 0), Vector2.RIGHT)
	_arena.rivet.pos = Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_svc.try_enter(_cars.player_pos())
	var door: Vector2 = _svc.exit()
	assert_true(_arena.rivet.exposed)
	assert_eq(_arena.rivet.pos, door)
	assert_false(car.seated)


func test_hits_reach_him_from_d2_and_a_blast_throws_him_out() -> void:
	_seat()
	var car: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(2, 0), Vector2.RIGHT)
	_arena.rivet.pos = Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_svc.try_enter(_cars.player_pos())
	var combat: ArenaCarCombat = ArenaCarCombat.new()
	combat.service = _svc
	combat.walls = _arena.walls
	combat.arena = _arena
	var data: DataStore = autofree(DataStore.new())
	combat.setup(World.build_context(_bus, data, 1))
	for i: int in 10:
		_arena.walls.struck.append([car.id, _shot(), car.pos])
	combat.step(1, TickInput.new())
	assert_eq(_arena.rivet.hp, 100.0, "10 pistol rounds: D1, the car soaks them")
	for i: int in 2:
		_arena.walls.struck.append([car.id, _shot(), car.pos])
	combat.step(2, TickInput.new())
	assert_eq(car.state, VehicleBody.State.D2)
	assert_lt(_arena.rivet.hp, 100.0, "from D2 he takes his share")
	assert_true(combat.fuse.fuses.has(car.id), "and the fuse burns: get out")
	var before: float = _arena.rivet.hp
	for t: int in range(3, 3 + 4 * SimClock.TICK_RATE + 1):
		combat.step(t, TickInput.new())
	assert_null(_svc.driving, "thrown out when it blew")
	assert_true(_arena.rivet.exposed)
	assert_lt(_arena.rivet.hp, before, "and the blast caught him")


func _shot() -> Shot:
	var s: Shot = Shot.new()
	s.weapon = &"pistol"
	s.damage = 1.0
	return s


func test_the_hint_api_for_06() -> void:
	var car: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(2, 0), Vector2.RIGHT)
	assert_null(ArenaCarSeat.near_car(_svc, Vector2.ZERO), "seat off: nothing to get into")
	_seat()
	assert_same(ArenaCarSeat.near_car(_svc, Vector2.ZERO), car)
	assert_null(ArenaCarSeat.near_car(_svc, Vector2(30, 0)))
	assert_null(ArenaCarSeat.in_car(_svc))
	_arena.rivet.pos = Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_svc.try_enter(_cars.player_pos())
	assert_same(ArenaCarSeat.in_car(_svc), car)
	assert_null(ArenaCarSeat.near_car(_svc, Vector2.ZERO), "already in one")
	assert_eq(ArenaCarCombat.screen_anchor(car), car.pos * SimConst.PX_PER_M)
	assert_null(ArenaCarCombat.of(_arena), "no car combat attached")
