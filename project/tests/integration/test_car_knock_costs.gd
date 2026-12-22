extends GutTest
## n44 impact (--impact-n44): a city car that knocks Rivet down on foot costs him the price in
## bodies.json, once; his stick is dead while he lies; it can kill him, and he wakes at home, on
## his feet, with the notice's own line.

const Drive: GDScript = preload("res://tests/scenarios/scenario_vehicle_drive.gd")
const NOSE: Vector2 = Vector2.RIGHT

var _world: World
var _bus: EventBus
var _data: DataStore
var _city: CitySystem
var _stage: RoamStage
var _paid: Array[float] = []
var _said: Array[float] = []


func before_each() -> void:
	CarKnock.set_on(1)
	_paid.clear()
	_said.clear()
	_world = World.new()
	_bus = EventBus.new()
	_data = DataStore.new()
	_world.start(_bus, _data, 53)
	_city = CitySystem.new(false)
	_world.add_system(_city)
	_city.spawner.targets = CityTargets.street(0, 0, 0)  # an empty street: only the test car
	_city.residency.update(_city.focus)
	var lane: Vector2 = Drive.call(&"_east_lane", _city)
	var at: Vector2 = lane + NOSE * 32.0
	_city.focus = at
	_city.target = at
	_city.body.pos = at
	_stage = RoamWorld.stage_for(_city, null)
	_world.add_system(_stage)
	_stage.arena.settle = BodySettle.new()
	_stage.arena.rivet.pos = at
	assert_eq(_bus.rivet_knocked.connect(_on_knock), OK)
	assert_eq(_stage.arena.damaged.connect(_on_damaged), OK)


func after_each() -> void:
	CarKnock.set_on(-1)
	_world.free()
	_bus.free()
	_data.free()


func _on_knock(_h: Vector2, _v: float, damage: float) -> void:
	_said.append(damage)


func _on_damaged(who: Fighter, lost: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	if who == _stage.arena.rivet:
		assert_eq(weapon, CarKnock.WEAPON)
		_paid.append(lost)


## A car from `back_m` behind him at `mps`.
func _car(back_m: float, mps: float) -> void:
	var from: Vector2 = _stage.arena.rivet.pos - NOSE * back_m
	var spec: Array = [SimConst.K_CAR, from.x, from.y, 1.0, 0.0, 0, 0, mps, from.y, 0]
	assert_gte(_city.sim.spawn(PackedFloat64Array(spec)), 0)


func _run_to_knock(hp: float = 100.0) -> void:
	for i: int in 10 * SimClock.TICK_RATE:
		_stage.arena.rivet.hp = hp  # held: he repairs himself while the car comes
		_world.loop().step()
		if _city.body.knocked():
			return


func test_the_hit_costs_the_table_s_price_once() -> void:
	_car(24.0, 12.0)
	_run_to_knock()
	assert_true(_city.body.knocked(), "the car reached him")
	var ch: Vector4 = _city.body.table.car_hit
	var price: float = ch.w * (_city.body.knock_speed - ch.x * 0.5)
	for i: int in 180:
		_world.loop().step()
	assert_eq(_said.size(), 1)
	assert_eq(_paid.size(), 1, "one hit, one price")
	assert_almost_eq(_paid[0], price, 0.001)
	assert_almost_eq(_said[0], price, 0.001)
	gut.p("a hit at %.1f m/s costs %.1f" % [_city.body.knock_speed, price])


func test_nothing_is_taken_without_the_flag() -> void:
	CarKnock.set_on(0)
	_car(24.0, 12.0)
	_run_to_knock()
	for i: int in 30:
		_world.loop().step()
	assert_eq(_said.size(), 1)
	assert_eq(_paid.size(), 0)


func test_his_stick_is_dead_while_he_lies() -> void:
	var push: TickInput = TickInput.new(1, 0, TickInput.AXIS_MAX)
	assert_eq(CarKnock.take(_city.body, _stage.arena, push), push)
	_city.body.knock_left = 0.5
	var lying: TickInput = CarKnock.take(_city.body, _stage.arena, push)
	assert_eq([lying.buttons, lying.move_x, lying.move_y], [0, 0, 0])


func test_a_roll_does_not_pass_through_a_car() -> void:
	_stage.arena.rivet.exposed = false
	_city.body.knock_cost = 10.0
	@warning_ignore("return_value_discarded")
	CarKnock.take(_city.body, _stage.arena, TickInput.new())
	assert_eq(_paid, [10.0] as Array[float])
	assert_false(_stage.arena.rivet.exposed, "and the roll goes on")


func test_it_can_kill_him_and_he_wakes_at_home_on_his_feet() -> void:
	_stage.home = _stage.arena.rivet.pos + Vector2(0.0, -3.0)
	_car(24.0, 12.0)
	_run_to_knock(5.0)
	_world.loop().step()
	assert_false(_stage.arena.rivet.alive())
	for i: int in 5 * SimClock.TICK_RATE:
		_world.loop().step()
		if _stage.deaths > 0:
			break
	assert_eq(_stage.deaths, 1)
	assert_true(_stage.arena.rivet.alive())
	assert_eq(_stage.arena.rivet.hp, _stage.arena.rivet.max_hp)
	assert_false(_city.body.knocked(), "he does not slide on at home")
	assert_true(CarKnock.ran_down(_stage.arena.rivet), "the notice names the traffic")
	assert_false(CarKnock.ran_down(_stage.arena.rivet), "once")
	assert_ne(Loc.t(RoamNotice.CAR_KEY), String(RoamNotice.CAR_KEY))
