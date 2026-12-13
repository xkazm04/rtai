extends GutTest
## n39 unify: under --duel-stack a stream of hits has one owner per boss (the shared brace as
## poise through his own blows, or his own stance block).

const STACK: PackedStringArray = ["--duel-stack=on", "--boss=king"]

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance
var _guard: PlayerGuard
var _tick: int = 0


func after_each() -> void:
	LaunchArgs.parse()


func _enrol(id: StringName, flags: PackedStringArray, own_moves: bool = false) -> BossDefence:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(id)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.start()
	if not own_moves:
		_fight.moves = BossMoves.new()
	_fight.brain = BossBrain.new(_fight, rng.stream(&"brain"))
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_guard = PlayerGuard.new()
	_arena.guard = _guard
	LaunchArgs.parse(flags)
	_stance = BossStance.enrol(_arena, _fight)
	DuelParry.arm(_arena, _guard)
	_fight.attack = BossAttack.new()
	_fight.attack.parryable = true
	_fight.attack.shape = BossAttack.Shape.CIRCLE
	_fight.attack.radius_m = 4.0
	_fight.attack.damage = 10.0
	_fight.attack.recovery = 30
	_fight.attack.punish = 20
	_fight.state = BossFight.State.ACTIVE
	_tick = 0
	return _stance.defence


func _step() -> void:
	_tick += 1
	_stance.step(_arena, _fight)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2.ZERO, 0.5)


## A long tell is running (hits now are Rivet trading through it).
func _tell() -> void:
	_fight.attack.windup = 600
	_fight.state = BossFight.State.WINDUP
	_fight.t = 0


func test_the_stream_owner_is_the_rows() -> void:
	var d: BossDefence = _enrol(&"king", STACK)
	assert_true(d.own.stream == (BossDuelRow.shipped(&"king").stream == BossDuelRow.OWN))
	d.own.stream = true
	_tell()
	for i: int in 12:
		d.contact(true)
		_step()
	assert_false(d.braced, "his own stance block answers: no shared brace")
	assert_eq(d.braces, 0)
	d = _enrol(&"king", STACK)
	d.own.stream = false
	_tell()
	for i: int in 12:
		d.contact(true)
		_step()
	assert_true(d.braced, "the shared brace answers hits through his tell")
	d = _enrol(&"king", STACK)
	d.own.stream = false
	_fight.state = BossFight.State.IDLE
	for i: int in 12:
		d.contact(true)
		_stance.step(_arena, _fight)
	assert_false(d.braced, "hits between his blows are fair: his own stance block answers")
	assert_true(d.own.his_stance(_fight))


func test_a_braced_boss_still_drops_his_own_tell_under_the_stack() -> void:
	var d: BossDefence = _enrol(&"king", STACK)
	d.braced = true
	_fight.state = BossFight.State.WINDUP
	assert_false(_fight.daze(12), "a stun is shrugged")
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_true(_fight.daze(0), "his own script lets a lost blow go")
	assert_eq(_fight.state, BossFight.State.IDLE)
	d = _enrol(&"king", ["--boss-brain=on", "--defence-pays=on"])
	d.braced = true
	_fight.state = BossFight.State.WINDUP
	assert_false(_fight.daze(0), "without the stack the n38 brace is as merged")


func test_a_window_rivet_earned_never_braces_and_wears_the_bosses_own_stance() -> void:
	var d: BossDefence = _enrol(&"king", STACK)
	d.own.stream = false
	_tell()
	for i: int in d.own.row.brace_hits + 2:
		d.contact(true)
		_step()
	assert_true(d.braced)
	_fight.state = BossFight.State.ACTIVE
	_fight.landed = true
	_fight.cut_short()
	_step()
	assert_true(d.braced, "his blow landed: no window, the brace stays up")
	assert_false(d.own.earned(_fight))
	_fight.state = BossFight.State.ACTIVE
	_fight.landed = false
	_fight.cut_short()
	_step()
	assert_false(d.braced, "he swung at nothing: the brace is down for the punish window")
	assert_true(d.own.earned(_fight))
	for i: int in d.own.row.brace_hits + 2:
		d.contact(true)
		_step()
	assert_false(d.braced, "hits in the earned window never raise it")
	_fight.t = _fight.attack.punish + 1
	assert_false(d.own.earned(_fight), "past the punish window it is an ordinary recovery")
	assert_true(d.own.his_stance(_fight), "between blows his own stance block still answers")
	_tell()
	assert_false(d.own.his_stance(_fight), "through his tell the brace counts the hit")


func _landed_blow(blocked: bool) -> BossDefence:
	var d: BossDefence = _enrol(&"krump", ["--duel-stack=on", "--boss=krump"])
	_fight.attack.recovery = 600
	_fight.state = BossFight.State.IDLE
	_step()  # the blocks seen before his blow
	_fight.state = BossFight.State.ACTIVE
	_fight.attack.recovery = 600
	_fight.landed = true
	_fight.brain.blocked += 1 if blocked else 0
	_fight.cut_short()
	for i: int in d.own.row.brace_hits + 2:
		d.contact(true)
		_step()
	return d


func test_a_trade_counts_toward_the_brace_and_a_blocked_blow_does_not() -> void:
	var d: BossDefence = _landed_blow(false)
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_true(d.braced, "he hit Rivet clean and Rivet swung on through the recovery: a trade")
	d = _landed_blow(true)
	assert_false(d.braced, "Rivet blocked that blow: his hits in the recovery are fair")
	assert_eq(d.braces, 0)
