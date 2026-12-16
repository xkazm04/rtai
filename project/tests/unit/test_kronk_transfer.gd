extends GutTest


func after_each() -> void:
	BossArtN40.forced = -1
	BossPoseFlag.forced = -1


func test_lunge_passes_through_the_same_sole_in_both_profiles() -> void:
	for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		var move: KronkTransfer = KronkTransfer.new()
		move.step(KronkLegPose.LUNGE, Vector2.ZERO, dir, 6, 1)
		var goal: Vector2 = dir * 128.0 + Vector2.DOWN * 72.0
		for i: int in KronkTransfer.PASS + 1:
			var at: Vector2 = dir * (0.03 * float(i + 1))
			move.step(&"", at, dir, 6, 1)
			assert_eq(move.age, i)
			var feet: Vector4 = move._feet
			var pad: Vector2 = Vector2(feet.z, feet.w) if dir.x > 0.0 else Vector2(feet.x, feet.y)
			assert_almost_eq(pad, goal, Vector2.ONE * 0.001)
			if i == KronkTransfer.PASS:
				var col: int = 2 if dir.x > 0.0 else 7
				var ink: Vector4 = KronkPads.pair(&"", col, move.frame(6))
				var target: Vector4 = feet - KronkTransfer._point(KronkDraw.px(at))
				var drawn: Vector4 = ink + KronkAnkles.solve(ink, target)
				assert_lt(drawn.distance_to(target), 1.0)


func test_adjacent_rear_turn_keeps_the_carry_then_meets_the_live_gait() -> void:
	var move: KronkTransfer = KronkTransfer.new()
	var old: Vector2 = Vector2(-0.67, -0.74).normalized()
	var back: Vector2 = Vector2(-0.5, -0.87).normalized()
	var at: Vector2 = Vector2(30, 40)
	move.step(KronkLegPose.WIDE, at, old, 5, 1)
	move.step(&"", at, old, 5, 1)
	var plant: Vector2 = Vector2(move._feet.x, move._feet.y)
	move.step(&"", at + old * 0.1, back, 5, 4)
	assert_eq(move.age, 4)
	assert_eq(Vector2(move._feet.x, move._feet.y), plant)
	assert_lt(move.carry().x, 0.0)
	move.step(&"", at, back, 5, 6)
	assert_gt(move.carry().x, 0.0)
	move.shear = Vector2(7, -3)
	for i: int in 18:
		move.step(&"", at, back, 6 if i >= 9 else 5, 1)
	assert_eq(move.age, KronkTransfer.END)
	assert_eq(move.frame(6), 6)
	assert_eq(move.carry(), Vector2.ZERO)
	assert_false(move.settling)
	var natural: Vector4 = KronkPads.pair(&"", 9, 6)
	assert_eq(move._feet, natural + KronkTransfer._point(KronkDraw.px(at) + move.shear))


func test_mirroring_a_front_or_back_view_preserves_the_raised_boot() -> void:
	for y: float in [1.0, -1.0]:
		var move: KronkTransfer = KronkTransfer.new()
		move.step(&"", Vector2.ZERO, Vector2(-0.4, y).normalized(), 0, 1)
		move.step(&"", Vector2.ZERO, Vector2(-0.2, y).normalized(), 0, 1)
		assert_eq(move.frame(0), 4)
		move.step(&"", Vector2.ZERO, Vector2(-0.4, y).normalized(), 1, 1)
		assert_eq(move.frame(1), 1)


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


func test_a_second_stamp_or_hop_ends_the_return_even_while_catching_up() -> void:
	for pose: StringName in [KronkLegPose.WIDE, KronkLegPose.STUMBLE, KronkLegPose.BUCKLE]:
		for stop: StringName in [&"air", KronkLegPose.WIDE, KronkLegPose.HEELS]:
			var move: KronkTransfer = KronkTransfer.new()
			move.step(pose, Vector2.ZERO, Vector2.RIGHT, 2, 1)
			move.step(&"", Vector2.ZERO, Vector2.RIGHT, 2, 1)
			assert_true(move.settling)
			move.step(stop, Vector2.ZERO, Vector2.RIGHT, 3, 1)
			assert_false(move.settling)
			assert_eq(move.carry(), Vector2.ZERO)
			assert_eq(move.frame(3), 3)


