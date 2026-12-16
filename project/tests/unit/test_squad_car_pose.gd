extends GutTest
## Pose samples use the current feet, even when a whole frame of the catch was skipped.

const CAR: Rect2 = Rect2(-2.3, -0.95, 4.6, 1.9)
const HEIGHT: float = 1.7 * SimConst.PX_PER_M

var officer: Fighter
var pose: SquadCarBrace
var leave: SquadCarBreak.Exit


func before_each() -> void:
	LaunchArgs.parse(["--n41=on"])
	officer = Fighter.new()
	officer.pos = Vector2(-1.3, -1.7)
	officer.facing = Vector2.DOWN
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = StreetStrips.get_tex(SquadCarPose.P70)
	card.hframes = RigHeadCard.FRAMES
	card.centered = false
	card.region_enabled = true
	pose = SquadCarBrace.new()
	card.add_child(pose)
	leave = SquadCarBreak.Exit.new()
	leave.face = Vector2.DOWN
	leave.side = Vector2.LEFT
	leave.post = CAR


func after_each() -> void:
	LaunchArgs.parse()


func _lean(age: int) -> float:
	pose.settle(officer, CAR, age, leave, HEIGHT)
	return pose._chest.dot(leave.face)


func test_the_catch_starts_at_the_brace_and_recovers_over_the_moving_feet() -> void:
	pose.settle(officer, CAR, 11, null, HEIGHT)
	var start: float = pose._chest.dot(leave.face)
	assert_almost_eq(_lean(0), start, 0.001)
	pose.sill = Transform2D(0.0, Vector2(0.24, 0.0))
	pose.settle(officer, CAR, 2, leave, HEIGHT)
	assert_eq(pose._arms.z_index, RenderLayers.z(&"vehicles") + 1)
	var through: float = _lean(7)
	assert_eq(pose._arms.z_index, RenderLayers.z(&"actors") + 1)
	assert_eq(pose._grip, 0.0)
	assert_gt(through, start)
	officer.pos += Vector2.LEFT * 0.4
	var before: Vector2 = officer.pos
	assert_lt(_lean(SquadCarBreak.CATCH_TICKS), start)
	assert_true(pose.global_position.is_equal_approx(before * SimConst.PX_PER_M))
	assert_eq(officer.pos, before)
	assert_eq(officer.facing, Vector2.DOWN)
	assert_almost_eq(_lean(7), through, 0.001)


func test_the_two_hands_shield_on_a_wreck_instead_of_diving_through_a_live_fire() -> void:
	pose.wrecked = true
	var start: float = _lean(0)
	assert_lt(_lean(7), start)
	assert_eq(pose._stumble, 0.0)
	assert_gt(pose._jerk, 0.9)


func test_the_partner_turns_late_while_both_already_move() -> void:
	leave.paired = true
	var early: float = _lean(3)
	leave.side = Vector2.RIGHT
	assert_lt(_lean(3), early)
	officer.pos = Vector2(1.45, -1.7)
	pose.settle(officer, CAR, 7, leave, HEIGHT)
	assert_true(pose.global_position.is_equal_approx(officer.pos * SimConst.PX_PER_M))
	assert_gt(pose._stumble, 0.0)
	assert_eq((pose.get_parent() as Sprite2D).frame, RigHeadCard.frame_of(PI).x)


func test_the_nearer_hand_drops_through_then_rises_to_shield_the_face_on_a_wreck() -> void:
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		leave.side = side
		pose.wrecked = false
		pose.settle(officer, CAR, 12, null, HEIGHT)
		var inner: float = -side.x
		var sill: Vector2 = pose._hand(inner)
		pose.settle(officer, CAR, 7, leave, HEIGHT)
		assert_eq(pose._brace_hand, inner)
		assert_gte(pose._hand(inner).y - sill.y, 0.4 - 0.0001, "40 cm plus the pitch lift")
		var free: Vector2 = pose._hand(-inner)
		assert_gt((free - pose._chest).dot(side), 0.6)
		pose.wrecked = true
		pose.settle(officer, CAR, 7, leave, HEIGHT)
		assert_lt(pose._hand(inner).y, pose._chest.y)
		assert_gt(pose._hand(-inner).y, pose._chest.y)


