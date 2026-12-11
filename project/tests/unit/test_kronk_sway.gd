extends GutTest
## The magnet hangs on a cable (KronkSway): it follows its pose late, swings past and settles;
## where a blow needs it exactly it is rigid; and it tells the drawing when it can be hit.


func test_it_follows_late_overshoots_and_settles() -> void:
	var s: KronkSway = KronkSway.new()
	s.step(Vector3.ZERO, 1, false)
	var pose: Vector3 = Vector3(4.0, 0.0, 0.0)
	s.step(pose, 6, false)
	assert_lt(s.at.x, 2.0, "0.1 s after a 4 m jump it is not half way")
	var most: float = 0.0
	for i: int in 60:
		s.step(pose, 1, false)
		most = maxf(most, s.at.x)
	assert_gt(most, 4.05, "it swings past")
	assert_lt(most, 5.0, "not wildly")
	s.step(pose, 240, false)
	assert_almost_eq(s.at.x, 4.0, 0.01, "and settles")


func test_rigid_it_is_on_the_pose() -> void:
	var s: KronkSway = KronkSway.new()
	s.step(Vector3.ZERO, 1, false)
	s.step(Vector3(9.0, 2.0, 0.0), 1, true)
	assert_eq(s.at, Vector3(9.0, 2.0, 0.0))


func test_the_stuck_magnet_shows_its_time_left_and_how_near_the_jam_is() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, reg)
	f.start()
	f.brain = BossBrain.new(f, reg.stream(&"sway_test"))
	@warning_ignore("return_value_discarded")
	f.step(0, Vector2(8.0, 0.0), 0.6)  # arms the duel rows
	var m: KronkMagnet = (f.moves as KronkMoves).magnet
	var s: KronkSway = KronkSway.new()
	var at: Vector2 = Vector2(8.0, 0.0)
	f.begin(f.spec.attacks[&"magnet_slam"], at)
	for i: int in f.attack.windup - 2:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, at, 0.6)
	s.follow(f, m, 1)
	assert_eq(s.stuck_k, 0.0, "in the tell it is in the air")
	assert_gt(s.live, 0.9, "and nearly live")
	for i: int in 3:
		@warning_ignore("return_value_discarded")
		f.step(f.attack.windup + i, at, 0.6)
	s.follow(f, m, 1)
	assert_gt(s.stuck_k, 0.9, "just down: nearly all its time left")
	assert_eq(s.at, Vector3(8.0, 0.0, 0.0), "rigid on the ring")
	@warning_ignore("return_value_discarded")
	m.take(m.tuning.magnet_jam_hp * 0.5, 100)
	s.follow(f, m, 1)
	assert_almost_eq(s.jam_k, 0.5, 0.001)
	assert_gt(s.flash, 0.0)
