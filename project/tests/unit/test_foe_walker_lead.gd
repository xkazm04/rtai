extends GutTest
## wk03 CB-03: `--war-lead=on`, the war machine's cannon leads a Rivet who walks a steady line and
## locks for the last aim_lock ticks; `off` lands where he stood (n36: a walker is never hit).

const S := EnemyAgent.State

var arena: CombatArena
var squad: ArenaSquad
var h: Fighter
var now: int


func before_each() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(22).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-40, -40, 80, 80), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	h = squad.spawn_member(arena, Vector2.ZERO, &"war_machine")
	h.pos = Vector2(12, 0)
	h.facing = Vector2.LEFT
	h.cooldown = 0
	now = 0


func after_each() -> void:
	WarCannonLead.mode = &""


func _mind() -> SquadMind:
	return squad.minds[h.id]


## Steps until the cannon's tell starts (Rivet standing), then walks him UP at `mps` through the
## tell and the shell's flight; returns the hp he lost.
func _walk_through_a_shell(mps: float) -> float:
	for i: int in 240:
		now += 1
		arena.step(now)
		if _mind().agent.state == S.WINDUP:
			break
	assert_eq(_mind().agent.state, S.WINDUP)
	assert_false(_mind().walker.attack.melee)
	var walk: Vector2 = Vector2.UP * mps * SimClock.TICK_DT
	for i: int in 200:
		arena.rivet.pos += walk
		now += 1
		arena.step(now)
		if _mind().agent.state == S.RECOVER and arena.shots.is_empty():
			break
	return arena.rivet.max_hp - arena.rivet.hp


func test_off_lands_where_he_stands_and_a_walker_is_missed() -> void:
	WarCannonLead.mode = &"off"
	assert_eq(_walk_through_a_shell(6.0), 0.0)


func test_on_leads_a_steady_walk_and_hits_it() -> void:
	WarCannonLead.mode = &"on"
	assert_gt(_walk_through_a_shell(6.0), 0.0)


func test_on_leads_ahead_of_him_then_locks() -> void:
	WarCannonLead.mode = &"on"
	for i: int in 240:
		now += 1
		arena.step(now)
		if _mind().agent.state == S.WINDUP:
			break
	var walk: Vector2 = Vector2.UP * 4.0 * SimClock.TICK_DT
	var lock: int = squad.pit.roster.aim_lock_ticks
	var locked: Vector2 = Vector2.INF
	while h.tell_left > 0:
		arena.rivet.pos += walk
		now += 1
		arena.step(now)
		var landing: Vector2 = _mind().walker.landing
		if h.tell_left > lock:
			assert_lt(landing.y, arena.rivet.pos.y - 0.5, "leads up the walk")
		elif not locked.is_finite():
			locked = landing
		else:
			assert_eq(landing, locked, "locked")


func test_a_standing_rivet_is_aimed_at_exactly() -> void:
	WarCannonLead.mode = &"on"
	for i: int in 240:
		now += 1
		arena.step(now)
		if _mind().agent.state == S.WINDUP:
			break
	for i: int in 20:
		now += 1
		arena.step(now)
		assert_almost_eq(_mind().walker.landing.distance_to(arena.rivet.pos), 0.0, 1e-4)


func test_the_cannon_row_carries_the_lead_share() -> void:
	var a: EnemyRoster.Archetype = squad.pit.roster.archetype(&"war_machine")
	assert_eq(a.weapon.aim_lead, 0.5)
