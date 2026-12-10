extends GutTest
## n37 grounding: Servo's feet hold their spot on the world's floor and step (ServoLegs), the
## rotors carry him when he is too fast for legs (ServoHover), and the meter counts what a drawn
## foot slides (ServoGaitMeter: the old sine gait against the planted feet, on the same motion).

const DT: float = SimClock.TICK_DT


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(3)
	return BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)


## Walks the body along +x at `mps` for `ticks`; returns the metres a planted foot slid.
func _walk(legs: ServoLegs, mps: float, ticks: int, from: int = 0) -> float:
	var slid: float = 0.0
	if from == 0:
		legs.step(Vector2.ZERO, Vector2.RIGHT, 0.0, 0)  # the first tick sets the feet down
	for i: int in ticks:
		var before: Array[Vector2] = legs.pos.duplicate()
		var was: Array[int] = legs.t.duplicate()
		legs.step(Vector2(float(from + i) * mps * DT, 0.0), Vector2.RIGHT, 0.0, from + i)
		for k: int in 2:
			if was[k] == ServoLegs.PLANTED and legs.t[k] == ServoLegs.PLANTED:
				slid += legs.pos[k].distance_to(before[k])
	return slid


func test_the_feet_start_on_their_rest_points() -> void:
	var legs: ServoLegs = ServoLegs.new()
	legs.step(Vector2(3.0, 4.0), Vector2.RIGHT, 0.0, 0)
	# Vector2.RIGHT.orthogonal() is (0, -1): his side -1 (foot 0) lies at +y
	assert_eq(legs.pos[0], Vector2(3.0 + ServoLegs.HOME_AHEAD_M, 4.0 + ServoLegs.HOME_OUT_M))
	assert_eq(legs.pos[1], Vector2(3.0 + ServoLegs.HOME_AHEAD_M, 4.0 - ServoLegs.HOME_OUT_M))
	assert_true(legs.on_floor(0) and legs.on_floor(1))


func test_a_planted_foot_never_slides_while_he_walks() -> void:
	var legs: ServoLegs = ServoLegs.new()
	assert_eq(_walk(legs, 5.2, 240), 0.0, "a planted foot holds its spot")
	assert_gt(legs.steps, 12, "and he steps: 20.8 m is more than a dozen steps")


func test_he_steps_one_foot_at_a_time_at_a_walk() -> void:
	var legs: ServoLegs = ServoLegs.new()
	var both_up: int = 0
	for i: int in 240:
		legs.step(Vector2(float(i) * 5.2 * DT, 0.0), Vector2.RIGHT, 0.0, i)
		both_up += 1 if not legs.on_floor(0) and not legs.on_floor(1) else 0
	assert_eq(both_up, 0, "one foot is always on the floor at his walk")


func test_the_feet_keep_up_with_the_body() -> void:
	var legs: ServoLegs = ServoLegs.new()
	var worst: float = 0.0
	for i: int in 240:
		var at: Vector2 = Vector2(float(i) * 5.2 * DT, 0.0)
		legs.step(at, Vector2.RIGHT, 0.0, i)
		for k: int in 2:
			worst = maxf(
				worst, legs.pos[k].distance_to(ServoLegs.home(at, Vector2.RIGHT, k * 2.0 - 1.0))
			)
	assert_lt(worst, ServoLegs.FORCE_AT_M + 0.1, "no leg is stretched past its forced step")


func test_a_turn_on_the_spot_makes_him_step() -> void:
	var legs: ServoLegs = ServoLegs.new()
	for i: int in 120:  # 130 degrees a second for 2 s
		legs.step(Vector2.ZERO, Vector2.RIGHT.rotated(deg_to_rad(130.0) * DT * i), 0.0, i)
	assert_gt(legs.steps, 6, "the old gait stepped only on metres walked: a turn dragged both feet")


func test_a_stopped_body_brings_its_feet_home() -> void:
	var legs: ServoLegs = ServoLegs.new()
	var slid: float = _walk(legs, 5.2, 60)
	var at: Vector2 = Vector2(59.0 * 5.2 * DT, 0.0)
	for i: int in 60:
		legs.step(at, Vector2.RIGHT, 0.0, 60 + i)
	assert_eq(slid, 0.0)
	for k: int in 2:
		var off: float = legs.pos[k].distance_to(ServoLegs.home(at, Vector2.RIGHT, k * 2.0 - 1.0))
		assert_lt(off, ServoLegs.SETTLE_M + 0.001, "foot %d settles under him" % k)
		assert_true(legs.on_floor(k))


func test_a_footfall_is_recorded_where_the_foot_lands() -> void:
	var legs: ServoLegs = ServoLegs.new()
	assert_eq(_walk(legs, 5.2, 40), 0.0)
	assert_false(legs.falls.is_empty(), "a step came down")
	var fall: Vector3 = legs.falls[legs.falls.size() - 1]
	assert_gt(fall.z, 0.0, "a step, not a landing")
	var on_a_foot: bool = false
	for k: int in 2:
		on_a_foot = on_a_foot or Vector2(fall.x, fall.y).distance_to(legs.pos[k]) < 0.001
	assert_true(on_a_foot, "the dust rises where the foot stands")


