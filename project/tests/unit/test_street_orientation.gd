extends "res://tests/support/acting_fixture.gd"


func test_flat_machine_spawns_plant_at_the_new_world_point_before_any_step() -> void:
	var previous: ViewMode = ViewMode.shared()
	ViewMode.select("top")
	var host: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	host.arena = _arena
	host.add_child(host.deaths)
	for kind: StringName in [&"robot_thug", &"robot_gunner", &"shield_robot", &"sentry_turret"]:
		var h: Fighter = _member(kind)
		h.pos = Vector2(63.0, -89.0)
		h.facing = Vector2(-1, 1).normalized()
		host._pose_fighter(h, 0)
		var rig: CutRig = host.rig_for(h.id)
		for foot: RigLimbs in rig.sides:
			assert_lt(foot.foot_w.distance_to(rig.global_position), 42.0)
			assert_lt(foot.foot.global_position.distance_to(rig.global_position), 42.0)
			assert_false(foot.stepping)
			assert_eq(foot.foot_w, foot.foot_from)
		assert_eq(rig.t_alive, 0.0)
	ViewMode._shared = previous


func test_flat_spawn_fix_does_not_move_a_boss_add_or_an_ordinary_control() -> void:
	var previous: ViewMode = ViewMode.shared()
	ViewMode.select("top")
	var h: Fighter = _member(&"robot_gunner")
	var rig: CutRig = RobotRigSpares.build(self, h.archetype)
	autoqfree(rig)
	var start: Vector2 = rig.sides[0].foot_w
	rig.position = Vector2(1024, 786)
	for flag: String in ["--acting-n42=off", "--acting-n42=timing"]:
		LaunchArgs.parse([flag])
		StreetPerformance.start_flat_robot(rig, h, _arena)
		assert_eq(rig.sides[0].foot_w, start)
	LaunchArgs.parse(["--acting-n42=on"])
	_arena.note_roster(&"gauntlet", [GauntletComposer.BOSS])
	StreetPerformance.start_flat_robot(rig, h, _arena)
	assert_eq(rig.sides[0].foot_w, start)
	ViewMode._shared = previous


func test_a_resumed_action_faces_the_commitment_despite_the_last_head_shake() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/contractor_attack.png")
	card.centered = false
	card.hframes = 5
	card.vframes = 4
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"contractor"
	beat.facing = Vector2(-0.996, -0.084)
	for age: int in range(-1, 4):
		beat.hurt_age = 8 + age
		beat.shot_age = age
		beat.tell = maxi(0, -age)
		var initial: Vector2i = Vector2i(2 if age % 2 == 0 else 3, 0)
		card.frame_coords = initial
		card.flip_h = false
		beat.draw_card(card, true, true)
		assert_eq(card.frame_coords, Vector2i(2, clampi(age + 1, 0, 2)))
		assert_true(card.flip_h)
		beat.restore()
		assert_eq(card.frame_coords, initial)
		assert_false(card.flip_h)
	beat.facing = Vector2.UP
	beat.draw_card(card, true, true)
	assert_eq(card.frame_coords, Vector2i(4, 2))
	assert_false(card.flip_h)


func test_patrol_shot_cannot_change_a_pinned_support_drawing() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	var path: String = StreetWalkerCards.DIR + "p55/" + StreetCopWalk.EIGHT
	card.texture = StreetStrips.get_tex(path)
	card.hframes = 5
	card.vframes = 8
	card.frame_coords = Vector2i(1, 4)
	card.set_meta(&"contact_sole", Vector2(32, 90))
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"patrol_cop"
	beat.shot_age = 0
	StreetBeats.sequence(card, beat)
	assert_eq(card.frame_coords.y, 4)
	card.remove_meta(&"contact_sole")
	StreetBeats.sequence(card, beat)
	assert_eq(card.frame_coords.y, 0)


func _walking_patrol(pitch: String, column: int, mirror: bool) -> Sprite2D:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + pitch + "/" + StreetCopWalk.EIGHT)
	card.centered = false
	card.offset = Vector2(-120, -224)
	card.hframes = 5
	card.vframes = 8
	card.frame_coords = Vector2i(column, 6)
	card.flip_h = mirror
	return card


func _waiting() -> StreetPerformancePose:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"patrol_cop"
	beat.hurt_age = 100
	beat.shot_age = -1
	beat.still = StreetStand.SETTLE
	return beat


func test_a_stopped_patrol_retains_the_facing_and_returns_the_exact_step() -> void:
	for pitch: String in ["p55", "p70"]:
		for column: int in [1, 2, 3]:
			for mirror: bool in [true, false]:
				var card: Sprite2D = _walking_patrol(pitch, column, mirror)
				var sheet: Texture2D = card.texture
				var beat: StreetPerformancePose = _waiting()
				beat.draw_card(card, true, true)
				assert_eq(card.texture.resource_path.get_file(), StreetCopWalk.FOUR)
				assert_eq(card.vframes, 4)
				assert_eq(card.frame_coords, Vector2i(column, 1))
				assert_eq(card.flip_h, mirror)
				beat.restore()
				assert_same(card.texture, sheet)
				assert_eq(card.vframes, 8)
				assert_eq(card.frame_coords, Vector2i(column, 6))
				assert_eq(card.offset, Vector2(-120, -224))


func test_patrol_leaving_a_stand_does_not_change_the_live_support_record() -> void:
	var card: Sprite2D = _walking_patrol("p55", 2, false)
	var point: Vector2 = Vector2(-40, 14)
	card.set_meta(&"contact_sole", point)
	var beat: StreetPerformancePose = _waiting()
	beat.draw_card(card, false, true)
	assert_eq(card.vframes, 8)
	beat.restore()
	beat.moving = true
	beat.draw_card(card, true, true)
	assert_eq(card.vframes, 8)
	beat.restore()
	beat.moving = false
	for age: int in [6, 18, 19, 23]:
		beat.hurt_age = age
		beat.draw_card(card, true, true)
		assert_eq(card.vframes, 8)
		beat.restore()
	beat.hurt_age = 24
	beat.draw_card(card, true, true)
	assert_eq(card.vframes, 4)
	var planted: Vector2 = card.get_meta(&"contact_sole")
	assert_eq(planted, point)
	beat.restore()
	planted = card.get_meta(&"contact_sole")
	assert_eq(planted, point)


func test_standing_warning_mirrors_with_the_art_and_keeps_its_original_time() -> void:
	for mirror: bool in [true, false]:
		var card: Sprite2D = _walking_patrol("p55", 2, mirror)
		CopAimGlint.place(card, true, false)
		var glint: CopAimGlint = card.get_node(CopAimGlint.MOUNT)
		var at: Vector2 = glint.position
		var beat: StreetPerformancePose = _waiting()
		beat.tell = 4
		beat.draw_card(card, true, true)
		assert_true(glint.visible)
		assert_eq(glint.position.x - card.offset.x, 22.0 if mirror else 162.0)
		beat.restore()
		assert_eq(glint.position, at)
		CopAimGlint.place(card, false, false)
		beat.draw_card(card, true, true)
		assert_false(glint.visible)
		beat.restore()


func test_foreshortened_patrol_facing_along_the_view_keeps_its_live_outline() -> void:
	for pitch: String in ["p55", "p70"]:
		for column: int in [0, 4]:
			var card: Sprite2D = _walking_patrol(pitch, column, false)
			var beat: StreetPerformancePose = _waiting()
			beat.draw_card(card, true, true)
			assert_eq(card.vframes, 8)
			assert_eq(card.frame_coords, Vector2i(column, 6))
			beat.restore()
