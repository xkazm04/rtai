extends GutTest
## Rendering a hit must preserve the pose, the driver's contacts and the
## distance record, even on a frame deep into a wheel strike.
const DANCER := preload("res://dev/field/exit/dancer.gd")


func test_impact_stays_articulated_and_preserves_simulation() -> void:
	for style: int in 3:
		_arc(style, false)
		_arc(style, true)


func _arc(style: int, roll: bool) -> void:
	var race := ExitChase04.new()
	var dancer := DANCER.new()
	var crowd := race.crowd
	crowd.kind[0] = style
	crowd.flee[0] = -4.7 if style == 0 else 6.1
	crowd.launch[0] = 38.3
	crowd.runs[0] = int(roll)
	crowd.s[0] = 4.
	var valid := true
	var gap: float = .0
	var max_rise: float = .0
	for tick: int in 86:
		race.tick = tick
		var age: int = maxi(0, tick - 18)
		var t: float = age * SimClock.TICK_DT
		crowd.impact[0] = age
		var y: float = maxf(-.66, -8.7 * t if roll else t * (11.4 - 15.7 * t))
		crowd.height[0] = y
		dancer.trace(race, 0, false)
		for p: Transform3D in dancer.parts:
			valid = valid and p.is_finite()
		gap = maxf(gap, _joint_error(dancer.parts))
		max_rise = maxf(max_rise, dancer.parts[0].origin.y)
	assert_true(valid)
	assert_lt(gap, .002)
	assert_eq(crowd.s[0], 4.)
	assert_eq(crowd.impact[0], 67)
	assert_eq(race.tick, 85)
	assert_eq(crowd.hits, 0)
	if roll:
		assert_lt(max_rise, 1.15)
	else:
		assert_gt(max_rise, 2.52)


func _joint_error(parts: Array[Transform3D]) -> float:
	var gap: float = .0
	for i: int in [2, 4, 6, 8]:
		var radius: float = .323 if i % 4 == 0 else .43
		var first: Vector3 = parts[i].origin
		var second: Vector3 = parts[i + 1].origin
		gap = maxf(gap, absf(first.distance_to(second) - radius))
	return gap


func test_visual_frames_follow_banks_and_both_branches() -> void:
	var road := ExitRoad04.new()
	var cache := preload("res://dev/field/exit/road_view.gd").new()
	var error: float = 0.
	var tilt: float = 0.
	for point: int in range(-10, 2810):
		var s: float = point + .247 + .5 * (point % 2)
		for branch: int in [-1, 1]:
			var route: int = branch if ExitRoad04.split(s) else 0
			var x: float = branch * 6.92
			var exact := road.frame(s, route, x)
			var view := cache.frame(s, route, x)
			error = maxf(error, exact.origin.distance_to(view.origin))
			tilt = maxf(tilt, exact.basis.y.angle_to(view.basis.y))
	assert_lt(error, .006)
	assert_lt(tilt, .007)


func test_sheltering_at_the_rail_lowers_the_body_without_moving_the_runner() -> void:
	var race := ExitChase04.new()
	var dancer := DANCER.new()
	var crowd := race.crowd
	crowd.kind[0] = 2
	crowd.s[0] = 3.
	crowd.x[0] = 7.43
	crowd.flee[0] = 4.7
	for tick: int in 29:
		race.tick = tick
		dancer.trace(race, 0, true)
	assert_lt(dancer.parts[0].origin.y, .837)
	assert_lt(_joint_error(dancer.parts), .002)
	assert_almost_eq(crowd.x[0], 7.43, .001)
	assert_eq(crowd.s[0], 3.)
	assert_eq(crowd.hits, 0)


func test_moving_bodies_keep_one_surface_and_fit_the_shared_axles() -> void:
	const BODY := preload("res://dev/field/exit/muscle.gd")
	for model: BODY.Model in [BODY.Model.RIVET, BODY.Model.WING, BODY.Model.COMET]:
		var shell := BODY.new().body(Color.WHITE, model)
		var bounds := shell.get_aabb()
		assert_eq(shell.get_surface_count(), 1)
		assert_true(bounds.is_finite())
		assert_true(bounds.has_point(Vector3(0., .626, 1.71)))
		assert_true(bounds.has_point(Vector3(0., .461, -1.4)))
		assert_gt(bounds.position.y, -.034)
		assert_lt(bounds.size.x, 3.719)
