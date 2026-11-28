extends GutTest


func _pilot() -> DodgePilot:
	var p: DodgePilot = DodgePilot.new()
	p.target = Vector2(5, 0)
	p.aim = Vector2(-1, 0)
	return p


func test_walks_in_then_stands() -> void:
	var p: DodgePilot = _pilot()
	assert_eq(p.plan(Vector2.ZERO), Vector2.RIGHT)
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)


func test_dodge_waits_for_the_react_window() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS + 1
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)
	assert_eq(p.dodges, 0)


func test_dodge_goes_sideways_for_dodge_ticks_then_back_in() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS
	var first: Vector2 = p.plan(Vector2(4, 0))
	assert_almost_eq(absf(first.y), 1.0, 0.001)
	assert_almost_eq(first.x, 0.0, 0.001)
	p.swing_left = 0
	for i: int in DodgePilot.DODGE_TICKS - 1:
		assert_eq(p.plan(Vector2(4, 0)), first)
	assert_eq(p.dodges, 1)
	assert_eq(p.plan(Vector2(4, 3)).x > 0.0, true)


func _fight(kind: StringName, sidestep: bool) -> SwingLog:
	var log: SwingLog = SwingLog.new()
	var rng: RandomNumberGenerator = RngRegistry.new(22).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard = log.damage
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2.ZERO, kind)
	arena.rivet.pos = foe.pos + Vector2.RIGHT
	var dodge_at: int = -1
	for tick: int in range(1, 900):
		if sidestep and foe.swing_left == 1:
			dodge_at = tick
			arena.rivet.pos += Vector2.DOWN * 3.0
		arena.step(tick)
		if tick == dodge_at:
			arena.damage(arena.rivet, 2.0, 99, &"pistol")
		log.observe(arena, foe, dodge_at)
		if not log.rows.is_empty():
			break
	return log


func test_thug_release_counts_the_melee_attacker() -> void:
	var log: SwingLog = _fight(&"robot_thug", false)
	assert_eq(log.rows.size(), 1)
	if not log.rows.is_empty():
		assert_string_contains(log.rows[0], "hit=1 attacker=1")


func test_riot_baton_release_counts_the_melee_attacker() -> void:
	var log: SwingLog = _fight(&"riot_cop", false)
	assert_eq(log.rows.size(), 1)
	if not log.rows.is_empty():
		assert_string_contains(log.rows[0], "hit=1 attacker=1")


func test_round_on_a_missed_strike_tick_is_excluded() -> void:
	var log: SwingLog = _fight(&"robot_thug", true)
	assert_eq(log.rows.size(), 1)
	if not log.rows.is_empty():
		assert_string_contains(log.rows[0], "hit=0 attacker=-1")
		assert_false(log.rows[0].contains("dodge=-1"))
