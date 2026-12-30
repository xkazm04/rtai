extends GutTest
## n45 (--chase-bites-n45): the hunting cruisers' plan (VehiclePursuitPlan). They stop at his nose
## and his tail, hold their fire for his moment, and pull him out if he stays; he can drive out of
## it; one ahead slows him without going into his nose; one that lost him comes out of a side
## street, out of his sight; the officers' aim is long only while it is asked for.

const OLD: PackedStringArray = ["--cars-n39=on", "--cars-n40=on"]


## An open city with a street along y = 0 that another crosses at x = 170, and a crew of two.
class Town:
	extends VehicleWorld

	func open_city() -> bool:
		return true

	func surface(x: float, y: float) -> int:
		var road: bool = absf(y) <= 4.0 or absf(x - 170.0) <= 4.0
		return SimConst.C_LANE if road else SimConst.C_WALK

	func crew_out(_at: Vector2, _head: Vector2, _toward: Vector2, _squad: bool) -> int:
		return 2


var _svc: VehicleService
var _him: VehicleBody
var _pu: VehiclePursuit


func after_each() -> void:
	_svc = null
	_him = null
	_pu = null
	LaunchArgs.parse()


func _start(flags: PackedStringArray, speed: float) -> void:
	LaunchArgs.parse(OLD + flags)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_svc.world = Town.new()
	_him = _svc.spawn_parked(&"sedan", Vector2(90, 0), Vector2.RIGHT)
	_him.vel = Vector2.RIGHT * speed
	_svc.driving = _him
	bus.wanted_changed.emit(2)
	_pu = _svc.night.pursuit
	_pu._next_spawn = 100000


func _cop(x: float, y: float, speed: float) -> VehicleBody:
	var cop: VehicleBody = _svc.spawn_parked(
		VehiclePursuit.KIND, Vector2(x, y), Vector2.RIGHT, VehiclePursuit.ART
	)
	cop.vel = Vector2.RIGHT * speed
	_pu.cars.append(cop.id)
	_pu.cursor[cop.id] = _pu.trail_end()
	return cop


## `gas`: what he does with the pedal (-1 back, 1 on).
func _play(ticks: int, gas: int = 0) -> void:
	for t: int in ticks:
		_svc.step(t, TickInput.new(0, 0, -gas * TickInput.AXIS_MAX))


## Plays until they have him in their sights (true), 400 ticks at the most.
func _held() -> bool:
	for t: int in 400:
		if _pu.plan.halt.holding:
			return true
		_play(1)
	return false


func test_it_is_off_unless_the_switch_or_the_night_names_it() -> void:
	_start([], 0.0)
	assert_null(_pu.plan)
	_start(["--n45=on"], 0.0)
	assert_not_null(_pu.plan)
	_start(["--n45=on", "--chase-bites-n45=off"], 0.0)
	assert_null(_pu.plan)


func test_they_stop_at_his_nose_and_at_his_tail() -> void:
	_start(["--chase-bites-n45=on"], 0.0)
	var a: VehicleBody = _cop(66, 0, 12.0)
	var b: VehicleBody = _cop(52, 0, 12.0)
	assert_true(_held(), "a crew is out")
	_play(90)
	assert_gt(a.pos.x, _him.pos.x + 3.0, "the first is before him")
	assert_lt(b.pos.x, _him.pos.x - 3.0, "the second behind him")
	assert_lt(a.pos.distance_to(_him.pos), 8.0)
	assert_lt(b.pos.distance_to(_him.pos), 8.0)


func test_who_stays_through_his_moment_is_pulled_out() -> void:
	_start(["--chase-bites-n45=on"], 0.0)
	@warning_ignore("return_value_discarded")
	_cop(82, 0, 0.0)
	assert_true(_held(), "they aim and wait")
	assert_eq(_svc.driving, _him, "he has his moment")
	_play(VehiclePursuitHalt.HALT_TICKS + 20)
	assert_null(_svc.driving, "then he is out")
	assert_eq(_pu.plan.halt.arrests, 1)
	assert_false(_pu.plan.halt.holding)
	assert_lt(_him.hp_lost, 1.0, "and nothing was done to the car")


func test_who_drives_off_in_his_moment_is_away() -> void:
	_start(["--chase-bites-n45=on"], 0.0)
	@warning_ignore("return_value_discarded")
	_cop(82, 0, 0.0)
	assert_true(_held())
	_play(200, 1)
	assert_eq(_svc.driving, _him)
	assert_eq(_pu.plan.halt.broke, 1)
	assert_eq(_pu.plan.halt.arrests, 0)


func test_a_cruiser_ahead_slows_him_and_gives_way_to_his_nose() -> void:
	_start(["--chase-bites-n45=on"], 16.0)
	var cop: VehicleBody = _cop(104, 1, 14.0)
	_play(180, 1)
	assert_gt(cop.pos.x, _him.pos.x, "it is still ahead")
	assert_lt(absf(cop.pos.y - _him.pos.y), 1.0, "on his line")
	assert_lt(_him.hp_lost, 10.0, "and no wall to him")
	assert_gt(_pu.plan.lead.held, 60)


func test_one_that_lost_him_comes_out_ahead_and_out_of_sight() -> void:
	_start(["--chase-bites-n45=on"], 16.0)
	var cop: VehicleBody = _cop(20, 0, 0.0)
	_pu.stall_until[cop.id] = 100000
	var from: Vector2 = cop.pos
	for t: int in 400:
		_svc.step(t, TickInput.new())
		_him.vel = Vector2.RIGHT * 12.0
		if cop.pos.distance_to(from) > 20.0:
			break
	assert_eq(_pu.plan.cut.cuts, 1)
	assert_gt(cop.pos.x, _him.pos.x + 20.0, "ahead of him")
	assert_gt(cop.pos.distance_to(_him.pos), VehicleHeadInSpot.VIEW_M, "where he cannot see it")
	assert_eq(_pu.cars.size(), 1, "the same car, not one more")


func test_the_aim_is_long_only_while_they_hold_their_fire() -> void:
	LaunchArgs.parse(["--chase-bites-n45=on"])
	var sim: CitySimRef = CitySimRef.new()
	var tune: CityHeatTune = CityHeatTune.load_table()
	var fire: HoldFire = HoldFire.new()
	var hold: Array[bool] = [true]
	fire.step(sim, tune, null)
	fire.asked = func() -> bool: return hold[0]
	fire.step(sim, tune, null)
	assert_almost_eq(sim._police.tune[SimConst.PT_TELL_S], HoldFire.AIM_S, 0.001)
	hold[0] = false
	fire.step(sim, tune, null)
	assert_eq(sim._police.tune[SimConst.PT_TELL_S], tune.sim_tune[SimConst.PT_TELL_S])
