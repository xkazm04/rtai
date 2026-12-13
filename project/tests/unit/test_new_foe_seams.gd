extends GutTest
## n39 foes, round 2: where the new kinds meet the other lanes. The squad's slots (only the
## pouncer walks to one), and the one parry test every answer of theirs asks.

var arena: CombatArena
var guard: PlayerGuard
var now: int


func after_each() -> void:
	LaunchArgs.parse()


func _open(flags: Array[String], stance: bool) -> void:
	LaunchArgs.parse(flags)
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false) if stance else null
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	arena.rivet.pos = Vector2(8, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _spawn(id: StringName, at: Vector2) -> Fighter:
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	foe.pos = at
	return foe


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func _bearing(h: Fighter) -> float:
	return (h.pos - arena.rivet.pos).angle()


func test_only_the_pouncer_takes_a_slot_from_the_squad() -> void:
	_open(["--squad-tactics=on", "--new-foes=on"], false)
	var pouncer: Fighter = _spawn(NewFoes.POUNCER, Vector2(2, 0))
	var winch: Fighter = _spawn(NewFoes.WINCH, Vector2(2, 2))
	var lobber: Fighter = _spawn(NewFoes.LOBBER, Vector2(2, -2))
	var mate: Fighter = _spawn(NewFoes.POUNCER, Vector2(2, 1))
	for i: int in SquadSlots.PLAN_TICKS + 1:
		_tick()
	var slots: SquadSlots = arena.squad_ai.pit.tactics.slots
	assert_true(slots.slotted(pouncer.id), "the pouncer has a bearing round Rivet")
	assert_true(slots.slotted(mate.id), "and so has its mate")
	assert_false(slots.slotted(winch.id), "the winch keeps its own ground")
	assert_false(slots.slotted(lobber.id), "the lobber keeps its own ground")


func test_a_pair_of_pouncers_opens_round_rivet_before_either_leaps() -> void:
	var pace: NewFoeTable.Row = NewFoePace.row()
	for tactics: String in ["off", "on"]:
		_open(["--new-foes=on", "--squad-tactics=" + tactics], false)
		var a: Fighter = _spawn(NewFoes.POUNCER, Vector2(1.5, 0.6))
		var b: Fighter = _spawn(NewFoes.POUNCER, Vector2(1.5, -0.6))
		var gap: float = 0.0
		for i: int in 400:
			_tick()
			gap = absf(NewFoePace.apart(arena, a, b))
			if NewFoes.brain_for(arena, a).attacking() or NewFoes.brain_for(arena, b).attacking():
				break
		var waited: bool = now > pace.ticks("pair_wait_s")
		assert_true(gap >= pace.num("pair_rad") - 0.05 or waited, "%s: %.2f rad" % [tactics, gap])
		assert_lt(now, 400, "and then one of them does leap (tactics %s)" % tactics)


func test_a_lone_pouncer_does_not_wait_for_anyone() -> void:
	_open(["--new-foes=on"], false)
	var a: Fighter = _spawn(NewFoes.POUNCER, Vector2(1.5, 0))
	for i: int in 90:
		_tick()
		if NewFoes.brain_for(arena, a).attacking():
			break
	assert_true(NewFoes.brain_for(arena, a).attacking(), "it folds down inside 1.5 s")


func test_no_two_first_attacks_are_due_inside_the_gap() -> void:
	_open(["--new-foes=on"], false)
	var foes: Array[Fighter] = [
		_spawn(NewFoes.POUNCER, Vector2(2, 3)),
		_spawn(NewFoes.WINCH, Vector2(1, 0)),
		_spawn(NewFoes.LOBBER, Vector2(0, -3)),
	]
	var gap: int = NewFoePace.row().ticks("gap_s")
	var booked: Dictionary[int, bool] = {}
	for i: int in 900:
		_tick()
		arena.rivet.hp = 100.0
		var due: Array[int] = []
		for h: Fighter in foes:
			var at: int = NewFoes.brain_for(arena, h).lands_at
			if at >= now:
				due.append(at)
				booked[at] = true
		for k: int in due.size():
			for m: int in k:
				assert_gte(absi(due[k] - due[m]), gap, "tick %d: %s" % [now, due])
	assert_gt(booked.size(), 5, "they kept attacking: %d blows booked" % booked.size())


func test_the_parry_test_is_shut_without_stance_and_open_inside_the_window() -> void:
	_open(["--new-foes=on"], false)
	_tick(true)
	assert_false(NewFoeStrike.parry_open(arena, Vector2.ZERO), "no --stance: never a parry")
	_open(["--new-foes=on"], true)
	for i: int in 40:
		_tick(false)
	assert_false(NewFoeStrike.parry_open(arena, Vector2.ZERO), "guard down")
	_tick(true)
	assert_true(NewFoeStrike.parry_open(arena, Vector2.ZERO), "a fresh guard facing the blow")
	for i: int in 60:
		_tick(true)
	assert_false(NewFoeStrike.parry_open(arena, Vector2.ZERO), "a held guard is no parry")


func test_a_close_answer_waits_the_kinds_reaction_beat_and_starts_it_again_after_a_blow() -> void:
	_open(["--new-foes=on"], false)
	arena.rivet.pos = Vector2(1.8, 0)
	arena.rivet.hp = 100000.0
	var winch: Fighter = _spawn(NewFoes.WINCH, Vector2.ZERO)
	var beat: int = arena.squad_ai.pit.roster.archetype(NewFoes.WINCH).reaction_ticks
	var tells: Array[int] = []
	var ends: Array[int] = []
	var was: int = NewFoeBrain.P_STALK
	for i: int in 400:
		_tick()
		arena.rivet.pos = Vector2(1.8, 0)  # he stays in its face
		var phase: int = NewFoes.brain_for(arena, winch).phase
		if phase == WinchBrain.P_PUNCH and was != WinchBrain.P_PUNCH:
			tells.append(now)
		if phase == NewFoeBrain.P_STALK and was == NewFoeBrain.P_RECOVER:
			ends.append(now)
		was = phase
	assert_gt(tells.size(), 2, "it keeps answering a Rivet who stays")
	assert_gte(tells[0], beat, "the first punch waits the beat (%d ticks)" % beat)
	assert_gte(tells[1] - ends[0], beat - 1, "and so does the next, after its recovery")
