extends GutTest
## n39 impact, round 2: the layer next to the other lanes. Under --duel-stack a boss answers a
## perfect parry himself (BossDefenceOwn.perfect_at, no knock-down, no finisher): the parry is
## still named perfect, a perfect roll is found by its date, the first hit in the window is the
## answer, and a later stance break is its own beat. One perfect read (PerfectRead.at), one
## owner for the held frame (HeldFrame), a street perfect sized for a crowd, the small star.

var _seen: Array[StringName] = []


func before_each() -> void:
	_seen.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	arena.duel = Duel.make(true, false)
	return arena


## A boss defence whose boss answers a perfect parry himself (the stack's `perfect: own`).
func _stack(arena: CombatArena) -> BossDefence:
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	var row: BossDuelRow = BossDuelRow.new()
	row.perfect = BossDuelRow.OWN
	d.own = BossDefenceOwn.new(row)
	arena.duel.brace = d.absorb
	return d


func _boss(arena: CombatArena) -> Fighter:
	var foe: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(2.0, 0.0))
	foe.kind = Fighter.Kind.BOSS
	foe.brain_owned = true
	return foe


func _watch(arena: CombatArena) -> ClashWatch:
	var w: ClashWatch = ClashWatch.new(arena)
	w.bind()
	@warning_ignore("return_value_discarded")
	w.clashed.connect(
		func(kind: StringName, _at: Vector2, _dir: Vector2) -> void: _seen.append(kind)
	)
	return w


func _parry(arena: CombatArena, foe: Fighter) -> void:
	arena.duel.stance.tally.parried.emit(foe)  # the tally is told first, squads and bosses alike
	arena.duel.parried.emit(arena.rivet.pos, Vector2.RIGHT)


func test_the_perfect_date_is_the_later_of_the_opening_and_the_boss_s_own_answer() -> void:
	var arena: CombatArena = _arena()
	assert_eq(PerfectRead.at(arena), PerfectRead.NEVER, "no defence: never")
	var d: BossDefence = _stack(arena)
	assert_eq(PerfectRead.at(arena), PerfectRead.NEVER)
	d.earned = 30
	assert_eq(PerfectRead.at(arena), 30)
	d.own.perfect_at = 44
	assert_eq(PerfectRead.at(arena), 44)
	assert_true(PerfectRead.own_answer(arena))


func test_a_perfect_parry_the_boss_answers_himself_is_still_perfect() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _stack(arena)
	var foe: Fighter = _boss(arena)
	var w: ClashWatch = _watch(arena)
	arena.tick = 50
	d.own.perfect_at = 50
	d.own.won = true
	_parry(arena, foe)
	assert_eq(_seen, [ClashWatch.PERFECT] as Array[StringName])
	assert_eq(w.open_foe(), foe, "his own reel is the opening")
	arena.tick = 70
	arena.duel.stance.tally.broke.emit(foe)  # a real break inside the window: its own beat
	assert_eq(_seen[-1], ClashWatch.BREAK_BOSS)


func test_the_first_hit_in_the_window_is_the_answer_once() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _stack(arena)
	var foe: Fighter = _boss(arena)
	var w: ClashWatch = _watch(arena)
	if PerfectRead.books_counter(arena):  # after unify's round 2: test_impact_book has this path
		pass_test("the duel books the counter itself on this tree")
		return
	assert_false(w.answers(foe), "nothing earned yet")
	arena.tick = 50
	d.own.perfect_at = 50
	d.own.won = true
	_parry(arena, foe)
	arena.tick = 62
	assert_false(w.answers(arena.spawn_guard(Vector2(9.0, 0.0))), "another body")
	assert_true(w.answers(foe))
	assert_false(w.answers(foe), "once per perfect answer")
	d.own.won = false  # he is up again
	arena.tick = 90
	assert_null(w.open_foe())


func test_no_answer_where_the_shared_opening_gives_a_finisher() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	arena.duel.brace = d.absorb
	var foe: Fighter = _boss(arena)
	var w: ClashWatch = _watch(arena)
	d.earned = 50
	d.riposte = true
	arena.tick = 50
	_parry(arena, foe)
	assert_false(w.answers(foe), "that hit is the counter-strike (StanceTally.finished)")


func test_a_perfect_roll_the_boss_answers_himself_is_found_by_its_date() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _stack(arena)
	var foe: Fighter = _boss(arena)
	var w: ClashWatch = _watch(arena)
	arena.tick = 80
	d.own.perfect_at = 76  # judged now: the blow he rolled through four ticks ago has missed
	d.own.won = true
	w.bind()
	w.bind()
	assert_eq(_seen, [ClashWatch.SLIP] as Array[StringName], "once")
	assert_eq(w.open_foe(), foe)


func test_a_perfect_parry_of_a_street_enemy_gets_the_crowd_sized_answer() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _stack(arena)  # stands in for the street's perfect window (PerfectRead)
	var cop: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(1.5, 0.0))
	var w: ClashWatch = _watch(arena)
	d.own.perfect_at = 12
	_parry(arena, cop)
	assert_eq(_seen, [ClashWatch.PERFECT] as Array[StringName], "named perfect")
	assert_eq(w.sized(ClashWatch.PERFECT), ClashWatch.PERFECT_STREET, "sized for a crowd")
	assert_eq(w.sized(ClashWatch.PARRY), ClashWatch.PARRY)
	var gang: Fighter = _boss(arena)
	gang.body_class = &"robot"  # a boss's add (the King's gang): a street-sized answer
	_parry(arena, gang)
	assert_eq(w.sized(ClashWatch.PERFECT), ClashWatch.PERFECT_STREET, "his add is not the boss")
	assert_false(PerfectRead.open(arena, gang), "the boss's window is not his add's")
	_parry(arena, _boss(arena))
	assert_eq(w.sized(ClashWatch.PERFECT), ClashWatch.PERFECT, "a boss gets the whole answer")


func test_a_perfect_parry_with_no_boss_duel_at_all_is_the_street_s() -> void:
	var arena: CombatArena = _arena()
	var w: ClashWatch = _watch(arena)
	assert_eq(w.sized(ClashWatch.PERFECT), ClashWatch.PERFECT_STREET)
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	fx.watch.bind()
	fx.watch.clashed.emit(ClashWatch.PERFECT, arena.rivet.pos, Vector2.RIGHT)  # the rivet lane's
	assert_eq(fx.bursts[0].row.id, ClashWatch.PERFECT_STREET)


func test_a_human_held_open_does_not_drip_sparks() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	fx.watch.bind()
	var cop: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(1.5, 0.0))
	arena.tick = ImpactFx.DRIP_TICKS
	fx.watch._open(cop)
	fx._drip(arena.tick)
	assert_false(fx.answered.has(ClashWatch.OPENING))
	cop.machine = true
	arena.tick = ImpactFx.DRIP_TICKS * 2
	fx.watch._open(cop)
	fx._drip(arena.tick)
	assert_eq(fx.answered[ClashWatch.OPENING], 1)
