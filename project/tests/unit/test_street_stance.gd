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
