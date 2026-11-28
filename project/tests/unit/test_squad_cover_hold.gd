extends GutTest
## n32 foes: squad.cover_hold "sticky" (SquadCoverHold) against "legacy".

const BOX: Rect2 = Rect2(-4, -1, 1, 2)
const RIVET: Vector2 = Vector2(3.5, 0)
const SETTLE: int = 150


func _arena(sticky: bool) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [BOX], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var roster: EnemyRoster = arena.squad_ai.pit.roster
	roster.own_weapons = false
	roster.max_shooters = 0
	roster.cover_sticky = sticky
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	arena.rivet.pos = RIVET
	return arena


func _cop(arena: CombatArena) -> Fighter:
	var g: Fighter = arena.squad_ai.spawn_member(arena, Vector2(-6.5, 1), &"patrol_cop")
	g.pos = Vector2(-6.5, 1)
	g.cooldown = 0
	return g


## Steps SETTLE ticks, then the cop stands at its cover spot.
func _settle(arena: CombatArena) -> SquadMind:
	var g: Fighter = _cop(arena)
	for tick: int in SETTLE:
		arena.step(tick)
	var mind: SquadMind = arena.squad_ai.minds[g.id]
	assert_eq(mind.motion, EnemyAgent.State.COVER)
	assert_lt(mind.agent.pos.distance_to(mind.destination()), FoeGait.ARRIVED_M)
	return mind


func _run(arena: CombatArena, from: int, ticks: int) -> int:
	for tick: int in range(from, from + ticks):
		arena.step(tick)
	return from + ticks


func test_sticky_cop_keeps_its_spot_for_five_seconds() -> void:
	var arena: CombatArena = _arena(true)
	var mind: SquadMind = _settle(arena)
	var spot: Vector2 = mind.destination()
	for t: int in range(SETTLE, SETTLE + 300):
		arena.step(t)
		assert_eq(mind.destination(), spot)
		assert_lt(mind.agent.pos.distance_to(spot), FoeGait.ARRIVED_M)
	assert_eq(mind.motion, EnemyAgent.State.COVER)


func test_sticky_keeps_the_spot_when_rivet_shifts_but_legacy_re_picks() -> void:
	var spots: Array[Vector2] = []
	for sticky: bool in [true, false]:
		var arena: CombatArena = _arena(sticky)
		var mind: SquadMind = _settle(arena)
		var before: Vector2 = mind.destination()
		arena.rivet.pos = RIVET + Vector2(0, 1.5)
		@warning_ignore("return_value_discarded")
		_run(arena, SETTLE, 30)
		spots.append(before)
		spots.append(mind.destination())
	assert_eq(spots[1], spots[0], "sticky holds")
	assert_ne(spots[3], spots[2], "legacy re-picks the nearest spot")


func test_sticky_re_picks_within_half_a_second_when_the_box_stops_covering() -> void:
	var arena: CombatArena = _arena(true)
	var mind: SquadMind = _settle(arena)
	var spot: Vector2 = mind.destination()
	arena.rivet.pos = Vector2(-3.5, 8)
	@warning_ignore("return_value_discarded")
	_run(arena, SETTLE, 30)
	assert_ne(mind.destination(), spot)
	assert_eq(mind._hold.last, SquadCoverHold.LOST)


func test_sticky_leaves_when_rivet_comes_inside_danger() -> void:
	var arena: CombatArena = _arena(true)
	var mind: SquadMind = _settle(arena)
	var spot: Vector2 = mind.destination()
	arena.rivet.pos = mind.agent.pos + Vector2(-2.5, 0)
	@warning_ignore("return_value_discarded")
	_run(arena, SETTLE, 13)
	assert_ne(mind.destination(), spot)
	assert_eq(mind._hold.last, SquadCoverHold.NEAR)


func test_sticky_holder_given_a_token_runs_the_peek_flow() -> void:
	var arena: CombatArena = _arena(true)
	var mind: SquadMind = _settle(arena)
	arena.squad_ai.pit.roster.max_shooters = 1
	arena.squad_ai.pit.roster.cover_sticky = true
	var peeked: bool = false
	for t: int in range(SETTLE, SETTLE + 60):
		arena.step(t)
		peeked = peeked or (mind.agent.token and mind.motion != EnemyAgent.State.COVER)
	assert_true(peeked, "the holder leaves cover to get a line")
	assert_eq(mind._hold.last, SquadCoverHold.TOKEN)


func _hold(e: EnemyAgent, threat: Vector2) -> SquadCoverHold:
	var hold: SquadCoverHold = SquadCoverHold.new()
	var faces: Array[Rect2] = [BOX]
	hold.take(EnemySenses.cover_spot(BOX, threat, e.radius()), threat, e.radius(), faces)
	return hold


