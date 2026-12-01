extends GutTest


## Keep aiming down-right while changing travel, as in the sergeant's fight at tick 276.
func test_aimed_reversal_stays_within_twelve_screen_pixels() -> void:
	for path: String in [StreetMulroneyAnchors.EIGHT, StreetCopWalk.EIGHT]:
		for pitch: String in ["p70", "p55"]:
			var worst: float = _reversal(pitch.path_join(path))
			assert_lte(worst, 12.0, "%s/%s reversal %.3f px" % [pitch, path, worst])


func _reversal(path: String) -> float:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(path)
	var at: Vector2 = Vector2.ZERO
	var previous: Vector2 = Vector2.INF
	var worst: float = 0.0
	var scale_px: Vector2 = Vector2(0.269, 0.253)
	for tick: int in 100:
		var heading: Vector2 = Vector2(1.0, 0.18) if tick < 40 else Vector2(-0.8, 0.9)
		at += heading.normalized() * 3.2 * 32.0 * SimClock.TICK_DT
		if tick == 40:
			contact.reset()
		var xf: Transform2D = contact.place(at, Vector2i(1, 0), scale_px, 32.0)
		var ink: Vector4 = contact.registered.marks[8 + posmod(contact.cell, 8)]
		var body: Vector2 = xf * Vector2(ink.z, ink.w)
		if previous.is_finite() and tick != 40:
			worst = maxf(worst, body.distance_to(previous))
		previous = body
	return worst


func test_foe_eights_reverse_within_twelve_screen_pixels() -> void:
	for path: String in [
		CastRiotAnchors.EIGHT,
		CastSwatAnchors.EIGHT,
		CastSwatAnchors.RUN_EIGHT,
		CastLancerAnchors.EIGHT
	]:
		for pitch: String in ["p70", "p55"]:
			var worst: float = _reversal(pitch.path_join(path))
			assert_lte(worst, 12.0, "%s/%s reversal %.3f px" % [pitch, path, worst])
			gut.p("%s/%s reversal %.3f px" % [pitch, path, worst])


func test_new_diagonal_stride_uses_the_patrol_plates_spacing() -> void:
	var pose := StreetPatrolPose.new()
	var swat_side: float = pose.configure("p70/" + CastSwatAnchors.EIGHT, 8, false)
	for col: int in 5:
		var step: float = StreetPatrolAnchors.WALK_M if col in [1, 3] else swat_side
		assert_eq(CopDiagonalStep.drawing_metres(pose, col, swat_side), step)
	assert_eq(CopDiagonalStep.drawing_metres(null, 1, swat_side), swat_side)
	assert_eq(CopDiagonalStep.drawing_metres(pose, 1, 0.1), 0.1)


func test_total_roll_is_bounded_even_when_the_aim_and_stride_reverse() -> void:
	var pose := StreetPatrolPose.new()
	assert_gt(pose.configure("p70/" + CastSwatAnchors.EIGHT, 8, false), 0.0)
	var scale_px := Vector2(0.31, 0.27)
	var limit := Vector2(pose.MAX_LEAN, pose.MAX_STRETCH) * scale_px
	for flip: int in 2:
		var placed: Transform2D = pose.pose(Vector2.ZERO, 0, Vector2i(1, flip), scale_px, 0.5)
		var ink: Vector4 = pose.marks[8]
		var shoe := Vector2(-ink.x if flip else ink.x, ink.y)
		for sign_value: float in [-1.0, 1.0]:
			pose.actor_position = Vector2.ONE * sign_value * 500.0
			pose.landing = Vector2(2.0, 7.0)
			pose.new_stance = true
			var xf: Transform2D = pose.settle(placed, 32.0, false)
			var sole: Vector2 = placed * shoe + pose.landing
			assert_almost_eq(xf * shoe, sole, Vector2.ONE * 0.0005)
			assert_almost_eq(
				xf.y, Vector2.DOWN * scale_px.y - sign_value * limit, Vector2.ONE * 0.0005
			)


