extends GutTest
## n39 --squad-tactics, round 2: the squad next to the n39 kinds (SquadAllies), the ring that
## turns round a standing Rivet (SquadSpin).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse(["--new-foes=on"])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.rivet.pos = Vector2.ZERO
	arena.squad_ai.pit.rivet_pos = Vector2.ZERO
	return arena


func _brain(arena: CombatArena, id: StringName, at: Vector2) -> NewFoeBrain:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	return NewFoes.brain_of(arena.squad_ai.mind_for(h))


func _cop(pit: EnemyPit, at: Vector2) -> EnemyAgent:
	var e: EnemyAgent = pit.spawn(&"patrol_cop", at)
	e.sees = true
	e.enter(EnemyAgent.State.ENGAGE)
	return e


func test_only_the_new_kinds_that_ask_for_a_slot_take_one() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	for id: StringName in NewFoes.KINDS:
		var a: EnemyRoster.Archetype = roster.archetype(id)
		assert_eq(SquadSlots.steers(a, roster), NewFoes.takes_slot(id), String(id))
	assert_true(SquadSlots.steers(roster.archetype(&"patrol_cop"), roster))


func test_no_round_at_a_rivet_on_the_winch_s_cable() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var winch: NewFoeBrain = _brain(arena, NewFoes.WINCH, Vector2(6, 0))
	var cop: EnemyAgent = _cop(pit, Vector2(0, 8))
	pit.tactics.allies.note(arena)
	assert_true(pit.tactics.may_fire(cop, pit), "a stalking winch holds nobody")
	winch.phase = WinchBrain.P_REEL
	pit.tactics.allies.note(arena)
	assert_true(pit.tactics.allies.reeling)
	assert_false(pit.tactics.may_fire(cop, pit), "every gun that asks the squad holds")
	assert_false(SquadTactics.lane_open(cop, pit), "and the kinds with a trigger of their own")
	winch.phase = WinchBrain.P_PUNCH
	pit.tactics.allies.note(arena)
	assert_true(pit.tactics.may_fire(cop, pit), "the haul is over")


func test_the_ring_closes_while_a_canister_makes_him_move() -> void:
	var arena: CombatArena = _arena()
	var allies: SquadAllies = arena.squad_ai.pit.tactics.allies
	var lob: LobberBrain = _brain(arena, NewFoes.LOBBER, Vector2(9, 0)) as LobberBrain
	allies.note(arena)
	assert_eq(allies.ring(9.0), 9.0)
	lob.phase = LobberBrain.P_WIND
	allies.note(arena)
	assert_almost_eq(allies.ring(9.0), 9.0 * SquadAllies.CLOSE_K, 0.001, "the wind-up")
	lob.phase = NewFoeBrain.P_RECOVER
	lob.shell_lands = 500
	allies.note(arena)
	assert_true(allies.lobbed, "the canister in the air")
	lob.shell_back = true
	allies.note(arena)
	assert_false(allies.lobbed, "a parried canister is the lobber's problem")


func test_the_ring_turns_only_round_a_rivet_who_stands() -> void:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	var spin: SquadSpin = SquadSpin.new()
	pit.rivet_vel = Vector2(3, 0)
	for i: int in 10:
		assert_eq(spin.turn(PackedFloat32Array([1.0]), pit)[0], 1.0, "he moves: the ring holds")
	pit.rivet_vel = Vector2.ZERO
	var last: float = 1.0
	for i: int in SquadSpin.STILL_PLANS:
		last = spin.turn(PackedFloat32Array([1.0]), pit)[0]
	assert_eq(last, 1.0, "a moment standing is not a turtle")
	last = spin.turn(PackedFloat32Array([1.0]), pit)[0]
	assert_almost_eq(last, 1.0 + SquadSpin.TURN_RAD, 0.0001)
	for i: int in 200:
		last = spin.turn(PackedFloat32Array([1.0]), pit)[0]
	assert_lt(last - 1.0, TAU / SquadSlots.DIRS, "the turn wraps inside one probe step")
	pit.rivet_vel = Vector2(3, 0)
	var held: float = spin.turn(PackedFloat32Array([1.0]), pit)[0]
	assert_eq(spin.turn(PackedFloat32Array([1.0]), pit)[0], held, "he moves again: it stops")
