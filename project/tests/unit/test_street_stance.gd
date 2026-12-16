extends "res://tests/support/acting_fixture.gd"


func test_a_grounded_rest_row_releases_on_the_first_step() -> void:
	for kind: StringName in [&"robot_thug", &"contractor", &"robot_gunner"]:
		var pose: CastCardPose = CastCardPose.new()
		var h: Fighter = _member(kind)
		assert_eq(pose.stance(h, _arena, -1), -1)
		_arena.tick += 4
		assert_eq(pose.stance(h, _arena, -1), 3)
		assert_eq(pose.stance(h, _arena, 0), 0)
		h.pos.x += 0.035
		_arena.tick += 1
		assert_eq(pose.stance(h, _arena, -1), -1)
		_arena.tick += 4
		assert_eq(pose.stance(h, _arena, -1), 3)
		h.hp = 0.0
		assert_eq(pose.stance(h, _arena, -1), -1)


func test_timing_only_and_boss_adds_keep_their_ordinary_stance() -> void:
	var h: Fighter = _member(&"robot_gunner")
	var pose: CastCardPose = CastCardPose.new()
	assert_eq(pose.stance(h, _arena, -1), -1)
	_arena.tick += 9
	assert_eq(pose.stance(h, _arena, -1), 3)
	LaunchArgs.parse(["--acting-n42=timing"])
	assert_eq(pose.stance(h, _arena, -1), -1)
	LaunchArgs.parse(["--acting-n42=shape"])
	assert_eq(pose.stance(h, _arena, -1), 3)
	_arena.note_roster(&"gauntlet", [GauntletComposer.BOSS])
	assert_eq(pose.stance(h, _arena, -1), -1)


func test_repeated_card_keeps_shadow_and_original_transform() -> void:
	var card: CastFarCard = autofree(CastFarCard.new())
	var shadow: CardContactShadow = CardContactShadow.mount(card)
	card.texture = GradientTexture2D.new()
	card.transform = Transform2D(0.3, Vector2(63, 144))
	shadow.follow(card, Vector2(56, 120))
	var base: Transform2D = card.transform
	var under: Transform2D = shadow.transform
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"robot_gunner"
	beat.facing = Vector2.RIGHT
	beat.tell = 2
	beat.hurt_age = 80
	for i: int in 6:
		beat.draw_card(card, true, true)
		assert_ne(card.transform, base)
		assert_almost_eq(shadow.global_position, Vector2(56, 120), Vector2.ONE * 0.001)
		beat.restore()
		assert_eq(shadow.transform, under)
		assert_eq(card.transform, base)


func test_a_second_action_can_end_flinch_but_never_erase_a_new_hit() -> void:
	var pose: CastCardPose = CastCardPose.new()
	var h: Fighter = _member(&"contractor")
	var mind: SquadMind = _arena.squad_ai.mind_for(h)
	h.hurt_tick = 3555
	_arena.tick = 3555
	assert_eq(pose.stance(h, _arena, 1), 1)
	assert_false(pose.resumed)
	_arena.tick = 3562
	mind.stun_until = 3563
	assert_eq(pose.stance(h, _arena, 1), 1)
	assert_false(pose.resumed)
	mind.stun_until = 0
	assert_eq(pose.stance(h, _arena, 1), 1)
	assert_true(pose.resumed)
	_arena.tick += 1
	mind.agent.shot_tick = _arena.tick
	assert_eq(pose.stance(h, _arena, 2), 2)
	assert_true(pose.resumed)
	h.hurt_tick = _arena.tick
	assert_eq(pose.stance(h, _arena, 2), 2)
	assert_false(pose.resumed)


func test_a_registered_support_already_includes_the_mirror() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.flip_h = true
	var loaded: Vector2 = Vector2(-14, 23)
	card.set_meta(&"contact_sole", loaded)
	assert_eq(StreetBuild.sole(card, null), loaded)
	card.remove_meta(&"contact_sole")
	assert_eq(StreetBuild.sole(card, null), Vector2.ZERO)