func _agent(at: Vector2) -> EnemyAgent:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	return EnemyAgent.make(1, roster.archetype(&"patrol_cop"), at)


func test_reason_keeps_a_covering_spot_in_range() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	var hold: SquadCoverHold = _hold(e, RIVET)
	assert_true(hold.held() and hold.events == 0)
	assert_eq(hold.box, BOX)
	assert_eq(SquadCoverHold.reason(hold, e, RIVET, false), SquadCoverHold.KEEP)


func test_reason_names_each_event() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	var hold: SquadCoverHold = _hold(e, RIVET)
	assert_eq(SquadCoverHold.reason(hold, e, RIVET, true), SquadCoverHold.PANIC)
	assert_eq(SquadCoverHold.reason(hold, e, Vector2(-3.5, 8), false), SquadCoverHold.LOST)
	assert_eq(SquadCoverHold.reason(hold, e, Vector2(-7, 0), false), SquadCoverHold.NEAR)
	var far: Vector2 = hold.spot + Vector2(e.arch.attack_m + 0.5, 0)
	assert_eq(SquadCoverHold.reason(hold, e, far, false), SquadCoverHold.FAR)
	var edge: Vector2 = hold.spot + Vector2(e.arch.attack_m - 0.01, 0)
	assert_eq(SquadCoverHold.reason(hold, e, edge, false), SquadCoverHold.KEEP)
	e.token = true
	assert_eq(SquadCoverHold.reason(hold, e, RIVET, false), SquadCoverHold.TOKEN)


func test_reason_near_edge_is_danger_m() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	var hold: SquadCoverHold = _hold(e, RIVET)
	var inside: Vector2 = Vector2(-5 - e.arch.danger_m + 0.05, 0)
	var outside: Vector2 = Vector2(-5 - e.arch.danger_m - 0.05, 0.0)
	assert_eq(SquadCoverHold.reason(hold, e, inside, false), SquadCoverHold.NEAR)
	assert_ne(SquadCoverHold.reason(hold, e, outside, false), SquadCoverHold.NEAR)


func test_another_box_still_covers_the_spot() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	var hold: SquadCoverHold = _hold(e, RIVET)
	var wall: Rect2 = Rect2(-6, 3, 2, 1)
	hold.boxes = [BOX, wall]
	assert_eq(SquadCoverHold.reason(hold, e, Vector2(-4.6, 8), false), SquadCoverHold.KEEP)
	hold.boxes = [BOX]
	assert_eq(SquadCoverHold.reason(hold, e, Vector2(-4.6, 8), false), SquadCoverHold.LOST)


func test_clear_drops_the_hold_and_keeps_the_last_reason() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	var hold: SquadCoverHold = _hold(e, RIVET)
	hold.clear(SquadCoverHold.FAR)
	assert_false(hold.held())
	assert_eq(hold.last, SquadCoverHold.FAR)
	hold.clear()
	assert_eq(hold.last, SquadCoverHold.FAR)


func test_flag_absent_reads_the_data_value() -> void:
	assert_true(SquadCoverHold.sticky("sticky"))
	assert_false(SquadCoverHold.sticky("legacy"))
	assert_false(SquadCoverHold.sticky(""))
	assert_true(EnemyRoster.shipped().cover_sticky, "shipped at sticky (n32 b8)")


## Sticky walks back only within RETURN_M (legacy always); 5 m off it strafes, free again (b5).
func test_sticky_holder_far_from_its_hide_strafes_out_the_blind() -> void:
	var e: EnemyAgent = _agent(Vector2(-5, 0))
	e.sees = true
	assert_true(SquadCoverHold.walks_back(true, e, e.pos + Vector2(0, SquadCoverHold.RETURN_M)))
	assert_false(SquadCoverHold.walks_back(true, e, e.pos + Vector2(0, 3.05)))
	for sticky: bool in [true, false]:
		var arena: CombatArena = _arena(sticky)
		var mind: SquadMind = _settle(arena)
		arena.squad_ai.pit.roster.max_shooters = 1
		arena.squad_ai.pit.roster.cover_sticky = sticky
		var tick: int = _run(arena, SETTLE, 1)
		while mind._return_until < 0 and tick < SETTLE + 600:
			tick = _run(arena, tick, 1)
		arena.hostiles[0].pos = mind._hide + Vector2(0, 5)
		var free: bool = false
		for t: int in range(tick, tick + SquadCoverHold.REST_TICKS + SquadMind.PLAN_TICKS):
			arena.step(t)
			free = free or mind.available(arena.hostiles[0], arena)
			if t == tick + SquadMind.PLAN_TICKS:
				assert_eq(mind.strafing, sticky, "sticky strafes, legacy walks back")
		assert_eq(free, sticky, "b5: sticky ends the blind (REST_TICKS), legacy sits it out")
