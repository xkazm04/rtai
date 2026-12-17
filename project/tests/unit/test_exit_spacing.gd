extends GutTest
## Full race replay, including the real switches into and out of the fork.
## Check the final positions independently from the contact response itself.


func test_pilot_never_shares_asphalt_with_another_driver_or_an_unhit_runner() -> void:
	_replay(false)
	_replay(true)


func test_escape_toward_the_far_face_cannot_use_the_nearer_penetration() -> void:
	var a := ExitHull04.new()
	var b := ExitHull04.new()
	a.half = ExitHull04.PLAYER
	b.half = ExitHull04.RIVAL
	a.right = Vector2.RIGHT
	b.right = Vector2.RIGHT
	b.center = Vector2(.31, -1.32)
	var ahead := a.push(b, Vector2.DOWN)
	assert_gt(ahead.y, a.half.y + b.half.y + 1.32)
	b.center += ahead
	assert_eq(a.push(b), Vector2.ZERO)


func test_three_abreast_are_separated_even_after_the_merge_taper_closes() -> void:
	for side: int in [-1, 1]:
		var race := ExitChase04.new()
		race.s = 1519.68
		race.route = side
		race.x = 3.39 * side
		race.grip.slide = -4.87 * side
		race.grip.yaw = .193 * side
		var field := race.rivals
		field.pink = ExitRoad04.FORK - .1
		field.cyan = ExitRoad04.FORK - .1
		for i: int in 2:
			field.nudge(i, Vector2(4. * side - field.lane(i), .0))
			field.nudge(i, Vector2(.0, race.s + .47 * i - field.dist(i)))
			field.nudge(i, Vector2(-4. * side if i else 3.8 * side, .0))
			assert_eq(field.route(i), side)
		race.contacts.rails(race)
		field.pack.begin(race)
		field.pack.resolve(race)
		for i: int in 3:
			var body: ExitHull04 = field.pack.bodies[i]
			assert_false(_inside(body, field.pack.bodies[(i + 1) % 3]))
			assert_false(_rail(race, i))


func _replay(high: bool) -> void:
	var race := ExitChase04.new()
	var result: StringName
	var clips: int = 0
	var misses: int = 0
	var walls: int = 0
	var movement: float = .0
	while result == &"" and race.tick < race.TIME:
		var drive := race.pilot()
		if high and race.s > ExitRoad04.FORK - 72. and race.s < ExitRoad04.FORK:
			drive.x = clampf((-3.1 - race.x - race.slide * .18) * .39, -1., 1.)
		result = race.advance(drive, not high and race.drivers.horn(race))
		var pack := race.rivals.pack
		for i: int in 3:
			var body: ExitHull04 = pack.bodies[i]
			movement = maxf(movement, body.start.distance_to(body.center))
			if _inside(body, pack.bodies[(i + 1) % 3]):
				clips += 1
			if _rail(race, i):
				walls += 1
			if _miss(race, i):
				misses += 1
	assert_eq(result, &"win")
	assert_gt(race.rivals.flips, 0)
	assert_lt(movement, 1.04, "check for a sudden correction at the split or merge")
	assert_eq(clips, 0, "oriented body overlaps")
	assert_eq(misses, 0, "upright runners inside active envelopes")
	assert_eq(walls, 0, "body corners over a rail")


func _inside(a: ExitHull04, b: ExitHull04) -> bool:
	var gap: Vector2 = b.center - a.center
	if gap.length_squared() > 49.:
		return false
	var cosine: float = absf(a.right.dot(b.right))
	var sine: float = absf(a.right.cross(b.right))
	for shape: ExitHull04 in [a, b]:
		var other: ExitHull04 = b if shape == a else a
		var x: float = other.half.x * cosine + other.half.y * sine
		var y: float = other.half.y * cosine + other.half.x * sine
		if absf(gap.dot(shape.right)) >= shape.half.x + x - .001:
			return false
		if absf(gap.cross(shape.right)) >= shape.half.y + y - .001:
			return false
	return true


func _rail(race: ExitChase04, id: int) -> bool:
	var field := race.rivals
	var s: float = race.s if id == 0 else field.dist(id - 1)
	var x: float = race.x if id == 0 else field.lane(id - 1)
	var side: int = race.route if id == 0 else field.route(id - 1)
	var body: ExitHull04 = field.pack.bodies[id]
	if x * side < 0. and minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s) < 6.:
		return false
	var width: float = ExitRoad04.width(s) if side else ExitRoad04.EDGE
	var across: Vector2 = Vector2.from_angle(-ExitRoad04.angle(s, side))
	return absf(x) * width / ExitRoad04.EDGE + body.radius(across) > width + .001


func _miss(race: ExitChase04, id: int) -> bool:
	var pack := race.rivals.pack
	var shape: ExitHull04 = pack.bodies[id]
	var s: float = race.s if id == 0 else race.rivals.dist(id - 1)
	if shape.rise > 1.75:
		return false
	var c := race.crowd
	for i: int in c.count:
		if c.impact[i] or absf(c.s[i] - s) > 4.:
			continue
		var pt := ExitHull04.plan(pack.road.point(c.s[i], c.route[i], c.x[i]))
		var gap: Vector2 = pt - shape.center
		if absf(gap.dot(shape.right)) >= shape.half.x + .14:
			continue
		if absf(gap.cross(shape.right)) < shape.half.y + .14:
			return true
	return false