func test_reduced_motion_quiets_jolt_without_hiding_the_card() -> void:
	var host: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	host.arena = _arena
	host.add_child(host.deaths)
	var card: CastFarCard = CastFarCard.new()
	host.add_child(card)
	card._fighter = _member(&"robot_gunner")
	card._jolt_age = 2
	card._jolt_blow = Vector2.RIGHT
	LaunchArgs.parse(["--acting-n42=on", "--reduced-motion"])
	card.settle_jolt()
	assert_eq(card.transform, Transform2D.IDENTITY)
	assert_true(card.visible)
	assert_eq(card._jolt_age, -1)
	LaunchArgs.parse(["--acting-n42=off", "--reduced-motion"])
	card._jolt_age = 2
	assert_false(StreetPerformance.quiet(card._fighter, _arena))


func test_reduced_motion_preserves_pouncer_cue_and_the_actual_leap() -> void:
	LaunchArgs.parse(["--acting-n42=on", "--new-foes=on", "--reduced-motion"])
	var h: Fighter = _member(NewFoes.POUNCER)
	assert_true(StreetPerformance.quiet(h, _arena))
	var brain: PouncerBrain = NewFoes.brain_for(_arena, h) as PouncerBrain
	brain.pose = NewFoeBrain.TELL_A
	brain.phase = PouncerBrain.P_LEAP
	brain.began = 80
	brain.until = 100
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.setup(NewFoes.POUNCER)
	card._quiet = StreetPerformance.quiet(h, _arena)
	assert_eq(card.lock_shake(brain, 99), 0.0)
	assert_eq(card.row_of(h, brain, 99, false), 4)
	assert_gt(card.lift_px(brain, 90), 0.0)
	_arena.wave_live = false
	assert_false(StreetPerformance.quiet(h, _arena))


func _action_card() -> Sprite2D:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.name = &"head_card"
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/contractor_attack.png")
	card.centered = false
	card.offset = Vector2(-160, -224)
	card.hframes = 5
	card.vframes = 4
	return card


func test_contractor_keeps_both_boot_marks_on_the_same_line_across_rows() -> void:
	var card: Sprite2D = _action_card()
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"contractor"
	beat.tell = 4
	beat.moving = true
	for row: int in 4:
		card.frame_coords = Vector2i(1, row)
		card.flip_h = false
		assert_eq(StreetBuild.rest_x(card, beat), 30.0)
		card.flip_h = true
		assert_eq(StreetBuild.rest_x(card, beat), -30.0)
		StreetBuild.trim(card)
		assert_false(card.region_enabled)


func test_edge_trim_keeps_the_ink_in_place_and_releases_on_texture_change() -> void:
	var card: Sprite2D = _action_card()
	var base: Vector2 = card.offset
	for col: int in range(2, 5):
		card.frame_coords = Vector2i(col, 1)
		for mirror: bool in [true, false]:
			card.flip_h = mirror
			StreetBuild.trim(card)
			assert_true(card.region_enabled)
			assert_eq(card.region_rect.position.x, 20.0 * (col + 1))
			assert_eq(card.region_rect.size, Vector2(1500, 1024))
			assert_eq(card.offset.x, -160.0 if mirror else -140.0)
			assert_eq(card.frame_coords, Vector2i(col, 1))
			StreetBuild.untrim(card)
			assert_eq(card.offset, base)
			assert_false(card.region_enabled)
	StreetBuild.trim(card)
	card.texture = GradientTexture2D.new()
	assert_eq(card.offset, base)
	assert_eq(card.region_rect, Rect2())
	assert_false(card.region_enabled)
	assert_false(card.has_meta(StreetBuild.TRIM))


func test_interrupted_pose_hands_the_exact_active_region_to_the_next_owner() -> void:
	var h: Fighter = _member(&"contractor")
	var card: Sprite2D = _action_card()
	card.frame_coords = Vector2i(2, 1)
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	_cast._drawn[h] = beat
	beat.kind = h.archetype
	beat.draw_card(card, true, true)
	assert_true(card.region_enabled)
	_cast.restore()
	assert_false(card.region_enabled)
	beat.draw_card(card, true, true)
	h.hp = 0.0
	_cast.restore()
	var copy: Sprite2D = autofree(GibCut._copy(card))
	assert_true(copy.region_enabled)
	assert_eq(copy.region_rect, card.region_rect)
	assert_eq(copy.frame_coords, card.frame_coords)
	assert_eq(copy.flip_h, card.flip_h)
	assert_eq(copy.offset, card.offset)
