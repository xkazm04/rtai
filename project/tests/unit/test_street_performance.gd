extends "res://tests/support/acting_fixture.gd"


func test_boss_wave_and_overlapping_boss_exclude_the_whole_street() -> void:
	assert_true(_cast.regular())
	_arena.note_roster(&"gauntlet", [&"patrol_cop", GauntletComposer.BOSS])
	assert_false(_cast.regular())
	_arena.note_roster(&"gauntlet", [&"contractor"])
	assert_false(_cast.regular())
	_arena.wave_live = false
	assert_false(_cast.regular())


func test_departing_actor_and_outside_cast_never_take_a_new_pose() -> void:
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 7.0)
	h.archetype = &"contractor"
	assert_false(_cast.takes(h))
	h = _member(&"contractor")
	assert_true(_cast.takes(h))
	h.brain_owned = true
	assert_false(_cast.takes(h))
	h.brain_owned = false
	h.hp = 0.0
	assert_false(_cast.takes(h))


func test_release_art_is_reserved_for_the_action() -> void:
	assert_eq(StreetBeats.release_row(12, -1, 0), 0)
	assert_eq(StreetBeats.release_row(1, -1, 1), 0)
	assert_eq(StreetBeats.release_row(0, 0, 2), 1)
	assert_eq(StreetBeats.release_row(0, 1, 3), 2)
	assert_eq(StreetBeats.release_row(0, 5, 3), 3)


func test_pose_is_pivoted_at_the_loaded_sole_under_mirroring() -> void:
	var base: Transform2D = Transform2D(0.13, Vector2(0.3, 0.23), 0.18, Vector2(24, 120))
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	for kind: StringName in StreetPerformance.LEADS:
		beat.kind = kind
		for side: int in [-1, 1]:
			beat.facing = Vector2(side, 0)
			var sole: Vector2 = Vector2(side * 32, -11)
			var result: Transform2D = StreetPerformancePose.pivot(
				base, StreetBuild.stance(beat), sole
			)
			assert_almost_eq(result * sole, base * sole, Vector2.ONE * 0.001)
			assert_gt(result.determinant(), 0.0)


func test_reduced_motion_keeps_a_still_outline() -> void:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"contractor"
	beat.hurt_age = 2
	beat.tell = 1
	beat.calm = true
	assert_eq(StreetBeats.lean(beat), Transform2D.IDENTITY)
	beat.calm = false
	assert_ne(StreetBeats.lean(beat), Transform2D.IDENTITY)


func test_sustained_pressure_is_counted_by_tick_without_a_new_simulation_clock() -> void:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 7.0)
	h.archetype = &"robot_gunner"
	for i: int in 10:
		_arena.tick = i
		beat.read(h, _arena, false)
		beat.read(h, _arena, false)
	assert_eq(beat.still, 10)
	_arena.tick += 1
	h.pos.x += 0.2
	beat.read(h, _arena, false)
	assert_eq(beat.still, 0)
	assert_true(beat.moving)


func test_claw_holds_until_due_and_retracts_in_two_stages() -> void:
	var h: Fighter = _member(&"robot_thug")
	var agent: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	h.swing_tick = 8
	h.swing_left = 1
	h.facing = Vector2.DOWN
	_arena.tick = h.swing_tick + agent.arch.telegraph_ticks - 1
	assert_eq(FoeThugCardView.attack_row(h, _arena), 0)
	h.swing_left = 0
	agent.state = EnemyAgent.State.FIRE
	for expected: int in [1, 1, 2, 2, 2, 3, 3, -1]:
		_arena.tick += 1
		assert_eq(FoeThugCardView.attack_row(h, _arena), expected)
		agent.state = EnemyAgent.State.RECOVER
		agent.cooldown = 10


func test_a_dropped_token_never_invents_a_swing_later() -> void:
	var h: Fighter = _member(&"robot_thug")
	var agent: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	h.swing_tick = 3
	h.swing_left = 0
	agent.state = EnemyAgent.State.ENGAGE
	agent.token = false
	agent.cooldown = 0
	_arena.tick = h.swing_tick + agent.arch.telegraph_ticks
	for i: int in CastCardPose.RECOVERY_TICKS + 1:
		assert_eq(FoeThugCardView.attack_row(h, _arena), -1)
		_arena.tick += 1


