extends GutTest


func test_wide_plant_keeps_the_open_footfall_even_when_skipping_the_handoff_tick() -> void:
	for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2(1, -1), Vector2(-1, -1)]:
		for stride: int in [1, 3, 6]:
			var move: KronkTransfer = KronkTransfer.new()
			var face: Vector2 = dir.normalized()
			move.step(KronkLegPose.WIDE, Vector2.ZERO, face, 4, stride)
			for i: int in range(0, KronkTransfer.END + stride, stride):
				move.step(&"", Vector2.ZERO, face, 4, stride)
				if i >= KronkTransfer.PASS:
					assert_eq(move._row, 0)
			assert_false(move.settling)
			assert_eq(move.frame(4), 0)
			move.step(&"", Vector2.ZERO, face, 5, 1)
			assert_eq(move.frame(5), 1)
			move.step(KronkLegPose.WIDE, Vector2.ZERO, face, 5, 1)
			assert_eq(move.frame(5), 5)


func test_turn_before_the_release_keeps_the_front_quarter_open() -> void:
	var move: KronkTransfer = KronkTransfer.new()
	move.step(KronkLegPose.WIDE, Vector2.ZERO, Vector2.RIGHT, 4, 1)
	move.step(&"", Vector2.ZERO, Vector2.RIGHT, 4, 1)
	for i: int in KronkTransfer.END:
		move.step(&"", Vector2.ZERO, Vector2.ONE.normalized(), 4, 1)
	assert_eq(move.frame(4), 4)


func test_a_short_nudge_after_the_hitch_keeps_the_stamp_until_the_blow() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, reg)
	f.start()
	f.brain = BossBrain.new(f, reg.stream(&"press_test"))
	var moves: KronkMoves = f.moves as KronkMoves
	moves.press.tuning = KronkPressTuning.shipped()
	moves.press.lock_t = 27
	f.attack = spec.attacks[&"magnet_slam"]
	f.state = BossFight.State.WINDUP
	f.body.facing = Vector2.RIGHT
	var move: KronkTransfer = KronkTransfer.new()
	move.step(KronkLegPose.WIDE, Vector2.ZERO, f.body.facing, 3, 1)
	move.step(&"", Vector2.ZERO, f.body.facing, 3, 1)
	f.body.pos = Vector2(0.08, 0)
	f.t = 26
	assert_false(move._hold_hitch(f, &""))
	f.t = 33
	var gait: KronkGait = KronkGait.new()
	gait.vel = Vector2.RIGHT
	var planted: Vector4 = move._feet
	move.track(f, null, gait, false, 1)
	assert_eq(move.age, 0)
	assert_eq(move._feet, planted)
	assert_false(move._hold_hitch(f, KronkLegPose.BUCKLE))
	f.body.pos = Vector2(0.3, 0)
	assert_false(move._hold_hitch(f, &""))
	f.body.pos = Vector2(0.08, 0)
	f.state = BossFight.State.ACTIVE
	assert_false(move._hold_hitch(f, &""))
	move.track(f, null, gait, false, 1)
	assert_eq(move.age, 1)


func test_a_fixed_wind_keeps_the_pivot_inside_the_printed_ring() -> void:
	var trunk: KronkTrunk = KronkTrunk.new()
	trunk.fixed_aim = true
	var row: int = KronkSockets.KEYS.find(&"wind")
	for angle: int in range(0, 360, 5):
		trunk.facing = Vector2.from_angle(deg_to_rad(float(angle)))
		trunk.view = KronkBodyView.column(trunk.facing)
		trunk.flip = trunk.facing.x < -0.3
		var rim: Vector2 = KronkSockets.RINGS[row * 5 + trunk.view]
		if trunk.flip:
			rim.x = 320.0 - rim.x
		var pin: Vector2 = KronkSockets._ring(row, trunk)
		assert_lt(pin.distance_to(rim), 15.0)
