extends GutTest
## n32-g09c: the p70 patrol walk S and N columns are drawn with a planted step. They glide at
## STEP_SHARE and register each stance's contact sole on the stance point (lever B).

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
	assert_eq(pose.share(1), StreetPatrolPose.GLIDE_SHARE, "SE keeps the glide share")
	assert_eq(pose.share(3), StreetPatrolPose.GLIDE_SHARE, "NE keeps the glide share")
	assert_true(pose.glides(0) and pose.glides(1) and pose.glides(3) and pose.glides(4))
	assert_false(pose.glides(StreetPatrolPose.SIDE_COLUMN), "E keeps the side lock")
	assert_false(pose.steps(StreetPatrolPose.SIDE_COLUMN))


func test_steps_only_on_the_p70_patrol_walk() -> void:
	var walk70: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	assert_true(walk70.steps(0) and walk70.steps(4))
	for col: int in [1, 2, 3]:
		assert_false(walk70.steps(col), "column %d" % col)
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


func test_a_three_quarter_contact_keeps_its_foot_line_registration() -> void:
	var pose: StreetPatrolPose = _pose("p70", StreetCopWalk.EIGHT, false)
	var xf: Transform2D = pose.pose(AT, 0, Vector2i(1, 0), TEXEL, 0.5)
	var ink: Vector4 = pose.marks[8]
	var sole: Vector2 = xf * Vector2(ink.x, ink.y)
	assert_almost_eq(sole.y, AT.y + ink.y * TEXEL.y, 0.001)
