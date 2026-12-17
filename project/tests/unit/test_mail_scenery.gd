extends GutTest
## Verify route continuity separately from combat. These are geometric
## contracts shared by the road, moving vehicles and scenery.


func test_road_centres_on_both_bridges_without_lane_jumps() -> void:
	for center: float in [1117., 7257.]:
		var limit := MailBridge.LENGTH * .5 + 216.
		assert_almost_eq(MailCourse.center(-center), .0, .001)
		assert_almost_eq(MailCourse.center(-center + limit), .0, .001)
		assert_almost_eq(MailCourse.center(-center - limit), .0, .001)
		var prev := MailCourse.center(-center + 623.)
		var largest := .0
		for i: int in range(-622, 624):
			var x := MailCourse.center(-center - i)
			largest = maxf(absf(x - prev), largest)
			prev = x
		assert_lt(largest, .49)
		assert_almost_eq(prev, MailChart.road(-center - 623.), .001)


func test_terminal_is_ahead_when_leader_arrives() -> void:
	var pilot := MailPilot.new()
	var f := MailFlight.new()
	var input := MailControls.new()
	while f.tick < MailChart.ACE_TIME and f.outcome.is_empty():
		pilot.steer(f, input)
		f.advance(input)
	assert_eq(MailDistrict.area(-f.p.z), MailDistrict.Area.GARDEN)
	assert_gt(MailConcourse.DEPTH, -f.p.z)
	assert_lt(MailConcourse.DEPTH + f.p.z, 900.)


func test_jet_fits_between_suspension_supports_in_a_full_bank() -> void:
	var hull := MailAirframe.new().build(false)
	var bounds := hull.get_aabb()
	var span := maxf(absf(bounds.position.x), absf(bounds.end.x))
	assert_almost_eq(span, MailWing.TIP.x, .1)
	var outside := MailChart.BOUNDS.end.x + span
	assert_lt(outside, MailBridge.PIER - 4.)


func test_cabin_centres_rotate_independently_of_their_swing() -> void:
	var wheel := MailLoop.new()
	var shape := wheel.build()
	assert_gt(shape.get_surface_count(), 0)
	var angle := wheel.revolve(2.)
	var cabin := wheel.cabin_pose(0, 2.)
	assert_almost_eq(cabin.origin.length(), MailLoop.R + 5., .001)
	assert_almost_eq(atan2(cabin.origin.y, cabin.origin.x), angle, .001)
	assert_gt(cabin.basis.y.dot(Vector3.UP), .99)
