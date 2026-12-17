extends GutTest

const Blocking = preload("res://dev/field/shift/blocking.gd")
const Drive = preload("res://dev/field/shift/treads.gd")


func test_followers_share_a_narrow_bridge_without_changing_the_route() -> void:
	var quay := ShiftQuay01.new()
	quay.at = Vector2(-3.16, 0)
	quay.go_to(ShiftQuay01.Site.COLD)
	var route := quay.steps.duplicate()
	assert_false(route.is_empty())
	var block := Blocking.new()
	var first := block.lane(quay, Vector2(-3.16, 1.7), 1)
	var second := block.lane(quay, Vector2(-3.16, 3.4), 2)
	assert_true(quay.accessible(first))
	assert_true(quay.accessible(second))
	assert_gt(first.x, quay.at.x)
	assert_lt(second.x, quay.at.x)
	assert_eq(quay.at, Vector2(-3.16, 0))
	assert_eq(quay.steps, route)
	assert_eq(quay.target, ShiftQuay01.Site.COLD)


func test_blocking_resets_between_frames_and_leaves_the_leader_on_their_mark() -> void:
	var quay := ShiftQuay01.new()
	var block := Blocking.new()
	var p := Vector3(-3.04, 0, .33)
	var other := Vector3(-3.04, 0, 1.61)
	for i: int in 2:
		block.begin()
		assert_eq(block.reserve(quay, i, p, p), p)
		var behind := block.reserve(quay, 2, other, other)
		assert_true(quay.accessible(Vector2(behind.x, behind.z)))
		assert_lt(behind.x, other.x)


func test_tread_shoes_round_both_idlers_and_meet_at_the_seam() -> void:
	var drive := Drive.new()
	for side: int in [-1, 1]:
		var x := side * Drive.AXLE
		var first := drive.link_at(0., x)
		var last := drive.link_at(Drive.LOOP, x)
		assert_true(first.is_equal_approx(last))
		var opposite := drive.link_at(Drive.LOOP * .5, x)
		assert_true(first.basis.y.is_equal_approx(-opposite.basis.y))
		assert_between(opposite.origin.y, .019, .021)
		for edge: float in [Drive.RUN, Drive.RUN + Drive.ARC, Drive.LOOP - Drive.ARC]:
			var a := drive.link_at(edge - .0001, x)
			var b := drive.link_at(edge + .0001, x)
			assert_lt(a.origin.distance_to(b.origin), .00021)
			assert_gt(a.basis.y.dot(b.basis.y), .999)


func test_camera_returns_control_after_finding_each_record() -> void:
	const Close = preload("res://dev/field/shift/coverage.gd")
	var c := ShiftCase01.new()
	var lens := Camera3D.new()
	autofree(lens)
	var wide := Transform3D(Basis.IDENTITY, Vector3(1.4, 6.306, 10.221))
	for i: int in 3:
		var director := Close.new()
		c.site = i + 1
		c.leader = ShiftQuay01.SPECIALIST[c.site]
		c.talk(ShiftCase01.Page.FINDING)
		var spot := c.quay.position3(c.site)
		for tick: int in 168:
			lens.transform = wide.translated(spot)
			lens.fov = 49.
			if tick == 131:
				c.leave()
			director.view(c, lens, spot)
			if tick == 88:
				var chest := spot + Vector3.UP * Close.HEIGHTS[c.leader]
				var delta := lens.transform.origin.direction_to(chest)
				assert_gt(delta.dot(-lens.basis.z), .97)
				assert_lt(lens.fov, 43.)
		assert_true(lens.transform.is_equal_approx(wide.translated(spot)))
		assert_eq(lens.fov, 49.)


func test_bandstand_recedes_between_camera_and_leader_only() -> void:
	const Trio = preload("res://dev/field/shift/trio.gd")
	var eye := Vector3(1., 6.34, 5.)
	var front := Vector3(0., 1., 0.)
	var behind := Vector3(0., 1., -5.)
	assert_eq(Trio.cutaway(eye, front), 0.)
	assert_eq(Trio.cutaway(eye, behind), 1.)
	assert_eq(Trio.cutaway(eye + Vector3.RIGHT * 7., behind + Vector3.RIGHT * 7.), 0.)
	assert_eq(Trio.cutaway(eye + Vector3.UP * 8., behind), 0.)
	assert_eq(Trio.cutaway(eye, eye), 0.)
	assert_eq(Trio.cutaway(behind, eye), 0.)


func test_lift_has_closed_before_departure_and_can_be_skipped() -> void:
	var c := ShiftCase01.new()
	c.mode = ShiftCase01.Mode.WALK
	c.quay.unlock()
	c.quay.at = ShiftQuay01.SPOTS[ShiftQuay01.Site.EXIT]
	c.advance(ShiftCommand01.new())
	assert_true(c.presenting())
	for step: int in 151:
		c.advance(ShiftCommand01.new())
	assert_eq(c.ride.doors(), .0)
	assert_gt(c.ride.height(), .0)
	assert_eq(c.outcome, &"")
	var confirm := ShiftCommand01.new()
	confirm.press = true
	c.advance(confirm)
	assert_eq(c.outcome, &"win")
