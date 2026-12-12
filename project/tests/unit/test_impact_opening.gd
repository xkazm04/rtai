extends GutTest
## n39 impact: the reward on the body and the finishers: an opened boss shorts out until he gets
## up or the counter-strike lands (ImpactFx._drip, ClashWatch.open_foe); a street finisher is a
## shorter answer than a boss's counter-strike and a human never sparks.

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


func _defence(arena: CombatArena) -> BossDefence:
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	arena.duel.brace = d.absorb
	return d


func _watch(arena: CombatArena) -> ClashWatch:
	var w: ClashWatch = ClashWatch.new(arena)
	w.bind()
	@warning_ignore("return_value_discarded")
	w.clashed.connect(
		func(kind: StringName, _at: Vector2, _dir: Vector2) -> void: _seen.append(kind)
	)
	return w


func test_the_opened_foe_drips_sparks_while_his_opening_lasts() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _defence(arena)
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	fx.watch.bind()
	var foe: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	arena.tick = 70
	d.earned = 70
	arena.duel.stance.tally.parried.emit(foe)
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	d.riposte = true  # BossDefence._open, a tick later
	assert_eq(fx.watch.open_foe(), foe)
	arena.tick = 77
	fx._drip(77)
	fx._drip(77)  # once a tick
	assert_eq(fx.answered[ClashWatch.OPENING], 1)
	d.riposte = false  # he got up
	arena.tick = 84
	fx._drip(84)
	assert_eq(fx.answered[ClashWatch.OPENING], 1)
	assert_null(fx.watch.open_foe())


func test_the_counter_strike_ends_the_drip() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _defence(arena)
	var w: ClashWatch = _watch(arena)
	var foe: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	d.earned = 5
	arena.duel.stance.tally.broke.emit(foe)  # a perfect roll opened him
	d.riposte = true
	assert_eq(w.open_foe(), foe)
	arena.duel.stance.tally.finished.emit(foe, foe.pos)
	assert_null(w.open_foe())


func test_a_street_finisher_is_a_shorter_answer_and_a_human_never_sparks() -> void:
	var arena: CombatArena = _arena()
	var w: ClashWatch = _watch(arena)
	var human: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	var robot: Fighter = arena.spawn_guard(Vector2(3.0, 0.0))
	robot.machine = true
	arena.duel.stance.tally.finished.emit(human, human.pos)
	arena.duel.stance.tally.finished.emit(robot, robot.pos)
	assert_eq(_seen, [ClashWatch.FINISHER_HUMAN, ClashWatch.FINISHER_ROBOT] as Array[StringName])
	var t: ImpactTable = ImpactTable.shipped()
	assert_eq(t.rows[ClashWatch.FINISHER_HUMAN].sparks, 0, "humans bleed, they do not spark")
	assert_eq(t.rows[ClashWatch.FINISHER_HUMAN].chips, 0)
	assert_gt(t.rows[ClashWatch.FINISHER_ROBOT].sparks, 0)
	for id: StringName in [ClashWatch.FINISHER_HUMAN, ClashWatch.FINISHER_ROBOT]:
		assert_eq(t.rows[id].stop_ticks, 0, "finishers chain: no hold past the camera's caps")
	assert_not_null(w)
