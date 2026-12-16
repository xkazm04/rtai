extends GutTest
## A tally can outlive a fight. Its audio listeners need the tick while the arena
## is live, and a delayed part records that tick before the timer starts.

const AT: Vector2 = Vector2(2.5, 6.0)

var _cli: PackedStringArray
var _heard: Array[Array]


func before_each() -> void:
	_cli = TestStateGuard.launch_args()
	LaunchArgs.parse(["--foes-n40=on"])
	_heard = []


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _fight() -> CombatArena:
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(3).stream(&"combat")
	)
	arena.duel = Duel.make(true, false)
	return arena


func _record(id: StringName, at: Vector2, tick: int) -> void:
	_heard.append([id, at, tick])


func test_stance_listener_does_not_retain_the_arena() -> void:
	var arena: CombatArena = _fight()
	StanceSound.attach(arena, _record)
	var tally: StanceTally = arena.duel.stance.tally
	var watch: WeakRef = weakref(arena)
	arena = null
	assert_true(watch.get_ref() == null)
	if watch.get_ref() == null:
		tally.note_break(Fighter.new())
		assert_true(_heard.is_empty())


func test_parts_listener_does_not_retain_the_arena() -> void:
	var arena: CombatArena = _fight()
	NewFoeBreakSound.attach(arena, _record)
	var tally: StanceTally = arena.duel.stance.tally
	var watch: WeakRef = weakref(arena)
	arena = null
	assert_true(watch.get_ref() == null)
	if watch.get_ref() == null:
		var foe: Fighter = Fighter.new()
		foe.archetype = NewFoes.SNAPPER
		tally.note_break(foe)
		assert_true(_heard.is_empty())


func test_both_listeners_keep_exact_position_tick_and_count() -> void:
	var arena: CombatArena = _fight()
	StanceSound.attach(arena, _record)
	NewFoeBreakSound.attach(arena, _record)
	var tally: StanceTally = arena.duel.stance.tally
	var foe: Fighter = Fighter.new()
	foe.archetype = NewFoes.WINCH
	foe.pos = AT
	arena.tick = 50
	tally.note_parry(foe, arena.tick)
	arena.tick = 57
	tally.note_break(foe)
	arena.tick = 74
	tally.note_finish(foe, arena.tick, 180)
	var expected: Array[Array] = [
		[&"stance_parry", AT, 50],
		[&"stance_break", AT, 57],
		[&"foe_winch_break", AT, 57],
		[&"stance_finish", AT, 74]
	]
	assert_eq(_heard, expected)
	arena.tick = 90
	foe.pos = Vector2.ZERO
	arena = null
	await wait_seconds(NewFoeBreakSound.PART_DELAY_S + 0.1)
	expected.append([&"foe_winch_finish", AT, 74])
	assert_eq(_heard, expected)
