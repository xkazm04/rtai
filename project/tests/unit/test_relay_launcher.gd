extends GutTest
## Grip sockets belong to the launcher. Both arms may flex independently but
## a full turn, boost or recoil must not pull the fingers off those sockets.


func test_clamped_from_first_frame_through_repeat_fire_and_hard_turns() -> void:
	var spool := RelaySpool02.new()
	add_child(spool)
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	cmd.pulse = true
	var gap := 0.
	var clearance := 1.
	var near := 1.
	for i: int in 242:
		cmd.aim = Vector2(sin(i * .079), cos(i * .054)).limit_length() * .159
		cmd.hop = i % 57 == 11
		cmd.motion = Vector2(signf(sin(i * .089)), -1.)
		d.advance(cmd)
		spool.pose(d, cmd.aim, false)
		var rot := spool._support.transform * RelayMagnet02.rest_pose().affine_inverse()
		var right := spool._right.seat.origin.distance_to(rot * RelayMagnet02.STARBOARD)
		gap = maxf(gap, right)
		if d.vent == 0 and spool.motion.winding == .0:
			var left := spool._left.seat.origin.distance_to(rot * RelayMagnet02.PORT)
			gap = maxf(gap, left)
		var lens := spool._support.transform * Vector3(0., 0., .042)
		clearance = minf(clearance, -lens.z * .731 - lens.x - .085)
		var muzzle := spool.to_local(spool.muzzle.global_position)
		near = minf(near, Vector2(muzzle.x, muzzle.y).length() / -muzzle.z)
	assert_lt(gap, .00001)
	assert_gte(clearance, -.00001)
	assert_gt(near, .096)
	assert_gt(d.pulses, 10)
	spool.free()


func test_support_palm_faces_up_only_during_the_ordinary_flip() -> void:
	var spool := RelaySpool02.new()
	add_child(spool)
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	cmd.pulse = true
	var high := .0
	var up := 1.
	var calm := RelayGesture02.new()
	var ordinary := .0
	var stopped := .0
	for i: int in 212:
		d.advance(cmd)
		if d.vent > 0:
			cmd.pulse = false
		spool.pose(d, cmd.aim, false)
		calm.advance(d, cmd.aim, true, true)
		if i < 10:
			ordinary = maxf(ordinary, spool.motion.support.origin.z)
			stopped = maxf(stopped, calm.support.origin.z)
		if spool.motion.arc > .97:
			high = maxf(high, spool._reel.position.y - spool._left.seat.origin.y)
			up = minf(up, spool._left.seat.basis.z.y)
	assert_gt(high, .247)
	assert_lt(up, -.8)
	assert_gt(spool._left.seat.basis.z.y, .41)
	assert_gt(ordinary, .044)
	assert_lt(stopped, ordinary * .21)
	spool.free()


func test_three_support_fingers_curve_under_the_cassette_during_a_pulse() -> void:
	var spool := RelaySpool02.new()
	add_child(spool)
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	cmd.pulse = true
	var widest := .0
	var farthest := .0
	for i: int in RelayRun02.PULSE * 3:
		d.advance(cmd)
		spool.pose(d, cmd.aim, false)
		for index: int in 3:
			var pad := spool._left._tips[index]
			var tip := Vector3(RelayGauntlet02.HOOK, 0, -.011)
			var local := spool._reel.to_local(pad.to_global(tip))
			widest = maxf(widest, Vector2(local.x, local.z).length())
			farthest = maxf(farthest, absf(local.y))
			assert_lt(local.z, .0)
	assert_lt(widest, .042)
	assert_lt(farthest, .052)
	spool.free()


func test_shortcut_still_leaves_time_for_the_reel_to_land() -> void:
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	var motion := RelayGesture02.new()
	cmd.pulse = true
	var landing := 0
	for i: int in 180:
		cmd.wind = d.vent == 42
		d.advance(cmd)
		motion.advance(d, cmd.aim, false, true)
		if d.rewind.success_tick > 0 and not landing and motion.pull <= .0:
			landing = d.tick - d.rewind.success_tick
	assert_gte(landing, 8)
	assert_lt(landing, RelayRun02.PULSE)
	assert_true(d.rewind.wins == 1)
