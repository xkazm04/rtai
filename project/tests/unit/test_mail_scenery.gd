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


func test_suspension_rigging_and_stations_clear_the_chase_camera_and_wings() -> void:
	# The camera trails the hull and can swing wider than the wing.
	# Project each triangle onto XY, giving the jet 6.5 m below its
	# centre and the camera 9.5 m above. Include the station canopies.
	var mesh := MailBridge.new().build(MailMetal.iron())
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var outside := MailChart.BOUNDS.end.x + 8.5
	var floor_y := MailChart.BOUNDS.position.y - 6.5
	var ceiling := MailChart.BOUNDS.end.y + 9.5
	var intrusions := 0
	for i: int in range(0, indices.size(), 3):
		var a := points[indices[i]]
		var b := points[indices[i + 1]]
		var c := points[indices[i + 2]]
		var low := a.min(b).min(c)
		var high := a.max(b).max(c)
		if low.x > outside or high.x < -outside:
			continue
		if high.y >= floor_y and low.y <= ceiling:
			intrusions += 1
	assert_eq(intrusions, 0)


func test_full_roll_at_minimum_altitude_clears_the_highest_train_roof() -> void:
	var model := MailAirframe.new().build(false)
	var vertices: PackedVector3Array = model.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var radius := .0
	for point: Vector3 in vertices:
		radius = maxf(radius, point.length())
	var bottom := MailChart.BOUNDS.position.y - radius - .051
	var rail := MailCourse.LINE + MailCourse.TRACK_HEIGHT
	var roof := MailCourse.express().get_aabb().end.y * MailCourse.COACH_SCALE
	assert_gt(bottom, rail + roof)


func test_cabin_centres_rotate_independently_of_their_swing() -> void:
	var wheel := MailLoop.new()
	var shape := wheel.build()
	assert_gt(shape.get_surface_count(), 0)
	var angle := wheel.revolve(2.)
	var cabin := wheel.cabin_pose(0, 2.)
	assert_almost_eq(cabin.origin.length(), MailLoop.R + 5., .001)
	assert_almost_eq(atan2(cabin.origin.y, cabin.origin.x), angle, .001)
	assert_gt(cabin.basis.y.dot(Vector3.UP), .99)
