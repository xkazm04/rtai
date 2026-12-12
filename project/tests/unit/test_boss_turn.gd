extends GutTest
## Bosses turn (BossTurn, docs/bosses/brain.md "Turning"): under --boss-brain a boss turns toward
## Rivet at brain.turn_dps, a blow starts only with Rivet inside the face cone, a snap row aims
## anywhere, a tell's aim stays put after its lock, and with the flag off nothing turns.

var _fight: BossFight


func before_each() -> void:
	_fight = _make(&"kronk")


func _make(boss: StringName, turn_dps: float = 90.0) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(boss)
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	f.start()
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"turn_test"))
	f.spec.brain = {"turn_dps": turn_dps, "face_deg": 30.0, "keep_m": 3.0}
	f.body.facing = Vector2.RIGHT
	return f


func _step_deg(rate: float) -> float:
	return rate * SimClock.TICK_DT


func test_a_turn_is_capped_at_the_rate_per_tick() -> void:
	BossTurn.face(_fight, Vector2.UP)
	var swept: float = rad_to_deg(absf(Vector2.RIGHT.angle_to(_fight.body.facing)))
	assert_almost_eq(swept, _step_deg(90.0), 0.01)
	for i: int in 59:
		BossTurn.face(_fight, Vector2.UP)
	assert_almost_eq(
		_fight.body.facing.dot(Vector2.UP), 1.0, 0.001, "90 deg/s: a quarter turn in 1 s"
	)


func test_without_the_flag_or_a_rate_facing_snaps() -> void:
	_fight.brain = null
	BossTurn.face(_fight, Vector2.UP)
	assert_eq(_fight.body.facing, Vector2.UP)
	assert_false(BossTurn.turning(_fight, Vector2.LEFT))
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"turn_test"))
	_fight.spec.brain = {}
	BossTurn.face(_fight, Vector2.DOWN)
	assert_eq(_fight.body.facing, Vector2.DOWN, "no turn_dps: as today")


func test_a_blow_starts_only_with_rivet_inside_the_cone() -> void:
	assert_false(BossTurn.turning(_fight, Vector2.RIGHT.rotated(deg_to_rad(25.0))))
	assert_true(BossTurn.turning(_fight, Vector2.RIGHT.rotated(deg_to_rad(35.0))))


func test_the_tell_aims_at_rivet_inside_the_cone_and_only_turns_outside_it() -> void:
	var a: BossAttack = _fight.spec.attacks[&"claw_jab"]
	_fight.begin(a, Vector2(10, 0).rotated(deg_to_rad(20.0)))
	assert_almost_eq(rad_to_deg(Vector2.RIGHT.angle_to(_fight.aim)), 20.0, 0.01, "inside: dead on")
	_fight = _make(&"kronk")
	_fight.begin(a, Vector2(10, 0).rotated(deg_to_rad(120.0)))
	var off: float = rad_to_deg(absf(Vector2.RIGHT.angle_to(_fight.aim)))
	assert_between(off, 0.0, _step_deg(90.0) + 0.01, "outside: a tick's turn, not a snap")


func test_a_snap_row_aims_at_rivet_wherever_he_stands() -> void:
	var a: BossAttack = _fight.spec.attacks[&"claw_back"]
	assert_true(a.snap, "the answer to a Rivet behind")
	_fight.begin(a, Vector2(-10, 0))
	assert_almost_eq(_fight.aim.dot(Vector2.LEFT), 1.0, 0.001)


func test_the_aim_stays_put_after_the_lock() -> void:
	var a: BossAttack = _fight.spec.attacks[&"claw_jab"]
	# n38: inside the jab's reach (Kronk drops a jab whose target is past it before the lock)
	_fight.begin(a, Vector2(5, 0).rotated(deg_to_rad(10.0)))
	var at: Vector2 = Vector2(5, 0).rotated(deg_to_rad(10.0))
	for i: int in a.windup - 1:
		@warning_ignore("return_value_discarded")
		_fight.step(i + 1, at.rotated(deg_to_rad(float(i))), 0.5)
	assert_true(_fight.locked)
	var locked: Vector2 = _fight.aim
	@warning_ignore("return_value_discarded")
	_fight.step(100, Vector2(0, 10), 0.5)
	assert_eq(_fight.aim, locked, "a tell's target is fixed once it locks")


func test_he_holds_the_pick_while_he_turns_unless_the_answer_is_ready() -> void:
	var mover: BossBrainMoves = _fight.brain.mover
	var behind: Vector2 = Vector2.LEFT
	mover.face(_fight, _fight.brain, behind)
	assert_true(mover.dashing(), "turning: no blow starts")
	assert_false(mover.lunging(), "but it is no dash")
	var read: BossRead = BossRead.new()
	read.behind = true
	for i: int in 120:
		_fight.brain.habits.step(read)
	_fight.body.facing = Vector2.RIGHT
	mover.face(_fight, _fight.brain, behind)
	assert_false(mover.dashing(), "Rivet behind long enough: the answer row may start")


func test_every_boss_turns_and_has_one_row_that_answers_a_rivet_behind() -> void:
	for boss: StringName in [&"king", &"kronk", &"krump", &"servo", &"torque"]:
		var spec: BossSpec = BossSpec.shipped(boss)
		assert_gt(BossAttack.opt(spec.brain, "turn_dps", 0.0), 0.0, "%s turns" % boss)
		var rows: Array[StringName] = []
		for id: StringName in spec.attacks:
			var a: BossAttack = spec.attacks[id]
			if a.snap and a.answers.get(BossHabits.BEHIND, 0.0) > 0.0:
				rows.append(id)
		assert_gt(rows.size(), 0, "%s answers a Rivet behind" % boss)


func test_the_kings_car_keeps_its_own_turn_and_the_foot_phases_get_the_table_one() -> void:
	var f: BossFight = _make(&"king")
	f.spec = BossSpec.shipped(&"king")
	var duel: KingDuel = KingDuel.shipped()
	var foot: int = duel.apply(f)
	duel.enter(f, 0)
	assert_false(f.spec.brain.has("turn_dps"), "the car: KingMoves limits it by car.turn_dps")
	duel.enter(f, foot)
	assert_gt(BossAttack.opt(f.spec.brain, "turn_dps", 0.0), 0.0, "on foot: bosses.json's rate")


func test_with_the_flag_off_a_tell_aims_straight_at_rivet_from_any_facing() -> void:
	for boss: StringName in [&"king", &"kronk", &"krump", &"servo", &"torque"]:
		var spec: BossSpec = BossSpec.shipped(boss)
		var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
		f.start()
		assert_null(f.brain, "flag off: no brain")
		f.body.facing = Vector2.RIGHT
		var at: Vector2 = Vector2(-9, 4)
		for id: StringName in spec.attacks:
			f.begin(spec.attacks[id], at)
			assert_almost_eq(f.aim, at.normalized(), Vector2(0.0001, 0.0001), "%s %s" % [boss, id])
			f.body.facing = Vector2.RIGHT
