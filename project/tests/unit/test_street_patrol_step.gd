extends GutTest
## The p70 patrol walk registers its redrawn front, back and diagonal steps on the stance.

const TEXEL: Vector2 = Vector2(0.25, 0.3)
const AT: Vector2 = Vector2(5, 7)


func _pose(art: String, strip: String, running: bool) -> StreetPatrolPose:
	var pose: StreetPatrolPose = StreetPatrolPose.new()
	assert_gt(pose.configure(art.path_join(strip), 8, running), 0.0)
	return pose


func test_share_per_column_on_the_p70_patrol_walk() -> void:
	var pose: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	assert_eq(StreetPatrolPose.STEP_SHARE, 0.25)
	assert_eq(pose.share(0), StreetPatrolPose.STEP_SHARE, "S")
	assert_eq(pose.share(4), StreetPatrolPose.STEP_SHARE, "N")
	assert_eq(pose.share(1), StreetPatrolPose.STEP_SHARE, "SE")
	assert_eq(pose.share(3), StreetPatrolPose.STEP_SHARE, "NE")
	assert_true(pose.glides(0) and pose.glides(1) and pose.glides(3) and pose.glides(4))
	assert_false(pose.glides(StreetPatrolPose.SIDE_COLUMN), "E keeps the side lock")
	assert_false(pose.steps(StreetPatrolPose.SIDE_COLUMN))


func test_steps_only_on_the_p70_patrol_walk() -> void:
	var walk70: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	for col: int in [0, 1, 3, 4]:
		assert_true(walk70.steps(col), "column %d" % col)
	assert_false(walk70.steps(2))
	var cases: Array[StreetPatrolPose] = [
		_pose("p55", StreetCopWalk.EIGHT, false),
		_pose("p70", StreetCopWalk.RUN, true),
		_pose("p70", StreetMulroneyAnchors.EIGHT, false),
	]
	for pose: StreetPatrolPose in cases:
		for col: int in 5:
			assert_false(pose.steps(col), "column %d" % col)
			assert_ne(pose.share(col), StreetPatrolPose.STEP_SHARE)


func test_a_stance_contact_sole_registers_on_the_stance_point() -> void:
	var pose: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	for col: int in [0, 4]:
		for row: int in [0, 4]:
			var xf: Transform2D = pose.pose(AT, row, Vector2i(col, 0), TEXEL, 0.5)
			var ink: Vector4 = pose.marks[col * 8 + row]
			var sole: Vector2 = xf * Vector2(ink.x, ink.y)
			var tag: String = "column %d row %d" % [col, row]
			# Only the share of the drawn sole height stays: the planted boot sits on the
			# stance point instead of the full drawn drop below (or above) it.
			assert_almost_eq(
				sole.y, AT.y + ink.y * TEXEL.y * StreetPatrolPose.STEP_SHARE, 0.001, tag
			)
			assert_almost_eq(sole.x, AT.x + ink.x * TEXEL.x, 0.001, tag)
			assert_lt(absf(sole.y - AT.y), absf(ink.y * TEXEL.y) * 0.5, tag)


func test_diagonal_contact_centres_both_stances_including_mirrored_facings() -> void:
	var pose: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	for col: int in [1, 3]:
		for row: int in [0, 4]:
			var first: Vector4 = pose.marks[col * 8 + row]
			var last: Vector4 = pose.marks[col * 8 + row + 3]
			var rise: float = (first.y - last.y) * 0.5 * TEXEL.y * pose.share(col)
			for flip: int in 2:
				var xf: Transform2D = pose.pose(AT, row, Vector2i(col, flip), TEXEL, 0.5)
				var sole: Vector2 = Vector2(-first.x if flip else first.x, first.y)
				assert_almost_eq(xf * sole, AT + Vector2(0, rise), Vector2.ONE * 0.001)


func test_diagonal_cap_bob_stays_within_the_front_walk_range() -> void:
	var metres_per_texel: float = 1.7 * StreetCopWalk.fill_of("p70/" + StreetCopWalk.EIGHT) / 256.0
	var scale_px: Vector2 = Vector2.ONE * 32.0 * metres_per_texel
	for col: int in [1, 3]:
		for flip: int in 2:
			var face: Vector2i = Vector2i(col, flip)
			var travel: Vector2 = Vector2(-1 if flip else 1, 1 if col == 1 else -1).normalized()
			var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
			contact.configure("p70/" + StreetCopWalk.EIGHT)
			contact.travel = travel
			var low: float = INF
			var high: float = -INF
			for tick: int in 120:
				var at: Vector2 = travel * (tick * 32.0 * 3.2 * SimClock.TICK_DT)
				var xf: Transform2D = contact.place(at, face, scale_px, 32.0)
				if tick < 30:
					continue
				var ink: Vector4 = contact.registered.marks[col * 8 + contact.cell % 8]
				var cap: Vector2 = xf * Vector2(-ink.z if flip else ink.z, ink.w)
				low = minf(low, cap.y - at.y)
				high = maxf(high, cap.y - at.y)
			assert_lte(high - low, 3.5, "cap range at 32 px/m, face %s" % face)
