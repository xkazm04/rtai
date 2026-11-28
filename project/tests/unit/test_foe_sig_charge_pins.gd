extends GutTest


func after_each() -> void:
	LaunchArgs.parse()


func test_sighting_rivet_drops_the_blind_route() -> void:
	LaunchArgs.parse(["--foe-sig=robot_thug"])
	var roster: EnemyRoster = EnemyRoster.shipped()
	var pit: EnemyPit = EnemyPit.new(roster, null)
	var h: Fighter = Fighter.new()
	h.pos = Vector2(-4, 0)
	var mind: SquadMind = SquadMind.new(h, roster.archetype(&"robot_thug"), roster)
	var map: GuardRouteMap = GuardRouteMap.new(
		Rect2(-10, -10, 20, 20), [Rect2(-1, -2, 2, 4)], null, 0.45
	)
	pit.rivet_pos = Vector2(4, 0)
	assert_not_null(mind.velocity(pit, map, 0.0))
	mind.search_ceiling = 1
	mind.retry_route(map)
	assert_not_null(mind.velocity(pit, map, 0.0))
	assert_true(mind.destination().is_finite(), "blind thug holds a route")
	mind.agent.sees = true
	assert_not_null(mind.velocity(pit, map, 0.0))
	assert_false(mind.destination().is_finite(), "sighted thug forgets the route")


func _thug_at(rivet_dx: float, token: bool, id: int) -> Array:
	LaunchArgs.parse(["--foe-sig=robot_thug"])
	var roster: EnemyRoster = EnemyRoster.shipped()
	var thug: EnemyRoster.Archetype = roster.archetype(&"robot_thug")
	var mind: SquadMind = SquadMind.new(Fighter.new(), thug, roster)
	var pit: EnemyPit = EnemyPit.new(roster, null)
	mind.agent.pos = Vector2.ZERO
	mind.agent.sees = true
	mind.agent.token = token
	mind.agent.id = id
	pit.rivet_pos = Vector2(rivet_dx, 0.0)
	return [mind.sig.velocity(mind, pit, null), thug]


func test_tokenless_thug_at_attack_range_circles_mostly_tangent() -> void:
	var probe: Array = _thug_at(1.0, false, 2)
	var thug: EnemyRoster.Archetype = probe[1]
	var r: Array = _thug_at(thug.attack_m, false, 2)
	var v: Vector2 = r[0]
	assert_gt(v.length(), 0.1, "keeps moving")
	assert_gt(absf(v.y), absf(v.x) * 2.0, "mostly tangent to the ray at Rivet")
	var odd: Array = _thug_at(thug.attack_m, false, 3)
	var w: Vector2 = odd[0]
	assert_lt(v.y * w.y, 0.0, "id parity picks the direction")


func test_tokenless_thug_beyond_the_band_charges_straight() -> void:
	var probe: Array = _thug_at(1.0, false, 2)
	var thug: EnemyRoster.Archetype = probe[1]
	var r: Array = _thug_at(thug.attack_m + 0.6, false, 2)
	var v: Vector2 = r[0]
	assert_eq(v, Vector2(thug.speed_mps, 0.0))


func test_token_thug_heads_straight_at_rivet_inside_range() -> void:
	var probe: Array = _thug_at(1.0, true, 2)
	var thug: EnemyRoster.Archetype = probe[1]
	var r: Array = _thug_at(thug.attack_m, true, 2)
	var v: Vector2 = r[0]
	assert_almost_eq(v.x, thug.speed_mps, 0.001)
	assert_almost_eq(v.y, 0.0, 0.001)


func test_circle_speed_and_ring_pull() -> void:
	var probe: Array = _thug_at(1.0, false, 2)
	var thug: EnemyRoster.Archetype = probe[1]
	var ring: Array = _thug_at(thug.attack_m + 0.3, false, 2)
	var v: Vector2 = ring[0]
	assert_almost_eq(v.x, 0.0, 0.001, "on the ring: pure tangent")
	assert_almost_eq(absf(v.y), 0.6 * thug.speed_mps, 0.001)
	var far: Array = _thug_at(thug.attack_m + 0.5, false, 2)
	var f: Vector2 = far[0]
	assert_almost_eq(f.x, 0.2 * 0.6 * thug.speed_mps, 0.001, "outside the ring: pulled in")
	assert_almost_eq(absf(f.y), 0.6 * thug.speed_mps, 0.001)
	var near: Array = _thug_at(0.5 * thug.attack_m, false, 2)
	var n: Vector2 = near[0]
	assert_almost_eq(n.x, 0.0, 0.001, "inside the ring: never pushed out")
	var edge: Array = _thug_at(thug.attack_m + 0.51, false, 2)
	var e: Vector2 = edge[0]
	assert_almost_eq(e.length(), thug.speed_mps, 0.001)
	assert_almost_eq(e.y, 0.0, 0.001)
