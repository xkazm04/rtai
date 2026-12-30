extends GutTest
## n45 (--king-cars-n45): King's throne-car knocks a parked car out of its way.

const FLOOR: Rect2 = Rect2(0.0, 0.0, 80.0, 30.0)
const KING_AT: Vector2 = Vector2(20.0, 15.0)
const CAR_AT: Vector2 = Vector2(28.0, 15.0)
const RAM_MPS: float = 18.0

var _stage: ArenaStage
var _hook: BossHook
var _cars: KingCars
var _sedan: VehicleBody


func before_each() -> void:
	_stage = ArenaStage.new(ArenaPlan.shipped(), ArenaStations.shipped())
	_stage.walls = ArenaWalls.new()
	_stage.vehicles = VehicleService.new()
	_stage.vehicles.rules = VehicleDamage.load_rules()
	_stage.vehicles.profiles = VehicleProfile.load_all()
	_sedan = _stage.vehicles.spawn_parked(&"sedan", CAR_AT, Vector2.RIGHT)
	_hook = BossHook.new()
	_hook.bounds = FLOOR
	var spec: BossSpec = BossSpec.shipped(&"king")
	_hook.fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), KING_AT)
	_hook.fight.body.facing = Vector2.RIGHT
	_cars = KingCars.new()
	_cars.boss = _hook


## King drives `ticks` ticks along `way` at the ram's speed; the service's cars roll as they do.
func _ram(way: Vector2, ticks: int) -> void:
	for i: int in ticks:
		_hook.fight.body.pos += way * RAM_MPS * SimClock.TICK_DT
		_cars.step(_stage, i)
		assert_almost_eq(_deep(), 0.0, 0.02, "tick %d" % i)
		_sedan.step(SimClock.TICK_DT, 0.0, 0.0, true)


func _deep() -> float:
	var king: Transform2D = KingCars.frame(_hook.fight)
	var car: Transform2D = KingHull.pose(_sedan.pos, _sedan.head)
	return KingHull.out_of(king, KingHull.CAR, car, KingHull.PARKED).length()


func test_the_ram_throws_the_car_ahead_and_is_not_slowed() -> void:
	_ram(Vector2.RIGHT, 60)
	assert_gt(_sedan.pos.x, CAR_AT.x + 8.0)
	assert_almost_eq(_hook.fight.body.pos.x, KING_AT.x + RAM_MPS, 0.01)


func test_a_blow_beside_its_middle_turns_the_car() -> void:
	_sedan.pos = CAR_AT + Vector2(0.0, 1.8)
	_sedan.head = Vector2.DOWN
	_ram(Vector2.RIGHT, 40)
	assert_gt(absf(_sedan.head.angle_to(Vector2.DOWN)), 0.1)


func test_the_car_stops_at_a_planter_and_he_stops_at_the_car() -> void:
	var planter: Rect2 = Rect2(32.0, 10.0, 2.0, 10.0)
	_stage.walls.boxes.append(planter)
	_ram(Vector2.RIGHT, 60)
	assert_lt(_sedan.pos.x, planter.position.x)
	assert_lt(_hook.fight.body.pos.x, _sedan.pos.x)
	assert_gt(int(str(_cars.telemetry()["king_car_stops"])), 0)
	assert_eq(int(str(_cars.telemetry()["king_car_hits"])), 1, "one blow, then he pushes")
	assert_eq(_sedan.spin, 0.0, "wedged, it does not turn")


func test_the_car_stays_on_the_floor() -> void:
	_hook.fight.body.facing = Vector2.DOWN
	_hook.fight.body.pos = Vector2(28.0, 8.0)
	_ram(Vector2.DOWN, 70)
	assert_true(FLOOR.has_point(_sedan.pos))


func test_he_dents_it_and_never_wrecks_it() -> void:
	_ram(Vector2.RIGHT, 60)
	assert_gt(_sedan.hp_lost, 0.0)
	_sedan.hp_lost = 95.0
	_sedan.pos = _hook.fight.body.pos + Vector2(8.0, 0.0)
	_sedan.vel = Vector2.ZERO
	_ram(Vector2.RIGHT, 40)
	assert_ne(_sedan.state, VehicleBody.State.WRECK)


func test_dents_own_car_and_a_king_on_foot_are_left_alone() -> void:
	_sedan.soul_hijacked = true
	_hook.fight.body.pos = CAR_AT
	_cars.step(_stage, 0)
	assert_eq(_sedan.pos, CAR_AT)
	_sedan.soul_hijacked = false
	(_hook.fight.moves as KingMoves).car_at = Vector2.ZERO
	_cars.step(_stage, 1)
	assert_eq(_sedan.pos, CAR_AT)


func test_off_nothing_is_added() -> void:
	var before: int = _stage.hooks.size()
	KingCars.enrol(_stage, _hook)
	assert_eq(_stage.hooks.size(), before)
