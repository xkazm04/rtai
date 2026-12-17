extends GutTest
## Compare the actual art, a banked witness and the roll arc with gameplay.
const BODY := preload("res://dev/field/exit/muscle.gd")
const CARGO := preload("res://dev/field/exit/cargo_cast.gd")


func test_mesh_sizes_are_covered_by_the_solver() -> void:
	var tires: AABB = ExitCast04.new().wheel().get_aabb()
	assert_lte(1.387 + tires.end.x * .974, ExitHull04.PLAYER.x)
	for model: BODY.Model in [BODY.Model.RIVET, BODY.Model.WING, BODY.Model.COMET]:
		var art := BODY.new().body(Color.WHITE, model).get_aabb()
		var size := ExitHull04.PLAYER if model == BODY.Model.RIVET else ExitHull04.RIVAL / .94
		assert_lt(art.end.x, size.x)
		assert_lt(-art.position.x, size.x)
		assert_lt(-art.position.z, size.y)
		# Rivet trails a loose chain that is deliberately outside the solid trunk.
		if model != BODY.Model.RIVET:
			assert_lt(art.end.z, size.y)
	var tug := CARGO.new().tug().get_aabb()
	assert_lte(tug.end.x * ExitHull04.TUG_SCALE, ExitHull04.TUG.x)
	assert_lte(tug.end.z, ExitHull04.TUG.y)
	assert_lte(-tug.position.z, ExitHull04.TUG.y)


func test_spark_is_pinned_between_the_contact_faces_even_on_a_bank() -> void:
	var field := ExitChase04.new().rivals
	var strike := field.pack.marks[0]
	var a := field.pack.bodies[0]
	var b := field.pack.bodies[1]
	var base := Transform3D(Basis(Vector3.BACK, .24), Vector3(20., 4., 17.))
	a.center = ExitHull04.plan(base.origin)
	a.right = Vector2.RIGHT
	a.half = Vector2(2., 2.8)
	b.center = a.center + Vector2(3.21, 1.42)
	b.right = a.right
	b.half = Vector2(1.7, 2.5)
	b.rise = .17
	strike.sample(a, b, Vector2.RIGHT, base)
	var mark: Vector3 = strike.pose.origin - base.origin
	assert_almost_eq(mark.x, 1.755, .001)
	assert_almost_eq(mark.z, -.86, .001)
	assert_almost_eq(mark.dot(base.basis.y), .583, .001)
	b.center += Vector2(12., 1.)
	assert_eq(strike.pose.origin, base.origin + mark)


func test_airborne_roll_follows_one_arc_while_roof_and_wheels_trade_places() -> void:
	var race := ExitChase04.new()
	var field := race.rivals
	for closing: float in [4.1, 16.]:
		race.dash = 24
		field.spin(race, 0, 1., 1., closing)
		assert_true(field.flipped[0])
		var last: float = field.pivot(0)
		var ascending: bool = true
		var descending: bool = true
		var floor_clear: bool = true
		for i: int in range(84, -1, -1):
			field.roll[0] = i
			var height: float = field.pivot(0)
			floor_clear = floor_clear and (i == 0 or field.clearance(0) > .0)
			if i > 42:
				ascending = ascending and height > last
			elif i < 42:
				descending = descending and height < last
			last = height
		assert_true(ascending)
		assert_true(descending)
		assert_true(floor_clear)
		assert_almost_eq(last, .92, .001)


func test_post_impact_slide_rebounds_only_from_an_intact_gate_on_the_same_deck() -> void:
	var race := ExitChase04.new()
	var crowd := race.crowd
	var gate := ExitFreight04.Drop.new()
	gate.kind = ExitFreight04.Kind.BLOCK
	gate.s = 330.
	gate.x = 3.
	race.freight.items.clear()
	race.freight.items.append(gate)
	race.rivals.pack.begin(race)
	crowd.count = 5
	for i: int in crowd.count:
		crowd.impact[i] = 48
		crowd.s[i] = 328.1
		crowd.x[i] = 3.
		crowd.launch[i] = 36.
	crowd.route[1] = -1
	crowd.x[2] = -2.
	crowd.impact[3] = 18
	for i: int in 4:
		crowd._tumble.scatter(i, race)
	assert_lt(crowd.s[0], 328.5)
	assert_lt(crowd.launch[0], .0)
	assert_eq(gate.hit, -1)
	gate.hit = 1
	crowd._tumble.scatter(4, race)
	for i: int in range(1, 5):
		assert_gt(crowd.s[i], 328.5)
		assert_eq(crowd.launch[i], 36.)
	assert_eq(crowd.hits + crowd.rival_hits + race.struck, 0)


func test_two_throws_at_the_same_barricade_part_sideways_on_rebound() -> void:
	var race := ExitChase04.new()
	var crowd := race.crowd
	race.rivals.pack.begin(race)
	crowd.count = 2
	for i: int in crowd.count:
		crowd.impact[i] = 48
		crowd.s[i] = 328.1
		crowd.x[i] = 3. + .085 * i
		crowd.launch[i] = 36.
		crowd._tumble.scatter(i, race)
	for tick: int in 5:
		for i: int in crowd.count:
			crowd._tumble.scatter(i, race)
	assert_lt(crowd.s[0], 328.)
	assert_lt(crowd.s[1], 328.)
	assert_gt(crowd.x[1] - crowd.x[0], 1.)
	assert_eq(crowd.hits + crowd.rival_hits + race.struck, 0)