func test_turn_places_only_the_unreachable_part_of_the_touchdown_in_the_foothold() -> void:
	var pose := StreetPatrolPose.new()
	pose.marks = [Vector4(4.0, -5.0, 6.0, -45.0)]
	pose.count = 1
	pose.texel = Vector2(0.5, 0.4)
	var source := Transform2D(Vector2(0.5, 0), Vector2(0, 0.4), Vector2.ZERO)
	var torso := Vector2(6.0, -45.0)
	var shoe := Vector2(4.0, -5.0)
	pose.actor_position = Vector2(40, 0)
	pose.previous_body = source * torso
	pose.new_stance = true
	var touch: Transform2D = CopDiagonalStep.settle(pose, source, torso, 32.0, true)
	# Body advances 8 px. The 40-texel lever can cover 4.4 px at maximum lean.
	assert_almost_eq(pose.stance_shift, Vector2(3.6, 0.0), Vector2.ONE * 0.0005)
	assert_almost_eq(touch * torso, source * torso + Vector2(8, 0), Vector2.ONE * 0.0005)
	pose.actor_position = Vector2(4, 0)
	var rolled: Transform2D = CopDiagonalStep.settle(pose, source, torso, 32.0, true)
	assert_almost_eq(rolled * shoe, touch * shoe, Vector2.ONE * 0.0005)
	assert_almost_eq(rolled * torso, source * torso + Vector2(4, 0), Vector2.ONE * 0.0005)


func test_backpedal_reverses_the_four_drawings_only_at_touchdown() -> void:
	var pose := StreetPatrolPose.new()
	assert_gt(pose.configure("p70/" + CastSwatAnchors.EIGHT, 8, false), 0.0)
	for col: int in [1, 3]:
		for flip: int in 2:
			var face := Vector2i(col, flip)
			var forward := Vector2(-1 if flip else 1, 1 if col == 1 else -1).normalized()
			for base: int in [0, 4, 8]:
				pose.new_stance = true
				assert_eq(CopDiagonalStep.drawing(pose, base, face, -forward), base + 3)
				pose.new_stance = false
				for phase: int in 4:
					assert_eq(
						CopDiagonalStep.drawing(pose, base + phase, face, forward), base + 3 - phase
					)
				pose.new_stance = true
				assert_eq(CopDiagonalStep.drawing(pose, base, face, forward), base)
				assert_eq(CopDiagonalStep.drawing(pose, base, face, forward.orthogonal()), base)
			assert_eq(CopDiagonalStep.drawing(pose, 2, Vector2i(2, flip), -forward), 2)


func test_strafe_reverses_above_a_quarter_backwards() -> void:
	var pose := StreetPatrolPose.new()
	assert_gt(pose.configure("p70/" + CastRiotAnchors.EIGHT, 8, false), 0.0)
	var ahead := Vector2(1, 1).normalized()
	for backwards: float in [0.24, 0.25, 0.26]:
		var across: float = sqrt(1.0 - backwards * backwards)
		var heading: Vector2 = ahead.orthogonal() * across - ahead * backwards
		pose.new_stance = true
		var cell: int = CopDiagonalStep.drawing(pose, 0, Vector2i(1, 0), heading)
		assert_eq(cell, 0 if backwards <= 0.25 else 3)


func test_riot_and_swat_comparison_keeps_both_shoes_centred_on_the_old_glide() -> void:
	for name: String in [CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]:
		var pose := StreetPatrolPose.new()
		assert_gt(pose.configure("p70/" + name, 8, false), 0.0)
		pose.plant_diagonals = false
		var scale_px := Vector2(0.25, 0.3)
		for col: int in [1, 3]:
			var first_x: float = pose.marks[col * 8].x
			var other_x: float = pose.marks[col * 8 + 4].x
			for r: int in [0, 4]:
				var xf: Transform2D = pose.pose(Vector2.ZERO, r, Vector2i(col, 0), scale_px, 0.5)
				var ink: Vector4 = pose.marks[col * 8 + r]
				var expected := Vector2(ink.x - (first_x + other_x) * 0.5, ink.y) * scale_px
				assert_almost_eq(xf * Vector2(ink.x, ink.y), expected, Vector2.ONE * 0.0005)
