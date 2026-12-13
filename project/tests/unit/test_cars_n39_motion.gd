extends GutTest
## Night n39 motion cues (render only): tyre smoke under a sliding car, the brake flag the lamps
## read, the drawn lean of a gripping car, and nothing of it without the night flag.

const DT: float = SimClock.TICK_DT


func after_each() -> void:
	CarsN39.override = ""
	VehicleTuning.override = ""


func _car(v: float) -> VehicleBody:
	var b: VehicleBody = VehicleBody.new(
		1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
	)
	b.vel = Vector2.RIGHT * v
	return b


func test_a_sliding_car_smokes_and_a_gripping_one_does_not() -> void:
	var smoke: VehicleMotion = autofree(VehicleMotion.new())
	var b: VehicleBody = _car(20.0)
	var cars: Array[VehicleBody] = [b]
	for t: int in 30:
		b.step(DT, 1.0, 0.0, false)
		smoke.advance(cars)
	assert_eq(smoke.live_puffs(), 0, "rolling straight lays no smoke")
	for t: int in 30:
		b.step(DT, 0.0, 1.0, true)
		smoke.advance(cars)
	assert_gt(smoke.live_puffs(), 6, "a handbrake slide smokes off both rear wheels")
	for t: int in VehicleMotion.PUFF_LIFE + 60:
		b.step(DT, 0.0, 0.0, false)
		smoke.advance(cars)
	assert_eq(smoke.live_puffs(), 0, "the smoke thins out once the car grips or stands")


func test_pulling_away_hard_smokes_and_cruising_does_not() -> void:
	var smoke: VehicleMotion = autofree(VehicleMotion.new())
	var b: VehicleBody = _car(0.0)
	var cars: Array[VehicleBody] = [b]
	for t: int in 24:
		b.step(DT, 1.0, 0.0, false)
		smoke.advance(cars)
	assert_gt(smoke.live_puffs(), 6, "floored from a standstill: wheelspin smoke")
	for t: int in 120:
		b.step(DT, 1.0, 0.0, false)
		smoke.advance(cars)
	assert_eq(smoke.live_puffs(), 0, "past 7 m/s it is gone")


func test_the_brake_flag_follows_the_pedal_while_moving() -> void:
	var b: VehicleBody = _car(15.0)
	b.step(DT, 1.0, 0.0, false)
	assert_false(b.braking)
	b.step(DT, -1.0, 0.0, false)
	assert_true(b.braking, "the brake pedal")
	b.step(DT, 0.0, 0.0, true)
	assert_true(b.braking, "the handbrake")
	var parked: VehicleBody = _car(0.0)
	parked.step(DT, 0.0, 0.0, true)
	assert_false(parked.braking, "a parked car holds its handbrake with the lamps dark")


func test_the_drawn_heading_leans_into_a_fast_corner_only() -> void:
	var lean: VehicleAttitude = VehicleAttitude.new()
	var b: VehicleBody = _car(20.0)
	for t: int in 40:
		b.step(DT, 0.0, 1.0, false)
		@warning_ignore("return_value_discarded")
		lean.head_for(b)
	assert_between(lean.lean_of(b.id), 0.06, VehicleAttitude.LEAN_RAD + 0.001)
	assert_gt(b.head.angle_to(lean.head_for(b)), 0.05, "the nose is drawn further into the turn")
	for t: int in 60:
		b.step(DT, 0.0, 0.0, false)
		@warning_ignore("return_value_discarded")
		lean.head_for(b)
	assert_almost_eq(lean.lean_of(b.id), 0.0, 0.005, "wheel centred: it settles")
	var slow: VehicleBody = _car(1.0)
	slow.step(DT, 0.0, 1.0, false)
	assert_lt(absf(VehicleAttitude.new().head_for(slow).angle_to(slow.head)), 0.003)


func test_the_view_adds_none_of_it_without_the_flag() -> void:
	var view: VehicleView = autofree(VehicleView.new())
	assert_null(view.motion, "built in setup only under CarsN39.on()")
	var b: VehicleBody = _car(20.0)
	assert_eq(view._head(b), b.head, "no lean: the true heading")


func test_a_hard_hit_throws_glass_that_stays_then_fades() -> void:
	var fx: VehicleCrashFx = autofree(VehicleCrashFx.new())
	var b: VehicleBody = _car(20.0)
	var cars: Array[VehicleBody] = [b]
	fx.advance(cars)
	b.hp_lost += 5.0
	fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.GLASS), 0, "a knock breaks nothing")
	b.hp_lost += 30.0
	b.vel = Vector2.LEFT * 4.0
	fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.GLASS), VehicleCrashFx.GLASS_N)
	for t: int in VehicleCrashFx.GLASS_LIFE:
		fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.GLASS), 0, "swept away after five seconds")


func test_a_scrape_sparks_and_a_badly_hurt_engine_smokes() -> void:
	var fx: VehicleCrashFx = autofree(VehicleCrashFx.new())
	var b: VehicleBody = _car(15.0)
	var cars: Array[VehicleBody] = [b]
	for t: int in 6:
		fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.SPARK) + fx.live(VehicleCrashFx.Kind.SOOT), 0)
	b.scrape = 15.0
	b.scrape_at = b.pos + Vector2(2.3, 0.95)
	for t: int in 6:
		fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.SPARK), 6, "one spark a frame off the contact point")
	b.scrape = 0.0
	b.state = VehicleBody.State.D2
	for t: int in 20:
		fx.advance(cars)
	assert_eq(fx.live(VehicleCrashFx.Kind.SPARK), 0)
	assert_eq(fx.live(VehicleCrashFx.Kind.SOOT), 4, "a puff every fifth frame off the nose")


func test_a_stalled_cruiser_steams_off_its_bonnet() -> void:
	CarsN39.override = "on"
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2.ZERO, Vector2.RIGHT, 8)
	var smoke: VehicleMotion = autofree(VehicleMotion.new())
	smoke.service = svc
	for k: int in 20:
		smoke.advance(svc.cars)
	assert_eq(smoke.live_puffs(), 0, "a parked cruiser: nothing")
	svc.night.pursuit.stall_until[cop.id] = 999
	for k: int in 20:
		smoke.advance(svc.cars)
	assert_gt(smoke.live_puffs(), 4, "stalled: steam")
