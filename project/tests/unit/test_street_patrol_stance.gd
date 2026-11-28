extends GutTest
## A new stance shortens its footfall to the reachable point, minus the part along the travel.

const TEXEL: Vector2 = Vector2(0.25, 0.3)
const AT: Vector2 = Vector2(5, 7)
const PPM: float = 32.0
const OFFSET: Vector2 = Vector2(30, 40)


func _fresh(landing: Vector2) -> Dictionary:
	var pose: StreetPatrolPose = StreetPatrolPose.new()
	assert_gt(pose.configure("p70".path_join(StreetCopWalk.EIGHT), 8, false), 0.0)
	var ink: Vector4 = pose.marks[0]
	var placed: Transform2D = Transform2D(Vector2(0.25, 0.0), Vector2(0.0, 0.3), Vector2(10, 20))
	@warning_ignore("return_value_discarded")
	pose.pose(AT, 0, Vector2i(0, 0), TEXEL, 0.5)
	var local: Vector2 = Vector2(-ink.z if pose.texel.x < 0.0 else ink.z, ink.w)
	pose.new_stance = true
	pose.stance_shift = Vector2.ZERO
	pose.landing = landing
	pose.eased_landing = Vector2.ZERO
	pose.previous_body = placed * local + OFFSET
	return {"pose": pose, "placed": placed, "support": Vector2(ink.x, ink.y)}


func test_new_stance_stores_the_limited_shift_across_the_travel() -> void:
	var s: Dictionary = _fresh(Vector2(100, 0))
	var pose: StreetPatrolPose = s["pose"]
	var placed: Transform2D = s["placed"]
	@warning_ignore("return_value_discarded")
	pose.settle(placed, PPM, true)
	# The body trails the target by OFFSET less one 0.30 ppm step; limit 0.45 ppm; then
	# the part along landing (x) is removed.
	var trail: Vector2 = OFFSET - OFFSET.normalized() * PPM * 0.30
	var want: Vector2 = trail.limit_length(PPM * 0.45)
	want.x = 0.0
	assert_almost_eq(pose.stance_shift, want, Vector2.ONE * 0.0005)
	assert_gt(pose.stance_shift.y, 1.0)
	assert_false(pose.new_stance, "the shift is taken once per touchdown")


func test_new_stance_moves_the_origin_by_the_shift() -> void:
	var s: Dictionary = _fresh(Vector2(100, 0))
	var pose: StreetPatrolPose = s["pose"]
	var placed: Transform2D = s["placed"]
	var support: Vector2 = s["support"]
	var before: Vector2 = placed * support
	var after: Transform2D = pose.settle(placed, PPM, true)
	var eased: Vector2 = Vector2(PPM * StreetPatrolPose.LANDING_EASE, 0.0)
	assert_almost_eq(after * support, before + pose.stance_shift + eased, Vector2.ONE * 0.0005)


func test_a_held_stance_keeps_its_shift() -> void:
	var s: Dictionary = _fresh(Vector2(100, 0))
	var pose: StreetPatrolPose = s["pose"]
	pose.new_stance = false
	pose.stance_shift = Vector2(0, 3)
	var placed: Transform2D = s["placed"]
	@warning_ignore("return_value_discarded")
	pose.settle(placed, PPM, true)
	assert_eq(pose.stance_shift, Vector2(0, 3))