func test_jib_and_claw_pins_land_on_paint_in_every_view() -> void:
	var trunk: KronkTrunk = KronkTrunk.new()
	trunk.load_art()
	for key: StringName in KronkSockets.KEYS:
		var tex: Texture2D = trunk.poses.get(
			key, trunk.torso_broken if key == &"broken" else trunk.torso
		)
		var ink: Image = tex.get_image()
		if ink.is_compressed():
			assert_eq(ink.decompress(), OK)
		var previous: Vector4 = Vector4.INF
		for angle: int in range(0, 361, 5):
			trunk.facing = Vector2.from_angle(deg_to_rad(float(angle)))
			trunk.view = KronkBodyView.column(trunk.facing)
			trunk.flip = trunk.facing.x < -0.3
			var pins: Vector4 = KronkSockets.pins(trunk, key, KronkTrunk.TORSO_HIP, 1.0)
			for k: int in [0, 2]:
				var x: int = roundi(320.0 - pins[k] if trunk.flip else pins[k])
				assert_gt(ink.get_pixel(trunk.view * 320 + x, roundi(pins[k + 1])).a, 0.25)
			if previous.is_finite():
				assert_lt(pins.distance_to(previous), 16.0)
			previous = pins


func test_collar_rises_in_recovery_but_never_during_the_slam() -> void:
	BossArtN40.forced = 1
	BossPoseFlag.forced = 1
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(6).stream(spec.rng), Vector2.ZERO)
	f.attack = spec.attacks[&"magnet_slam"]
	var trunk: KronkTrunk = KronkTrunk.new()
	trunk.load_art()
	var move: KronkTransfer = KronkTransfer.new()
	move.age = 9
	for col: int in 5:
		trunk.view = col
		trunk.facing = Vector2.from_angle(asin((2.0 - float(col)) * 0.5))
		f.state = BossFight.State.ACTIVE
		f.t = KronkTrunk.HOLD_TICKS
		trunk.pose = &"brace"
		assert_eq(move.rise(f, trunk), 0.0)
		f.state = BossFight.State.RECOVER
		trunk.rise = move.rise(f, trunk)
		var brace: Vector4 = KronkSockets.pins(trunk, trunk.pose, Vector2.ZERO, 1.0)
		f.t += 1
		trunk.pose = &""
		trunk.rise = move.rise(f, trunk)
		var tall: Vector4 = KronkSockets.pins(trunk, trunk.pose, Vector2.ZERO, 1.0)
		assert_lt(absf(brace.y - tall.y), 15.0)


func test_lift_to_a_high_step_does_not_double_its_clearance() -> void:
	var move: KronkTransfer = KronkTransfer.new()
	move.age = 4
	var up: Vector2 = Vector2(30, -85)
	var across: Vector2 = Vector2.RIGHT * 30.0
	var lifted: Vector2 = move._move_pad(Vector2.ZERO, up, false)
	var low: Vector2 = move._move_pad(Vector2.ZERO, across, false)
	assert_almost_eq(lifted.y, up.y * smoothstep(0.0, 9.0, 4.0), 0.001)
	assert_lt(low.y, -30.0)


func test_a_late_turn_keeps_the_wide_step_until_the_pads_close() -> void:
	var open: Vector4 = Vector4(-148.0, 40.0, 80.0, 52.0)
	var row: int = KronkPads.match_feet(1, 0, open, -1, 18)
	var stance: Vector4 = KronkPads.pair(&"", 1, row)
	assert_gt(stance.z - stance.x, 150.0)
	var next: Vector4 = KronkPads.pair(&"", 1, 0)
	assert_eq(KronkPads.match_feet(1, 0, next, row, 19), 0)
