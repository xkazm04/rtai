extends GutTest
## n38 c13 (gap 1, zones off): where things land, told by bodies. A carrying drone's latch blinks
## then holds through its last ServoGlint.DROP_TICKS over the drop point; a hop or vault is aimed
## by a scan line from him to where he comes down (ServoGlint, render only).

const RIVET_R: float = 0.6


func test_a_drone_latch_lights_only_at_the_end_of_its_hover() -> void:
	var s: ServoSwarm = ServoSwarm.new()
	s.tuning = ServoTuning.shipped()
	var d: ServoDrone = ServoDrone.new()
	d.parcel = &"bomb"
	d.state = ServoDrone.State.HOVER
	d.timer = 0
	assert_false(ServoGlint.latch_on(s, d), "early in the hover: dark")
	d.timer = s.tuning.hover_ticks - 2
	assert_true(ServoGlint.latch_on(s, d), "the last ticks: the latch holds")
	d.parcel = &""
	assert_false(ServoGlint.latch_on(s, d), "released: dark")


func test_the_hop_is_aimed_where_it_lands() -> void:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	(f.moves as ServoMoves).duel = ServoDuel.shipped()
	f.start(1)
	var at: Vector2 = f.body.pos + Vector2(-8.0, 0.0)
	f.begin(f.spec.attacks[&"rotor_hop"], at)
	f.locked = true
	@warning_ignore("return_value_discarded")
	f.step(1, at, RIVET_R)
	assert_almost_eq(ServoGlint.leap_at(f, Vector2.ZERO), f.origin, Vector2(0.001, 0.001))
	assert_gt(f.origin.distance_to(f.body.pos), 5.0, "the line reaches out to the landing")
	f.begin(f.spec.attacks[&"rotor_swipe"], at)
	assert_false(ServoGlint.leap_at(f, Vector2.ZERO).is_finite(), "a swipe has no landing")
