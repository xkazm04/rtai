extends GutTest


func test_lunge_passes_through_the_same_sole_in_both_profiles() -> void:
	for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		var move: KronkTransfer = KronkTransfer.new()
		move.step(KronkLegPose.LUNGE, Vector2.ZERO, dir, 6, 1)
		move.step(&"", dir * 0.1, dir, 6, 1)
		assert_eq(move.age, 0)
		move.step(&"", dir * 0.2, dir, 6, KronkTransfer.PASS)
		assert_eq(move.frame(6), 0)
		var walk: Vector2 = dir * 194.0 * 2.0 + Vector2.DOWN * 518.0
		var goal: Vector2 = dir * 209.0 * 2.0 + Vector2.DOWN * 516.0
		var landing: Vector2 = walk + move.anchor(dir * 0.2, 2.0) + KronkDraw.px(dir * 0.2)
		assert_almost_eq(landing, goal, Vector2.ONE * 0.001)
		move.step(&"", dir * 0.3, dir, 7, 8)
		assert_eq(move.age, KronkTransfer.END)
		assert_eq(move.frame(7), 1)


func test_break_interrupts_the_recovery_on_its_first_tick() -> void:
	var move: KronkTransfer = KronkTransfer.new()
	for pose: StringName in [KronkLegPose.WIDE, &"", &""]:
		move.step(pose, Vector2.ZERO, Vector2.RIGHT, 5, 1)
	assert_eq(move.age, 1)
	move.step(KronkLegPose.KNEEL, Vector2.ZERO, Vector2.RIGHT, 5, 1)
	assert_eq(move.age, KronkTransfer.END)
	assert_eq(move.frame(5), 5)
	move.step(&"", Vector2.ZERO, Vector2.RIGHT, 5, 1)
	assert_eq(move.age, KronkTransfer.END)


func test_turn_resets_the_mirrored_contact() -> void:
	var move: KronkTransfer = KronkTransfer.new()
	move.step(KronkLegPose.WIDE, Vector2.ZERO, Vector2.LEFT, 2, 1)
	move.step(&"", Vector2.ZERO, Vector2.RIGHT, 2, 1)
	assert_eq(move.frame(2), 2)
	assert_eq(move.age, KronkTransfer.END)
