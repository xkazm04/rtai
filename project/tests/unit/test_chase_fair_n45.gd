extends GutTest
## n45 chase-fair (--chase-bites-n45): a cruiser that comes to Rivet's stopped car takes no place
## where another car stands, the city's or one of its own, and officers who have him in their sights
## leap out of the way when he starts.

const OLD: PackedStringArray = ["--cars-n39=on", "--cars-n40=on", "--chase-bites-n45=on"]


## An open city with a street along y = 0 and the cars of the street in it.
class Town:
	extends VehicleWorld
	var street: PackedFloat64Array = PackedFloat64Array()

	func open_city() -> bool:
		return true

	func surface(_x: float, y: float) -> int:
		return SimConst.C_LANE if absf(y) <= 4.0 else SimConst.C_WALK

	func cars_near(at: Vector2, radius: float) -> PackedFloat64Array:
		var out: PackedFloat64Array = PackedFloat64Array()
		for r: int in range(0, street.size(), VehicleWorld.CAR_STRIDE):
			if Vector2(street[r + 2], street[r + 3]).distance_to(at) <= radius:
				out.append_array(street.slice(r, r + VehicleWorld.CAR_STRIDE))
		return out


var _svc: VehicleService
var _town: Town
var _him: VehicleBody


func after_each() -> void:
	_svc = null
	_town = null
	_him = null
	LaunchArgs.parse()


func _start() -> void:
	LaunchArgs.parse(OLD)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_town = Town.new()
	_svc.world = _town
	_him = _svc.spawn_parked(&"sedan", Vector2(90, 0), Vector2.RIGHT)
	_svc.driving = _him
	bus.wanted_changed.emit(2)
	_svc.night.pursuit._next_spawn = 100000


func _cop(x: float) -> VehicleBody:
	var cop: VehicleBody = _svc.spawn_parked(
		VehiclePursuit.KIND, Vector2(x, 0), Vector2.RIGHT, VehiclePursuit.ART
	)
	cop.vel = Vector2.RIGHT * 10.0
	var pu: VehiclePursuit = _svc.night.pursuit
	pu.cars.append(cop.id)
	pu.cursor[cop.id] = pu.trail_end()
	return cop


## A taxi of the street that stands at (x, y).
func _taxi(x: float, y: float) -> Vector2:
	_town.street.append_array([_town.street.size(), 0.0, x, y, 1.0, 0.0, 0.0, 1])
	return Vector2(x, y)


## The least air between `cop` and what stands at `at` over `ticks`.
func _least(cop: VehicleBody, at: Vector2, ticks: int) -> float:
	var least: float = INF
	for t: int in ticks:
		_svc.step(t, TickInput.new())
		least = minf(least, VehiclePursuitRoom.air(cop.pos, cop.head, at, Vector2.RIGHT))
	return least


func test_it_leaves_the_place_at_his_nose_to_the_taxi_there() -> void:
	_start()
	var taxi: Vector2 = _taxi(96, 0.5)
	var cop: VehicleBody = _cop(66)
	assert_gt(_least(cop, taxi, 400), 0.0, "never in the taxi")
	assert_lt(cop.pos.distance_to(_him.pos), VehiclePursuitCrew.NEAR_M, "but beside him")


func test_with_every_place_taken_it_stops_a_little_way_off() -> void:
	_start()
	var tail: Vector2 = _taxi(84, 0)
	for at: Vector2 in [Vector2(96, 0), Vector2(92, 3.4), Vector2(92, -3.4)]:
		@warning_ignore("return_value_discarded")
		_taxi(at.x, at.y)
	var cop: VehicleBody = _cop(56)
	assert_gt(_least(cop, tail, 400), 0.0, "never in the taxi at his tail")
	assert_lt(cop.speed(), 0.1, "it stands")


func test_an_officer_before_his_nose_leaps_aside_when_he_starts() -> void:
	var sim: CitySimRef = CitySimRef.new()
	CityRoadMap.paint_cross(sim)
	var spec: Array = [SimConst.K_COP, 266.0, 324.2, -1.0, 0.0, SimConst.ART_COP, 0, 0.0, 0.0, 0.0]
	var slot: int = sim.spawn(PackedFloat64Array(spec))
	var leap: CrewLeap = CrewLeap.new()
	leap.step(sim, true, Vector2(262, 324), null)
	assert_eq(leap.leaps, 0, "he stands: nobody leaps")
	leap.step(sim, true, Vector2(262.08, 324), null)
	assert_eq(leap.leaps, 1)
	assert_eq(sim._s.mode[slot], SimConst.M_OUT)
	assert_gt(absf(sim._s.jy[slot] - 324.0), 1.6, "out of the car's width")


func test_once_he_is_long_away_nobody_leaps() -> void:
	var sim: CitySimRef = CitySimRef.new()
	CityRoadMap.paint_cross(sim)
	var spec: Array = [SimConst.K_COP, 266.0, 324.2, -1.0, 0.0, SimConst.ART_COP, 0, 0.0, 0.0, 0.0]
	@warning_ignore("return_value_discarded")
	sim.spawn(PackedFloat64Array(spec))
	var leap: CrewLeap = CrewLeap.new()
	leap.step(sim, true, Vector2(262, 324), null)
	for t: int in CrewLeap.AFTER_TICKS + 1:
		leap.step(sim, false, Vector2(262, 324), null)
	leap.step(sim, false, Vector2(262.08, 324), null)
	assert_eq(leap.leaps, 0)
