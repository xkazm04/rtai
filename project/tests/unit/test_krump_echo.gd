extends GutTest
## The backhand's second beat (KrumpEcho): it catches a roll's end, the guard takes it, a parried
## or dodged blow has none.

const MOTION: String = "gtai.rivet-motion/1"

var _arena: CombatArena
var _fight: BossFight
var _echo: KrumpEcho
var _table: KrumpTable = KrumpTable.shipped()
var _a: BossAttack


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(0, 0))
	_fight.start()
	_echo = (_fight.moves as KrumpMoves).echo
	_a = spec.attacks[_table.echo_attack]
	_arena.rivet.pos = Vector2(_a.range_m + 0.8, 0)  # past the first beat, inside the second
	_arena.rivet.facing = Vector2.LEFT
	_fight.begin(_a, _arena.rivet.pos)
	_fight.state = BossFight.State.ACTIVE
	_fight.t = _table.echo_after


func test_the_second_beat_is_a_quick_blow_inside_the_active_window() -> void:
	var hp: float = CombatTuning.shipped().rivet["hp"]
	assert_lte(_table.echo_damage, hp * 0.15)
	assert_lt(_table.echo_after, _a.active, "it lands before the blow's recovery")
	assert_true(_a.blockable, "its row can be blocked")
	var motion: DataTable = DataTable.open("res://data/tables/rivet_motion.json", MOTION)
	var roll: Dictionary = motion.object(motion.raw, "roll")
	var into_roll: float = float(BossBot.ROLL_LEFT + _table.echo_after)  # the bot's late roll
	assert_gt(into_roll, motion.num(roll, "iframe_to"), "the roll's i-frames are over")
	var again: float = motion.num(roll, "roll_ticks") + motion.num(roll, "cooldown_ticks")
	assert_lt(into_roll, again, "and no second roll is ready")
	assert_gt(_echo.zone(_a).range_m, _a.range_m + motion.num(roll, "roll_m") * 0.4)


func test_it_lands_on_a_rivet_at_the_rolls_end() -> void:
	var before: float = _arena.rivet.hp
	assert_eq(_echo.step(_arena, _fight), _table.echo_damage)
	assert_almost_eq(before - _arena.rivet.hp, _table.echo_damage, 0.001)
	assert_eq(_echo.landed, 1)
	assert_eq(_echo.step(_arena, _fight), _table.echo_damage, "same tick asked twice in a test")
	_fight.t += 1
	assert_eq(_echo.step(_arena, _fight), 0.0, "one tick only")


func test_i_frames_pass_it_and_a_far_rivet_is_missed() -> void:
	_arena.rivet.exposed = false
	assert_eq(_echo.step(_arena, _fight), 0.0)
	assert_eq(_echo.rolled, 1)
	_arena.rivet.exposed = true
	_arena.rivet.pos = Vector2(_echo.zone(_a).range_m + 2.0, 0)
	assert_eq(_echo.step(_arena, _fight), 0.0)
	_arena.rivet.pos = Vector2(-3.0, 0)  # behind the sweep
	assert_eq(_echo.step(_arena, _fight), 0.0)


func test_the_raised_guard_takes_it() -> void:
	var guard: PlayerGuard = PlayerGuard.new()
	_arena.guard = guard
	guard.step(true, true)
	var before: float = _arena.rivet.hp
	assert_eq(_echo.step(_arena, _fight), 0.0)
	assert_eq(_arena.rivet.hp, before, "the first beat already paid the chip")
	assert_eq(_echo.blocked, 1)
	assert_lt(guard.meter(), 1.0)


func test_a_blow_cut_short_has_no_second_beat() -> void:
	_fight.cut_short()  # a parry of the first beat
	assert_eq(_echo.step(_arena, _fight), 0.0)
	assert_eq(_echo.landed, 0)


func test_a_rivet_the_first_beat_struck_is_not_struck_again() -> void:
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))  # n37: the duel only
	_fight.landed = true
	var before: float = _arena.rivet.hp
	assert_eq(_echo.step(_arena, _fight), 0.0)
	assert_eq(_arena.rivet.hp, before)
	assert_eq(_echo.landed, 0)


func test_without_the_brain_the_first_beat_does_not_spare_him() -> void:
	_fight.landed = true  # the base fight, byte for byte: the whip back still lands
	assert_gt(_echo.step(_arena, _fight), 0.0)
