extends GutTest

const LOCKS: Dictionary[StringName, int] = {
	&"jab": 17,
	&"cross": 17,
	&"hook": 17,
	&"rivet_punch": 24,
	&"lunge": 19,
	&"rivet_burst": 19,
	&"spin_kick": 20,
	&"wall_kick": 28,
	&"feint": 14,
}


func _fight(brain: bool = true) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	if brain:
		f.brain = BossBrain.new(f, rng.stream(&"test"))
	f.start()
	f.body.facing = Vector2.RIGHT
	return f


func test_every_row_tracks_until_the_plant_and_never_through_it() -> void:
	for id: StringName in LOCKS:
		var f: BossFight = _fight()
		var a: BossAttack = f.spec.attacks[id]
		assert_eq(a.lock, LOCKS[id], String(id))
		assert_eq(a.lead, 0, "picker cannot lock early")
		f.begin(a, Vector2(3, 0))
		var plant: int = a.windup - a.lock
		for i: int in range(1, plant):
			@warning_ignore("return_value_discarded")
			f.step(i, f.body.pos + Vector2(3, 0), 0.6)
			assert_false(f.locked, String(id))
		var before: Vector2 = f.body.facing
		@warning_ignore("return_value_discarded")
		f.step(plant, f.body.pos + Vector2(2.5, 1), 0.6)
		assert_true(f.locked, String(id))
		assert_ne(f.aim, before, String(id))
		var fixed: Vector2 = f.aim
		var point: Vector2 = f.origin
		for i: int in range(plant + 1, a.windup + 1):
			@warning_ignore("return_value_discarded")
			f.step(i, Vector2(-4, 5), 0.6)
			assert_eq(f.origin, point, String(id))
			assert_eq(f.aim, fixed, String(id))
		assert_eq(f.state, BossFight.State.ACTIVE)
		if a.leap_m > 0.0:
			assert_almost_eq(f.body.pos, point, Vector2(0.001, 0.001))


func test_preview_stays_short_and_the_lead_does_not_follow_roll_speed() -> void:
	var f: BossFight = _fight()
	f.begin(f.spec.attacks[&"spin_kick"], Vector2(4, 0))
	f.brain.seen.vel = Vector2(0, 30)
	@warning_ignore("return_value_discarded")
	f.step(1, Vector2(4, 0), 0.6)
	var ahead: Vector2 = Vector2(4, 13.0 / 60.0 * 6.0)
	assert_almost_eq(f.aim, ahead.normalized(), Vector2(0.001, 0.001))
	assert_almost_eq(f.origin.distance_to(ahead), 1.3, 0.001)


func test_phase_changes_preserve_tracking_and_legacy_freezes_up_front() -> void:
	var f: BossFight = _fight()
	f.moves.phase_entered(f, 2)
	f.begin(f.spec.attacks[&"lunge"], Vector2(8, 0))
	f.brain.seen.vel = Vector2(0, 4)
	@warning_ignore("return_value_discarded")
	f.step(1, Vector2(8, 0), 0.6)
	assert_almost_eq(f.aim, Vector2(8, 19.0 / 15.0).normalized(), Vector2(0.001, 0.001))
	var legacy: BossFight = _fight(false)
	for id: StringName in LOCKS:
		var a: BossAttack = legacy.spec.attacks[id]
		assert_eq(a.lock, a.windup)
		legacy.begin(a, Vector2(2, 0))
		@warning_ignore("return_value_discarded")
		legacy.step(1, Vector2(2, 0), 0.6)
		assert_true(legacy.locked, String(id))


func _before_plant(id: StringName) -> BossFight:
	var f: BossFight = _fight()
	var a: BossAttack = f.spec.attacks[id]
	f.begin(a, Vector2(2, 0))
	f.t = a.windup - a.lock - 1
	return f


func test_pull_only_at_plant_and_the_cone_counts_a_grazing_body() -> void:
	for id: StringName in [&"jab", &"cross", &"hook", &"rivet_punch", &"rivet_burst"]:
		var f: BossFight = _before_plant(id)
		var a: BossAttack = f.attack
		var edge: float = a.range_m + (0.6 if a.shape == BossAttack.Shape.CONE else 0.0)
		var outside: Vector2 = Vector2(edge + 0.01, 0)
		TorqueCover.pull(f, outside, 0.6)
		assert_eq(f.state, BossFight.State.WINDUP, "room to come back before plant")
		@warning_ignore("return_value_discarded")
		f.step(1, Vector2(edge - 0.001, 0), 0.6)
		assert_true(f.locked)
		f = _before_plant(id)
		@warning_ignore("return_value_discarded")
		f.step(1, outside, 0.6)
		assert_eq(f.state, BossFight.State.IDLE, String(id))
		assert_eq(f.ready_at[id], a.length() + a.cooldown, "no instant retry")


func test_cover_can_pull_a_hand_but_never_a_whirl_leap_charge_or_feint() -> void:
	for id: StringName in [&"jab", &"feint", &"wall_kick", &"spin_kick", &"lunge"]:
		var f: BossFight = _before_plant(id)
		f.brain.seen.los_blocked = true
		@warning_ignore("return_value_discarded")
		f.step(1, Vector2(2, 0), 0.6)
		assert_eq(f.locked, id != &"jab", String(id))


func test_cover_after_plant_shields_rivet_without_cancelling_the_blow() -> void:
	var f: BossFight = _before_plant(&"jab")
	var at: Vector2 = Vector2(2, 0)
	assert_eq(f.step(1, at, 0.6), 0.0)
	f.brain.seen.los_blocked = true
	for i: int in f.attack.lock:
		assert_eq(f.step(i + 2, at, 0.6), 0.0)
	assert_eq(f.state, BossFight.State.ACTIVE)
	assert_eq(f.step(20, at, 0.6), 0.0)
	assert_false(f.landed)
	f.brain.seen.los_blocked = false
	assert_eq(f.step(21, at, 0.6), 7.0)
