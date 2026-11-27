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


func test_tokenless_thug_waits_exactly_at_attack_range() -> void:
	LaunchArgs.parse(["--foe-sig=robot_thug"])
	var roster: EnemyRoster = EnemyRoster.shipped()
	var thug: EnemyRoster.Archetype = roster.archetype(&"robot_thug")
	var mind: SquadMind = SquadMind.new(Fighter.new(), thug, roster)
	var pit: EnemyPit = EnemyPit.new(roster, null)
	mind.agent.pos = Vector2.ZERO
	mind.agent.sees = true
	mind.agent.token = false
	pit.rivet_pos = Vector2(thug.attack_m, 0.0)
	assert_eq(mind.sig.velocity(mind, pit, null), Vector2.ZERO)
	pit.rivet_pos = Vector2(thug.attack_m + 0.01, 0.0)
	assert_ne(mind.sig.velocity(mind, pit, null), Vector2.ZERO)
