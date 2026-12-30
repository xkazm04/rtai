extends GutTest
## n45 spread-in: a wave starts outside the picture from both ends of the street, nobody on a
## mate's feet, and every runner keeps his own line on the way in (SquadWalkInBerths, SquadEntry).

const STREET: Rect2 = Rect2(-60, -5.55, 90, 11.1)
const POINTS: Array[Vector2] = [Vector2(24, 0), Vector2(20, -4.5), Vector2(18, 4.5)]


func before_each() -> void:
	LaunchArgs.parse(["--walk-in-n45=on"])


func after_each() -> void:
	LaunchArgs.parse()


func _arena(ground: Rect2 = STREET) -> CombatArena:
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-60, -8, 160, 16), [], null, 0.45)
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.squad_ai.pit.bounds = ground
	arena.rivet.pos = Vector2.ZERO
	return arena


## A block's wave: every man at one of its few points, as GauntletLiveWave puts them.
func _wave(arena: CombatArena, kinds: Array[StringName]) -> Array[Fighter]:
	var walk: SquadWalkIn = SquadWalkIn.new()
	walk.berths.begin(kinds, arena.squad_ai.pit.roster)
	var men: Array[Fighter] = []
	for i: int in kinds.size():
		var at: Vector2 = POINTS[i % POINTS.size()]
		var foe: Fighter = arena.squad_ai.spawn_member(arena, at, kinds[i])
		foe.pos = at
		walk.enter(foe, at, arena, func(p: Vector2) -> Vector2: return p, true)
		assert_true(walk.outside(foe.pos, arena.rivet.pos), "%s is in the picture" % foe.pos)
		men.append(foe)
	return men


func _of(kind: StringName, count: int) -> Array[StringName]:
	var kinds: Array[StringName] = []
	for i: int in count:
		kinds.append(kind)
	return kinds


func _nearest(men: Array[Fighter]) -> float:
	var near: float = INF
	for a: int in men.size():
		for b: int in a:
			near = minf(near, men[a].pos.distance_to(men[b].pos))
	return near


func _behind(men: Array[Fighter]) -> int:
	return men.filter(func(f: Fighter) -> bool: return f.pos.x < 0.0).size()


func test_a_wave_starts_apart_and_from_both_ends_of_the_street() -> void:
	var men: Array[Fighter] = _wave(_arena(), _of(&"patrol_cop", 15))
	assert_gte(_nearest(men), SquadWalkInBerths.GAP_M - 0.02)
	assert_eq(_behind(men), 6, "two in five")


func test_with_no_street_behind_him_all_come_from_ahead_still_apart() -> void:
	var men: Array[Fighter] = _wave(_arena(Rect2(-10, -5.55, 45, 11.1)), _of(&"patrol_cop", 12))
	assert_gte(_nearest(men), SquadWalkInBerths.GAP_M - 0.02)
	assert_eq(_behind(men), 0)


func test_the_first_gun_comes_from_ahead() -> void:
	assert_eq(_behind(_wave(_arena(), _of(&"contractor", 1))), 0)
	assert_eq(_behind(_wave(_arena(), _of(&"contractor", 2))), 1)


func test_slow_kinds_fists_and_rooted_guns_are_not_sent_round() -> void:
	for kind: StringName in [&"shield_robot", &"robot_thug", &"riot_cop", &"sentry_turret"]:
		assert_eq(_behind(_wave(_arena(), _of(kind, 5))), 0, kind)


func test_slow_men_start_in_front_of_quick_ones_wherever_the_roster_has_them() -> void:
	var kinds: Array[StringName] = _of(&"patrol_cop", 4)
	kinds.append_array(_of(&"robot_thug", 3))
	var men: Array[Fighter] = _wave(_arena(), kinds)
	assert_gte(_nearest(men), SquadWalkInBerths.GAP_M - 0.02)
	var edge: float = SquadWalkIn.new().reach().x
	for foe: Fighter in men:
		var back: float = foe.pos.x - edge
		if foe.archetype == &"robot_thug":
			assert_lt(back, SquadWalkInBerths.ROW_M, "in the front row")
		elif back > 0.0:
			assert_gte(back, SquadWalkInBerths.ROW_M)


func test_each_runner_keeps_his_own_line_until_he_is_near() -> void:
	var arena: CombatArena = _arena()
	var men: Array[Fighter] = _wave(arena, _of(&"patrol_cop", 6))
	var entry: SquadEntry = arena.squad_ai.pit.tactics.entry
	for foe: Fighter in men:
		var agent: EnemyAgent = arena.squad_ai.minds[foe.id].agent
		agent.pos = foe.pos
		var to: Vector2 = entry.waypoint(agent, arena.squad_ai.pit)
		assert_almost_eq(to.y, foe.pos.y, 0.01)
		assert_eq(signf(to.x), signf(foe.pos.x), "never past Rivet")
		assert_lt(to.length(), entry.close[foe.id], "near enough for the run to end")
		agent.pos = to
	arena.squad_ai.pit.agents.assign(
		men.map(func(f: Fighter) -> EnemyAgent: return arena.squad_ai.minds[f.id].agent)
	)
	entry.note(arena.squad_ai.pit)
	assert_true(entry.inbound.is_empty())
	assert_true(entry.lines.is_empty())


## Found with every n45 switch on: the street's boss wave names Torque, who has no roster row.
func test_a_boss_in_the_wave_is_nobody_who_walks_in() -> void:
	var arena: CombatArena = _arena()
	var berths: SquadWalkInBerths = SquadWalkInBerths.new()
	berths.begin([&"torque"], arena.squad_ai.pit.roster)
	assert_false(SquadWalkInBerths.slow(arena.squad_ai.pit.roster.archetype(&"torque")))
	assert_eq(berths.back_m, 0.0)
