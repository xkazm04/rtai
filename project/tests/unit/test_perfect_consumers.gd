extends GutTest
## n39 rivet: the lanes that ask Perfect see the same perfect parry: the impact layer with and
## without a duel to signal it, the souls on a timed parry, the squad on any turned contact.

var _seen: Array[StringName] = []


func before_each() -> void:
	_seen.clear()


func _arena(with_duel: bool) -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	arena.duel = Duel.make(true, false) if with_duel else null
	arena.guard = PlayerGuard.new()
	return arena


func _watch(arena: CombatArena) -> ClashWatch:
	var w: ClashWatch = ClashWatch.new(arena)
	w.bind()
	@warning_ignore("return_value_discarded")
	w.clashed.connect(
		func(kind: StringName, _at: Vector2, _dir: Vector2) -> void: _seen.append(kind)
	)
	return w


func test_the_street_has_no_duel_and_the_impact_layer_still_hears_a_perfect_parry() -> void:
	var arena: CombatArena = _arena(false)
	var w: ClashWatch = _watch(arena)
	arena.guard.step(true, true)
	arena.guard.strain(0.0, true)
	w.bind()
	w.bind()
	assert_eq(_seen, [ClashWatch.PERFECT] as Array[StringName], "once")
	for i: int in 10:
		arena.guard.step(true, true)
	arena.guard.strain(0.0, true)
	w.bind()
	assert_eq(_seen.size(), 1, "a held block is no clash of its own here")


func test_a_perfect_parry_the_duel_signals_is_not_answered_twice() -> void:
	var arena: CombatArena = _arena(true)
	var w: ClashWatch = _watch(arena)
	arena.guard.parry = ParryTiming.new(StanceTable.shipped())
	arena.guard.step(true, true)
	arena.guard.parry.landed()
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	w.bind()
	assert_eq(_seen, [ClashWatch.PERFECT] as Array[StringName])


func test_a_late_parry_stays_plain_for_the_impact_layer() -> void:
	var arena: CombatArena = _arena(true)
	var w: ClashWatch = _watch(arena)
	arena.guard.parry = ParryTiming.new(StanceTable.shipped())
	for i: int in Perfect.row().parry_ticks + 1:
		arena.guard.step(true, true)
	arena.guard.parry.landed()
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	w.bind()
	assert_eq(_seen, [ClashWatch.PARRY] as Array[StringName])


func test_the_souls_and_the_squad_see_a_timed_parry() -> void:
	var arena: CombatArena = _arena(true)
	var guard: PlayerGuard = arena.guard
	guard.parry = ParryTiming.new(StanceTable.shipped())
	var answer: SoulAnswer = SoulAnswer.new()
	var squad: SquadParry = SquadParry.new()
	guard.step(true, true)
	assert_false(answer.parried(guard))
	squad.note(arena)
	assert_false(squad.holding())
	guard.parry.landed()  # the timed parry: the blow never reaches the block counters
	assert_eq(guard.deflects + guard.melee_blocks, 0)
	assert_true(answer.parried(guard), "the souls are paid for it")
	arena.tick = 10
	squad.note(arena)
	assert_true(squad.holding(), "and the squad stops feeding the guard")
