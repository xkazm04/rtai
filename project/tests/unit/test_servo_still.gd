extends GutTest
## n38: ServoStill counts the close-in ticks Servo stands still, by stage (telemetry only).


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(3)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.start(0)
	return f


func test_a_still_tick_close_in_counts_by_stage() -> void:
	var f: BossFight = _fight()
	var s: ServoStill = ServoStill.new()
	var near: Vector2 = f.body.pos + Vector2(3.0, 0.0)
	s.step(f, near)  # notes the first tick: nothing scored yet
	s.step(f, near)  # idle, did not move
	f.body.pos += Vector2(0.1, 0.0)
	s.step(f, near)  # idle, moved 0.1 m
	var idle: Array = s.telemetry()["idle"]
	var n: int = idle[0]
	var share: float = idle[1]
	assert_eq(n, 2, "two idle ticks close in")
	assert_almost_eq(share, 0.5, 0.001, "one of them still")


func test_a_far_rivet_is_not_counted() -> void:
	var f: BossFight = _fight()
	var s: ServoStill = ServoStill.new()
	var far: Vector2 = f.body.pos + Vector2(ServoStill.REACH_M + 1.0, 0.0)
	for _i: int in 3:
		s.step(f, far)
	var idle: Array = s.telemetry()["idle"]
	var n: int = idle[0]
	assert_eq(n, 0)


func test_the_tell_is_its_own_stage() -> void:
	var f: BossFight = _fight()
	var s: ServoStill = ServoStill.new()
	var near: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	f.begin(f.spec.attacks[&"rotor_dash"], near)
	s.step(f, near)
	s.step(f, near)
	var tell: Array = s.telemetry()["tell"]
	var n: int = tell[0]
	var share: float = tell[1]
	assert_eq(n, 1)
	assert_almost_eq(share, 1.0, 0.001)
