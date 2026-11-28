extends GutTest


func after_each() -> void:
	LaunchArgs.parse()


func test_stage_cap_clears_the_shipped_signature() -> void:
	LaunchArgs.parse([])
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	assert_eq(roster.signature, "robot_thug+riot_cop+swat+robot_gunner+contractor+shield_robot")
	var stage_cap: int = roster.max_shooters
	roster.max_shooters = stage_cap
	assert_eq(roster.signature, "none")
	assert_false(FoeSig.on(roster, &"riot_cop"))
	assert_false(FoeSig.on(roster, &"shield_robot"))
	LaunchArgs.parse(["--foe-sig=riot_cop"])
	assert_true(FoeSig.on(roster, &"riot_cop"))


func test_flag_overrides_the_squad_default() -> void:
	LaunchArgs.parse([])
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var session: GauntletSession = GauntletSession.open_street(bus, data, GauntletRun.new())
	var roster: EnemyRoster = session.stage.arena.squad_ai.pit.roster
	assert_eq(roster.max_shooters_share, 0.9)
	assert_true(roster.cover_sticky)
	for kind: StringName in [
		&"robot_thug", &"riot_cop", &"swat", &"robot_gunner", &"contractor", &"shield_robot"
	]:
		assert_true(FoeSig.on(roster, kind), kind)
	for kind: StringName in [&"patrol_cop", &"rocket_trooper"]:
		assert_false(FoeSig.on(roster, kind), kind)
	LaunchArgs.parse(["--foe-sig=none"])
	for kind: StringName in roster.archetypes:
		assert_false(FoeSig.on(roster, kind), kind)
	LaunchArgs.parse(["--foe-sig=all"])
	assert_true(FoeSig.on(roster, &"patrol_cop"))
	session.close()


func test_flag_selects_exact_kind_ids() -> void:
	var roster: EnemyRoster = EnemyRoster.new()
	LaunchArgs.parse(["--foe-sig=robot_thug+swat"])
	assert_true(FoeSig.on(roster, &"robot_thug"))
	assert_true(FoeSig.on(roster, &"swat"))
	assert_false(FoeSig.on(roster, &"robot"))
	assert_false(FoeSig.on(roster, &"riot_cop"))


func test_unsigned_rows_and_default_hooks_leave_the_squad_in_control() -> void:
	assert_null(FoeSig.make(EnemyRoster.shipped(EnemyRoster.TABLE, true).archetype(&"contractor")))
	var sig: FoeSig = FoeSig.new()
	assert_eq(sig.velocity(null, null, null), Vector2.INF)
	assert_true(sig.may_fire(null, 0))
	assert_eq(sig.turn_cap(null), -1.0)
	assert_eq(sig.separation(Vector2.ONE, Vector2.RIGHT), Vector2.ONE)


func test_thug_closes_with_or_without_a_token_and_from_the_side() -> void:
	LaunchArgs.parse(["--foe-sig=robot_thug"])
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var thug: EnemyRoster.Archetype = roster.archetype(&"robot_thug")
	var mind: SquadMind = SquadMind.new(Fighter.new(), thug, roster)
	var pit: EnemyPit = EnemyPit.new(roster, null)
	mind.agent.sees = true
	assert_true(mind.sig is FoeSigCharge)
	assert_eq(thug.sig.kind, &"charge")
	for i: int in 3:
		mind.agent.token = (i == 0)
		pit.rivet_pos = Vector2(7, 5) if i == 2 else Vector2(0, -7)
		var desired: Vector2 = mind.velocity(pit, null, 0.0)
		var toward: Vector2 = mind.agent.pos.direction_to(pit.rivet_pos)
		assert_almost_eq(desired.length(), thug.speed_mps, 0.0001)
		assert_lt(absf(rad_to_deg(desired.angle_to(toward))), 10.0)
	pit.rivet_pos = Vector2.RIGHT * thug.attack_m
	var orbit: Vector2 = mind.velocity(pit, null, 0.0)
	assert_gt(absf(orbit.y), absf(orbit.x) * 2.0, "token-less thug circles at claw range")
	assert_eq(mind.sig.separation(Vector2(-4, 3), Vector2(7, 0)), Vector2(0, 3))
	LaunchArgs.parse(["--foe-sig=none"])
	assert_null(SquadMind.new(Fighter.new(), thug, roster).sig)


func test_blind_charge_uses_the_minds_route_budget() -> void:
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
	assert_true(mind.velocity(pit, map, 0.0).is_finite())
	assert_true(mind.route_pending)
	assert_eq(map.searches, 0)
	mind.search_ceiling = 1
	mind.retry_route(map)
	var routed: Vector2 = mind.velocity(pit, map, 0.0)
	assert_eq(map.searches, 1)
	assert_false(mind.route_pending)
	assert_ne(routed.y, 0.0)
