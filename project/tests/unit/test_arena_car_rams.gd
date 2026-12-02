extends GutTest
## ArenaCarRams (w07 VC-08): a sedan at 10 m/s kills a patrol cop, at 4 m/s knocks him down
## without a kill; a plain robot leaves the car 83 % of its closing speed; a war machine stops a
## 15 m/s sedan to under 40 % and loses at most 15 % of its hp; one contact per pair per gap.

var _arena: CombatArena
var _rams: ArenaCarRams
var _svc: VehicleService


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	_arena.areas = FightAreas.new()
	_svc = VehicleService.new()
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_rams = ArenaCarRams.new()
	_rams.service = _svc
	_rams.arena = _arena


func _foe(archetype: StringName, hp: float, body: StringName) -> Fighter:
	var f: Fighter = Fighter.make(Fighter.Kind.GUARD, 50, Vector2(2.0, 0.0), hp)
	f.archetype = archetype
	f.body_class = body
	f.radius_m = 0.45
	_arena.hostiles.append(f)
	return f


func _car(speed: float) -> VehicleBody:
	var b: VehicleBody = _svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	b.vel = Vector2(speed, 0.0)
	return b


func test_ten_metres_a_second_kills_a_cop() -> void:
	var cop: Fighter = _foe(&"patrol_cop", 1.0, &"human")
	var car: VehicleBody = _car(10.0)
	_rams.step(1, TickInput.new())
	assert_false(cop.alive())
	assert_eq(_rams.kills, 1)
	assert_lt(car.vel.x, 10.0)


func test_four_metres_a_second_knocks_down_without_a_kill() -> void:
	var cop: Fighter = _foe(&"patrol_cop", 1.0, &"human")
	@warning_ignore("return_value_discarded")
	_car(4.0)
	_rams.step(1, TickInput.new())
	assert_true(cop.alive())
	assert_eq(_rams.knockdowns, 1)
	assert_eq(_arena.areas.effect(cop).down_ticks, FightAreas.DOWN_TICKS)


func test_a_robot_keeps_most_of_the_speed_and_a_war_machine_stops_it() -> void:
	@warning_ignore("return_value_discarded")
	_foe(&"robot_thug", 6.0, &"robot")
	var car: VehicleBody = _car(10.0)
	_rams.step(1, TickInput.new())
	assert_almost_eq(car.vel.x / 10.0, 1450.0 / 1750.0, 0.01, "83 % of the closing speed")
	_arena.hostiles.clear()
	var wm: Fighter = _foe(&"war_machine", 26.0, &"robot")
	var fast: VehicleBody = _car(15.0)
	fast.id = 99
	_rams.step(2, TickInput.new())
	assert_lte(fast.vel.x / 15.0, 0.40)
	assert_gte(wm.hp / 26.0, 0.85, "loses at most 15 % hp")


func test_slow_cars_and_the_gap() -> void:
	var cop: Fighter = _foe(&"riot_cop", 10.0, &"human")
	var car: VehicleBody = _car(2.5)
	_rams.step(1, TickInput.new())
	assert_eq(_rams.rams, 0, "under ram_min_mps")
	car.vel = Vector2(8.0, 0.0)
	_rams.step(2, TickInput.new())
	car.vel = Vector2(8.0, 0.0)
	cop.pos = Vector2(2.0, 0.0)
	_rams.step(3, TickInput.new())
	assert_eq(_rams.rams, 1, "once per pair per gap")


func test_a_seized_car_is_dents() -> void:
	@warning_ignore("return_value_discarded")
	_foe(&"patrol_cop", 1.0, &"human")
	var car: VehicleBody = _car(10.0)
	car.soul_hijacked = true
	_rams.step(1, TickInput.new())
	assert_eq(_rams.rams, 0)
