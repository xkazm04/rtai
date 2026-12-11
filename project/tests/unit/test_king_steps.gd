extends GutTest
## n37 agility: the King's sidestep across a swing and his cut-off run (KingSteps, king.json).

const DT: float = SimClock.TICK_DT


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"king_steps_test"))
	f.start(1)
	f.body.facing = Vector2.RIGHT
	return f


func _idle(f: BossFight, rivet: Vector2) -> void:
	f.state = BossFight.State.IDLE
	f.t += 1
	f.brain.idle(f, rivet)


func test_the_shipped_numbers() -> void:
	var d: KingDuel = KingDuel.shipped()
	assert_eq(BossAttack.opt(BossAttack.opt_object(d.steps, "side"), "m", 0.0), 1.8)
	assert_eq(BossAttack.opt(BossAttack.opt_object(d.steps, "cut"), "mps", 0.0), 15.0)
	var plain: KingSteps = KingSteps.new()
	assert_true(plain.side.is_empty() and plain.cut.is_empty(), "no numbers: no steps")


func test_the_sidestep_goes_across_the_swing_and_a_little_back() -> void:
	var dir: Vector2 = KingSteps.side_dir(Vector2.RIGHT, 1.0, 0.35)
	assert_almost_eq(dir.length(), 1.0, 0.0001)
	assert_lt(dir.x, 0.0, "back from Rivet")
	assert_gt(absf(dir.y), 0.9, "mostly across")
	assert_almost_eq(KingSteps.side_dir(Vector2.RIGHT, -1.0, 0.35).y, -dir.y, 0.0001)


func test_he_sidesteps_a_swing_wound_up_in_his_face_once_per_cooldown() -> void:
	var f: BossFight = _fight()
	var km: KingMoves = f.moves as KingMoves
	var rivet: Vector2 = f.body.pos + Vector2(2.5, 0.0)
	_idle(f, rivet)
	assert_eq(km.steps.sidesteps, 0, "nothing to dodge")
	f.brain.seen.winding = true
	var from: Vector2 = f.body.pos
	_idle(f, rivet)
	assert_eq(km.steps.kind, KingSteps.Kind.SIDE)
	assert_true(f.brain.mover.hold, "no blow mid-step")
	var ticks: int = 1
	while km.steps.left > 0:
		f.brain.seen.winding = true
		_idle(f, rivet)
		ticks += 1
	assert_eq(ticks, 9, "1.8 m at 12 m/s")
	var went: Vector2 = f.body.pos - from
	assert_almost_eq(went.length(), 1.8, 0.01)
	assert_gt(absf(went.y), 1.6, "across the line to Rivet")
	assert_eq(f.state, BossFight.State.IDLE)
	f.brain.seen.winding = true
	_idle(f, rivet)
	assert_eq(km.steps.sidesteps, 1, "the next swing he takes: the step is on its cooldown")


func test_a_swing_out_of_reach_is_not_dodged() -> void:
	var f: BossFight = _fight()
	f.brain.seen.winding = true
	_idle(f, f.body.pos + Vector2(7.0, 0.0))
	assert_eq((f.moves as KingMoves).steps.sidesteps, 0)


func test_the_cut_off_runs_at_where_rivet_will_be() -> void:
	var read: BossRead = BossRead.new()
	read.rel = Vector2(8.0, 0.0)
	read.vel = Vector2(0.0, 6.0)  # circling
	var dir: Vector2 = KingSteps.lead_dir(read, 0.5)
	assert_almost_eq(dir.angle(), Vector2(8.0, 3.0).angle(), 0.0001, "half a second ahead of him")


func test_he_cuts_off_a_circling_rivet() -> void:
	var f: BossFight = _fight()
	var km: KingMoves = f.moves as KingMoves
	var a: float = 0.0
	var rivet: Vector2 = Vector2.ZERO
	for i: int in 400:  # Rivet keeps 8 m off him, circling 90 degrees a second
		a += deg_to_rad(90.0) * DT
		rivet = f.body.pos + Vector2.from_angle(a) * 8.0
		_idle(f, rivet)
		if km.steps.cutoffs > 0:
			break
	assert_eq(km.steps.cutoffs, 1, "the orbit habit counts: he cuts in")
	assert_eq(km.steps.kind, KingSteps.Kind.CUT)
	var tangent: Vector2 = Vector2.from_angle(a + PI * 0.5)
	assert_gt(km.steps.dir.dot(tangent), 0.1, "ahead of him, not at him")
	assert_gt(km.steps.dir.dot((rivet - f.body.pos).normalized()), 0.8)


func test_he_flanks_a_rivet_who_holds_his_guard_up() -> void:
	var f: BossFight = _fight()
	var km: KingMoves = f.moves as KingMoves
	var rivet: Vector2 = f.body.pos + Vector2(2.5, 0.0)
	for i: int in 120:  # the guard stays up: the turtle habit comes to count
		f.brain.seen.guarding = true
		_idle(f, rivet)
		if km.steps.flanks > 0:
			break
	assert_eq(km.steps.flanks, 1, "he does not hammer a shut guard: he goes round it")
	assert_eq(km.steps.kind, KingSteps.Kind.SIDE)
	assert_gt(km.steps.dir.dot(Vector2.RIGHT), 0.0, "across and a little in, round him")
	assert_gt(absf(km.steps.dir.y), 0.9)
	assert_eq(km.steps.sidesteps, 0)