func test_the_replacement_restores_the_original_even_if_a_second_pose_never_arrives() -> void:
	var source: Sprite2D = Sprite2D.new()
	add_child_autofree(source)
	source.self_modulate = Color(0.7, 0.8, 0.9, 0.4)
	var view: SquadCarPose = SquadCarPose.new()
	view.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(view)
	var stand_in: Sprite2D = view._replace(source)
	assert_true(stand_in.visible)
	assert_eq(source.self_modulate, Color(0.7, 0.8, 0.9, 0.4))
	view._restore()
	assert_false(stand_in.visible)
	assert_eq(source.self_modulate, Color(0.7, 0.8, 0.9, 0.4))
	assert_true(view._hidden.is_empty())
	assert_same(view._replace(source), stand_in)
	view._restore()


func test_a_burst_crossing_the_stand_tick_never_flashes_the_brace_between_shots() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var mind: SquadMind = SquadMind.new(officer, roster.archetype(&"patrol_cop"))
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	var stand: int = 145
	mind.agent.shot_tick = 131
	officer.burst_left = 1
	for tick: int in [145, 146]:
		arena.tick = tick
		assert_true(SquadCarPose._busy(officer, arena, mind))
	assert_eq(officer.burst_left, 1)
	assert_eq(mind.agent.shot_tick, 131)
	mind.agent.shot_tick = 147
	officer.burst_left = 0
	arena.tick = 151
	assert_true(SquadCarPose._busy(officer, arena, mind))
	arena.tick += 1
	assert_false(SquadCarPose._busy(officer, arena, mind))
	assert_eq(SquadCarPose._settling(officer, arena.tick, stand, mind), 0)
	assert_eq(SquadCarPose._settling(officer, 159, stand, mind), SquadCarPose.DUCK_TICKS)


func test_a_profile_sweeps_the_free_hand_back_without_passing_over_the_cap() -> void:
	var box: Rect2 = SquadCarBoxes.of(Vector2.ZERO, Vector2.UP)
	leave.post = box
	for face: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		leave.face = face
		officer.pos = -face * 1.65
		officer.facing = face
		for side: Vector2 in [Vector2.UP, Vector2.DOWN]:
			leave.side = side
			for danger: bool in [true, false]:
				pose.wrecked = danger
				pose.settle(officer, box, 7, leave, HEIGHT)
				var free: Vector2 = pose._hand(-pose._brace_hand)
				var delta: Vector2 = free - pose._chest
				assert_lt(delta.dot(face), -0.6)
				assert_gt(delta.y, -0.10)
				assert_eq(officer.facing, face)


func test_a_blocked_officer_pulls_the_outside_hand_alongside_the_ribs() -> void:
	var start: Vector2 = officer.pos
	for danger: bool in [true, false]:
		pose.wrecked = danger
		pose.blocked = false
		pose.settle(officer, CAR, 7, leave, HEIGHT)
		var wide: float = pose._hand(-pose._brace_hand).distance_to(pose._chest)
		pose.blocked = true
		pose.settle(officer, CAR, 7, leave, HEIGHT)
		var held: float = pose._hand(-pose._brace_hand).distance_to(pose._chest)
		assert_lt(held, wide * 0.45)
	assert_eq(officer.pos, start)


func test_the_last_round_owns_a_catch_that_started_inside_the_volley() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var mind: SquadMind = SquadMind.new(officer, roster.archetype(&"patrol_cop"))
	leave.tick = 570
	mind.agent.shot_tick = 573
	assert_gt(SquadCarPose._free_tick(officer, mind), leave.tick)
	mind.agent.shot_tick = 565
	assert_eq(SquadCarPose._free_tick(officer, mind), leave.tick)
	officer.hurt_tick = 551
	assert_gt(SquadCarPose._free_tick(officer, mind), leave.tick)
	assert_eq(SquadCarPose._settling(officer, 578, leave.tick, mind), 6)


func test_two_officers_at_the_same_end_do_not_both_wait_to_look() -> void:
	var far: SquadCarBreak.Exit = SquadCarBreak.Exit.new()
	far.side = Vector2.RIGHT
	far.face = Vector2.LEFT
	far.release = Vector2(2.92, -0.31)
	leave.side = Vector2.RIGHT
	leave.release = Vector2(1.15, -1.94)
	leave.notice(far)
	far.notice(leave)
	officer.pos = leave.release
	pose.settle(officer, CAR, 3, leave, HEIGHT)
	assert_gt(pose._stumble, 0.0)
	officer.pos = far.release
	pose.settle(officer, CAR, 3, far, HEIGHT)
	assert_eq(pose._stumble, 0.0)
	assert_eq(far.peer, -leave.peer)