func test_new_impact_can_cut_short_a_committed_recovery() -> void:
	var h: Fighter = _member(&"robot_thug")
	var agent: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	h.swing_tick = 10
	agent.shot_tick = h.swing_tick + agent.arch.telegraph_ticks
	_arena.tick = agent.shot_tick + 1
	assert_eq(FoeThugCardView.attack_row(h, _arena), 1)
	h.hurt_tick = _arena.tick
	assert_eq(FoeThugCardView.attack_row(h, _arena), -1)


func test_off_or_outside_a_wave_preserves_the_original_swing() -> void:
	var h: Fighter = _member(&"robot_thug")
	h.swing_tick = 2
	_arena.tick = h.swing_tick + _arena.squad_ai.mind_for(h).agent.arch.telegraph_ticks
	LaunchArgs.parse(["--acting-n42=off"])
	assert_eq(FoeThugCardView.attack_row(h, _arena), 2)
	LaunchArgs.parse(["--acting-n42=shape"])
	assert_eq(FoeThugCardView.attack_row(h, _arena), 2)
	LaunchArgs.parse(["--acting-n42=timing"])
	assert_eq(FoeThugCardView.attack_row(h, _arena), -1)
	_arena.wave_live = false
	assert_eq(FoeThugCardView.attack_row(h, _arena), 2)


func test_lethal_tick_keeps_the_last_drawing_and_identity() -> void:
	var h: Fighter = _member(&"contractor")
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = GradientTexture2D.new()
	card.hframes = 5
	card.vframes = 4
	card.flip_h = true
	card.frame_coords = Vector2i(1, 2)
	beat.kind = h.archetype
	beat.facing = Vector2.LEFT
	beat.hurt_age = 70
	beat.tell = 1
	beat.draw_card(card, true, true)
	_cast._drawn[h] = beat
	var last: Transform2D = card.global_transform
	assert_ne(last, Transform2D.IDENTITY)
	h.hp = 0.0
	_cast.restore()
	assert_eq(card.global_transform, last)
	assert_eq(card.frame_coords, Vector2i(1, 2))
	assert_true(card.flip_h)
	assert_same(_cast._drawn[h], beat)


func test_gunner_rest_correction_is_local_and_never_steals_the_action() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/robot_gunner_attack.png")
	card.hframes = 5
	card.vframes = 4
	card.frame_coords = Vector2i(3, 3)
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"robot_gunner"
	beat.shot_age = -1
	assert_eq(StreetBuild.rest_x(card, beat), -12.0)
	card.flip_h = true
	assert_eq(StreetBuild.rest_x(card, beat), 12.0)
	beat.shot_age = 4
	assert_eq(StreetBuild.rest_x(card, beat), 0.0)
	beat.shot_age = -1
	card.frame_coords.y = 1
	assert_eq(StreetBuild.rest_x(card, beat), 0.0)
	card.frame_coords.y = 3
	beat.moving = true
	assert_eq(StreetBuild.rest_x(card, beat), 0.0)


func test_side_reach_folds_for_three_ticks_before_contact_and_never_after_cancellation() -> void:
	var h: Fighter = _member(&"robot_thug")
	var agent: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	h.swing_tick = 8
	for signum: int in [-1, 1]:
		h.facing = Vector2(signum, 0)
		for left: int in [4, 3, 2, 1]:
			h.swing_left = left
			_arena.tick = h.swing_tick + agent.arch.telegraph_ticks - left
			assert_eq(FoeThugCardView.attack_row(h, _arena), 0 if left > 3 else 3)
		h.swing_left = 0
		_arena.tick += 1
		agent.state = EnemyAgent.State.ENGAGE
		agent.cooldown = 0
		assert_eq(FoeThugCardView.attack_row(h, _arena), -1)
