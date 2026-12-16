extends GutTest
## Officers see the rendered turn at release without moving a car or its occupants.


func after_each() -> void:
	LaunchArgs.parse()


func test_sill_turns_around_the_chassis_under_both_palms() -> void:
	var start: Vector2 = Vector2(78.0, 4.9)
	var car: VehicleBody = VehicleBody.new(7, VehicleProfile.new(), start, Vector2.RIGHT)
	var fling: DentCarFling = DentCarFling.new()
	fling.car = car
	fling.from = start
	fling.to = Vector2(75.43, -3.19)
	fling.head0 = Vector2.RIGHT
	fling.start_tick = 60
	fling.land_tick = 75
	for mode: String in ["on", "off"]:
		LaunchArgs.parse(["--n41=on", "--dent-n41=" + mode])
		for tick: int in [60, 61, 62, 63]:
			fling.step(tick)
			var before: Vector2 = car.pos
			var body: Vector2 = DentCabView.body_at(car, fling, tick) if mode == "on" else before
			for r: Vector2 in [Vector2(1.15, -1.94), Vector2(2.92, -0.31)]:
				var at: Vector2 = start + r
				var turn: Transform2D = SquadCarPose.sill_motion(fling, at, tick)
				for hand: Vector2 in [Vector2(1.50, -0.95), Vector2(2.30, 0.0)]:
					var held: Vector2 = at + turn * (start + hand - at)
					assert_true(held.is_equal_approx(body + hand.rotated(car.head.angle())))
			assert_eq(car.pos, before)
	fling.car = null
	assert_eq(SquadCarPose.sill_motion(fling, start, 76), Transform2D.IDENTITY)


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
