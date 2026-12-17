extends GutTest
## Exercise the same 60 Hz mechanism as the field host. All visuals are observers.


func test_bolt_covers_identical_screen_fractions_at_near_and_far_range() -> void:
	var brush := RelayWake02.new()
	brush.forward = Vector3.FORWARD
	var start := Vector3(.071, -.034, -.2)
	for reach: float in [1.13, 7., 24.]:
		var dest := Vector3(-.25, .16, -reach)
		var prev := .0
		for i: int in 3:
			var transit := RelayCurrent02.transit(i)
			var pos := brush.path(start, dest, transit)
			var expected := _project(start).lerp(_project(dest), transit)
			assert_lt(_project(pos).distance_to(expected), .00001)
			assert_gt(transit, prev)
			prev = transit
		assert_eq(prev, 1.)


func _project(p: Vector3) -> Vector2:
	return Vector2(p.x, p.y) / -p.z


func test_only_a_hit_keeps_the_contact_sparks_after_the_bolt_fades() -> void:
	var camera := Camera3D.new()
	var trace := RelayCurrent02.new()
	add_child(camera)
	add_child(trace)
	for aimed: bool in [false, true]:
		var d := RelayRun02.new()
		var cmd := RelayCommand02.new()
		if aimed:
			var v := d.course.flights[0].position - d.eye
			d.aim = Vector2(atan2(v.x, -v.z), asin(v.normalized().y))
		cmd.pulse = true
		for i: int in RelayRun02.PULSE + 1:
			d.advance(cmd)
			cmd.pulse = false
			camera.position = d.eye
			var before := d.report()
			trace.update(d, camera, d.eye + Vector3(.1, -.03, -.21), false)
			assert_eq(before, d.report())
			if i == 0:
				assert_eq(d.struck != null, aimed)
				assert_true(trace.visible)
			if i == 9:
				assert_eq(trace.visible, aimed)
		assert_false(trace.visible)
	camera.free()
	trace.free()


func test_squeeze_moves_the_index_and_opens_the_cooler_with_both_wrists_seated() -> void:
	var rig := RelaySpool02.new()
	add_child(rig)
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	for i: int in 21:
		d.advance(cmd)
		rig.pose(d, cmd.aim, false)
	var index := rig._right._tips[0].rotation.y
	var hinge := rig._fins[0].rotation.x
	cmd.pulse = true
	for i: int in 4:
		d.advance(cmd)
		rig.pose(d, cmd.aim, false)
		var support := rig._support.transform * RelayMagnet02.rest_pose().affine_inverse()
		assert_lt(rig._right.seat.origin.distance_to(support * RelayMagnet02.STARBOARD), .00001)
		assert_lt(rig._left.seat.origin.distance_to(support * RelayMagnet02.PORT), .00001)
	assert_gt(rig._right._tips[0].rotation.y - index, .71)
	assert_gt(hinge - rig._fins[0].rotation.x, .46)
	assert_gt(rig.motion.slide, .41)
	rig.free()


func test_cartridge_follows_the_palm_during_extraction_and_reseats_after_one_turn() -> void:
	var rig := RelaySpool02.new()
	add_child(rig)
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	var toss := .0
	var pin := .0
	var calm := RelayGesture02.new()
	var biggest_arc := .0
	cmd.pulse = true
	for i: int in RelayRun02.CELLS * RelayRun02.PULSE + RelayRun02.VENT:
		d.advance(cmd)
		if d.vent > 0:
			cmd.pulse = false
		rig.pose(d, cmd.aim, false)
		calm.advance(d, cmd.aim, true, true)
		var distance := rig._reel.position.distance_to(rig._left.seat.origin)
		if rig.motion.pull > .0 and rig.motion.arc < .0001:
			pin = maxf(distance, pin)
		toss = maxf(distance, toss)
		biggest_arc = maxf(biggest_arc, calm.arc)
	assert_lt(pin, .00001)
	assert_gt(toss, .232)
	assert_gt(biggest_arc, .23)
	assert_lt(biggest_arc, .5)
	assert_eq(calm.turn_reel, .0)
	assert_eq(d.cells, RelayRun02.CELLS)
	assert_eq(rig.motion.pull, .0)
	assert_lt(rig._reel.position.distance_to(rig._left.seat.origin), .00001)
	rig.free()


func test_rewind_shortcut_can_fire_before_the_catch_and_keeps_all_ten_cells_until_then() -> void:
	var d := RelayRun02.new()
	var c := RelayCommand02.new()
	var g := RelayGesture02.new()
	c.pulse = true
	for i: int in 190:
		d.advance(c)
		g.advance(d, c.aim, false, true)
		if d.vent == 42:
			break
	assert_gt(g.arc, .94)
	assert_gt(g.open, .9)
	c.pulse = false
	c.wind = true
	d.advance(c)
	g.advance(d, c.aim, false, true)
	assert_eq(d.cells, RelayRun02.CELLS)
	c.pulse = true
	c.wind = false
	d.advance(c)
	g.advance(d, c.aim, false, true)
	assert_true(d.rewind.amplified)
	assert_eq(d.cells, RelayRun02.CELLS - 1)
	assert_gt(g.pull, .25)
	assert_gt(g.feedback, 1.)
	for i: int in 10:
		d.advance(c)
		g.advance(d, c.aim, false, true)
	assert_eq(g.pull, .0)
	assert_eq(g.winding, .0)


func test_rapid_turns_and_firing_keep_the_fork_outside_the_sight_center() -> void:
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	var rig := RelaySpool02.new()
	add_child(rig)
	cmd.pulse = true
	var gap := INF
	for tick: int in 174:
		cmd.aim = Vector2(.084 * sin(tick * .33), .084 * cos(tick * .22))
		cmd.motion = Vector2(signf(sin(tick * .15)), cos(tick * .41))
		cmd.hop = tick % 57 == 0
		d.advance(cmd)
		rig.pose(d, cmd.aim, false)
		for tine: MeshInstance3D in rig._prongs:
			var tip := tine.global_transform * Vector3(.009, .113, -.276)
			var radius := .028 * rig.scale.x
			gap = minf(gap, (Vector2(tip.x, tip.y).length() - radius) / -tip.z)
	assert_gt(gap, .036)
	rig.free()


func test_confirmed_tags_wait_for_the_bolt_but_simulation_never_waits() -> void:
	var dashboard := RelayDashboard02.new()
	var d := RelayRun02.new()
	var c := RelayCommand02.new()
	var pilot := RelayPilot02.new()
	dashboard.state = d
	dashboard.sync()
	for i: int in 90:
		pilot.steer(d, c)
		d.advance(c)
		dashboard.sync()
		if d.tagged > 0:
			break
	assert_eq(d.tagged, 1)
	assert_eq(dashboard.tags, 0)
	for i: int in RelayCurrent02.CONTACT:
		assert_true(RelayCurrent02.in_flight(d))
		assert_eq(dashboard.tags, 0)
		d.advance(c)
		dashboard.sync()
	assert_false(RelayCurrent02.in_flight(d))
	assert_eq(dashboard.tags, d.tagged)
	assert_eq(dashboard.chain, d.combo)
	dashboard.free()
