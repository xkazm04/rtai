extends GutTest
## n39 impact, round 2: the layer answers on the duel's own book when there is one. Round 2 of
## the unify lane books "a perfect answer holds him open" (BossDefenceOwn.opened) and "the tick
## of Rivet's counter" (counter_at), and the boss lanes draw his recoil from them: the layer's
## drip and its `answer` must come from the same two fields, on the same tick. They are read by
## name (PerfectRead), so these tests run on either side of the night's merge: where the real
## class has no such fields yet, a stand-in with exactly those two is compiled here.

const BOOK: String = """extends BossDefenceOwn
var opened: bool = false
var counter_at: int = -1000000
"""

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


## A boss's own defence that books `opened` and `counter_at`: the real class after the merge.
func _own() -> BossDefenceOwn:
	var row: BossDuelRow = BossDuelRow.new()
	row.perfect = BossDuelRow.OWN
	var real: BossDefenceOwn = BossDefenceOwn.new(row)
	if real.get(&"counter_at") != null:
		return real
	var script: GDScript = GDScript.new()
	script.source_code = BOOK
	assert_eq(script.reload(), OK)
	var made: BossDefenceOwn = script.new(row)
	return made


func _stack(arena: CombatArena, own: BossDefenceOwn) -> BossDefence:
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	d.own = own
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


func test_without_a_book_the_layer_reads_the_window_itself() -> void:
	var arena: CombatArena = _arena()
	var row: BossDuelRow = BossDuelRow.new()
	row.perfect = BossDuelRow.OWN
	var plain: BossDefenceOwn = BossDefenceOwn.new(row)
	var d: BossDefence = _stack(arena, plain)
	var foe: Fighter = _boss(arena)
	if plain.get(&"counter_at") != null:
		pass_test("the real class books the counter on this tree")
		return
	assert_false(PerfectRead.books_counter(arena))
	assert_eq(PerfectRead.counter_at(arena), PerfectRead.NEVER)
	d.own.won = true
	assert_true(PerfectRead.open(arena, foe), "his recovery after a parry")


func test_the_opening_is_the_duel_s_own_word_when_it_books_one() -> void:
	var arena: CombatArena = _arena()
	var own: BossDefenceOwn = _own()
	var d: BossDefence = _stack(arena, own)
	var foe: Fighter = _boss(arena)
	assert_true(PerfectRead.books_counter(arena))
	own.won = true  # an ordinary parry's recovery: a window, but no perfect answer holds him
	assert_false(PerfectRead.open(arena, foe))
	own.set(&"opened", true)
	assert_true(PerfectRead.open(arena, foe))
	own.set(&"opened", false)
	d.riposte = true
	assert_true(PerfectRead.open(arena, foe), "the shared opening still counts")


func test_the_answer_lands_on_the_tick_the_duel_books_the_counter() -> void:
	var arena: CombatArena = _arena()
	var own: BossDefenceOwn = _own()
	var d: BossDefence = _stack(arena, own)
	var foe: Fighter = _boss(arena)
	var w: ClashWatch = _watch(arena)
	arena.tick = 50
	own.perfect_at = 50
	own.set(&"opened", true)
	arena.duel.stance.tally.parried.emit(foe)
	arena.duel.parried.emit(arena.rivet.pos, Vector2.RIGHT)
	assert_eq(_seen, [ClashWatch.PERFECT] as Array[StringName])
	arena.tick = 61
	assert_false(w.answers(foe), "the hit itself is a plain spray: the book names the counter")
	w.bind()
	assert_eq(_seen.size(), 1, "not booked yet")
	arena.tick = 62
	own.set(&"counter_at", 62)  # BossDefenceOwn.step, the tick after the hit
	w.bind()
	w.bind()
	assert_eq(_seen, [ClashWatch.PERFECT, ClashWatch.ANSWER] as Array[StringName], "once")
	assert_not_null(d)