func test_in_the_air_both_feet_tuck_and_the_landing_plants_them() -> void:
	var legs: ServoLegs = ServoLegs.new()
	legs.step(Vector2.ZERO, Vector2.RIGHT, 0.0, 0)
	for i: int in 20:
		legs.step(Vector2(float(i) * 22.0 * DT, 0.0), Vector2.RIGHT, 1.0, 1 + i)
	var at: Vector2 = Vector2(19.0 * 22.0 * DT, 0.0)
	assert_eq(legs.t, [ServoLegs.FLYING, ServoLegs.FLYING] as Array[int])
	assert_eq(legs.pos[1], at + Vector2(ServoLegs.TUCK_AHEAD_M, -ServoLegs.TUCK_OUT_M))
	legs.step(at, Vector2.RIGHT, 0.0, 21)
	assert_eq(legs.t, [ServoLegs.PLANTED, ServoLegs.PLANTED] as Array[int])
	assert_eq(legs.pos[1], ServoLegs.home(at, Vector2.RIGHT, 1.0))
	assert_lt(legs.falls[legs.falls.size() - 1].z, 0.0, "a landing kicks the wide dust")


func test_the_rotors_carry_him_past_walking_speed() -> void:
	var f: BossFight = _servo()
	var hover: ServoHover = ServoHover.new()
	for i: int in 30:
		f.body.pos = Vector2(float(i) * 5.2 * DT, 0.0)
		hover.step(f, i)
	assert_eq(hover.level, 0.0, "his walk is on his legs")
	var x: float = f.body.pos.x
	for i: int in 10:
		f.body.pos = Vector2(x + float(i + 1) * 17.0 * DT, 0.0)
		hover.step(f, 30 + i)
	assert_eq(hover.level, 1.0, "the gap-closing dash is flown")
	assert_almost_eq(hover.height_k(f, 0), 1.0 + ServoHover.LIFT_K, 0.0001)
	for i: int in 3:
		hover.step(f, 40 + i)
	assert_almost_eq(hover.level, 1.0 - 3.0 / ServoHover.SINK_TICKS, 0.0001)
	for i: int in 4:
		hover.step(f, 43 + i)
	assert_almost_eq(hover.level, 0.0, 0.0001)
	assert_eq(hover.landed_at, 43, "he came down the tick the lift fell under a half")


func test_a_dash_tell_crouches_on_its_feet() -> void:
	var f: BossFight = _servo()
	f.begin(f.spec.attacks[&"rotor_dash"], Vector2(10.0, 0.0))
	f.t = f.attack.windup
	assert_eq(ServoHover.spin_up(f), 1.0)
	var hover: ServoHover = ServoHover.new()
	assert_almost_eq(hover.height_k(f, 0), 1.0 - ServoHover.CROUCH_K, 0.0001)
	assert_eq(hover.wash(f), 1.0, "the pads blow on the floor before he goes")
	f.begin(f.spec.attacks[&"scan_drop"], Vector2(10.0, 0.0))
	f.t = f.attack.windup
	assert_eq(ServoHover.spin_up(f), 0.0, "a swarm call is no spin-up")


func test_he_leans_into_his_travel_and_rocks_back_at_a_stop() -> void:
	var f: BossFight = _servo()
	var hover: ServoHover = ServoHover.new()
	for i: int in 40:
		f.body.pos = Vector2(float(i) * 5.2 * DT, 0.0)
		hover.step(f, i)
	assert_almost_eq(hover.lean.x, 5.2 * ServoHover.LEAN_S, 0.01, "0.18 m into a 5.2 m/s walk")
	var least: float = hover.lean.x
	for i: int in 30:
		hover.step(f, 40 + i)
		least = minf(least, hover.lean.x)
	assert_lt(least, 0.0, "the stop carries the body back past its feet")
	assert_almost_eq(hover.lean.x, 0.0, 0.01, "and it settles")


func test_the_meter_counts_the_old_gait_sliding_and_the_planted_feet_not() -> void:
	var f: BossFight = _servo()
	var legs: ServoLegs = ServoLegs.new()
	var hover: ServoHover = ServoHover.new()
	var meter: ServoGaitMeter = ServoGaitMeter.new()
	for i: int in 180:  # 1 s walking, 1 s turning on the spot, 1 s of the 17 m/s dash
		if i < 60:
			f.body.pos.x += 5.2 * DT
		elif i < 120:
			f.body.facing = f.body.facing.rotated(deg_to_rad(130.0) * DT)
		else:
			f.body.pos += f.body.facing * 17.0 * DT
		hover.step(f, i)
		legs.step(f.body.pos, f.body.facing, hover.level, i)
		meter.step(f.body.pos, f.body.facing, legs, hover)
	assert_eq(meter.now_slide_m, 0.0)
	assert_gt(meter.rate(meter.was_slide_m), 1.0, "the old feet slid more than a metre a second")
	assert_eq(meter.was_fast_on_legs, 60, "the old gait ran the whole dash on its legs")
	assert_lt(meter.now_fast_on_legs, 4, "now only the ticks of the take-off")
	assert_true(meter.line(legs, hover).begins_with("servo ground: ticks 180 moving 17"))


func test_a_long_told_lunge_is_flown_from_its_lock() -> void:
	var f: BossFight = _servo()
	f.begin(f.spec.attacks[&"rotor_swipe"], Vector2(-8.0, 0.0))
	f.locked = true
	f.origin = f.body.pos + Vector2(-ServoHover.CARRY_M - 0.1, 0.0)
	assert_true(ServoHover.wants(f, 0.0), "more than 1.5 m to slide: the rotors take him")
	f.origin = f.body.pos + Vector2(-ServoHover.CARRY_M + 0.1, 0.0)
	assert_false(ServoHover.wants(f, 0.0), "a short one he steps")
	assert_true(ServoHover.wants(f, ServoHover.FLY_MPS), "any move at 7 m/s is flown")
	assert_true(f.knock_down(60, 1.0))
	assert_false(ServoHover.wants(f, 20.0), "a broken Servo is on the floor")
