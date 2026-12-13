extends GutTest
## n39 unify round 4: Torque's reel (a perfect parry knocks him into a stumble he cannot breathe
## through) and his sway between the blows of a phrase, both under --duel-stack only.

const STACK: PackedStringArray = ["--duel-stack=on", "--boss=torque"]

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance
var _guard: PlayerGuard
var _tick: int = 0


func after_each() -> void:
	LaunchArgs.parse()


func _enrol(flags: PackedStringArray) -> BossDefence:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.moves.bind(_fight, rng)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, rng.stream(&"brain"))
	_fight.body.facing = Vector2.LEFT
	var m: TorqueMoves = _fight.moves as TorqueMoves
	m.phrase = TorquePhrase.new(m.tuning, rng.stream(&"phrase"))
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_fight.brain.feed(_fight, Vector2.ZERO)
	_guard = PlayerGuard.new()
	_arena.guard = _guard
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


func test_the_stumble_sums_to_its_distance_and_fades() -> void:
	var sum: float = 0.0
	for i: int in TorqueReel.STUMBLE_TICKS:
		sum += TorqueReel.stumble_m(i)
		if i > 0:
			assert_lt(TorqueReel.stumble_m(i), TorqueReel.stumble_m(i - 1))
	assert_almost_eq(sum, TorqueReel.STUMBLE_M, 0.0001)


func test_a_perfect_parry_reels_him_back_along_the_throw_with_his_recovery_held() -> void:
	var d: BossDefence = _enrol(STACK)
	var row: BossDuelRow = BossDuelRow.shipped(&"torque")
	assert_gt(row.perfect_hold, 0, "his row holds the reel's length")
	var reel: TorqueReel = TorqueReel.of(_fight)
	var at: Vector2 = _fight.body.pos
	_fight.cut_short()
	assert_true(d.own.pays(_fight, false))
	for i: int in 3:
		_step()
	assert_true(reel.active(), "the reel began with the hand-over")
	assert_eq(reel.count, 1)
	assert_lt(_fight.t, 0, "his recovery is set back by the reel")
	assert_eq(BossDuelState.of(_fight), BossDuelState.STAGGERED)
	assert_true(BossDuelState.opened(_fight))
	for i: int in TorqueReel.STUMBLE_TICKS + 2:
		_step()
	assert_almost_eq(_fight.body.pos.distance_to(at), TorqueReel.STUMBLE_M, 0.05)
	assert_gt(_fight.body.pos.x, at.x, "thrown away from Rivet")
	assert_eq(_fight.body.facing, Vector2.LEFT, "facing where he faced: no turn after Rivet")
	assert_false(reel.stumbling())
	var n: int = 0
	while _fight.state == BossFight.State.RECOVER and n < 400:
		_step()
		n += 1
	assert_false(reel.active(), "the reel ends with the recovery it held")


func test_after_a_reel_he_cannot_hop_out_of_the_chain_until_his_next_tell() -> void:
	var d: BossDefence = _enrol(STACK)
	var m: TorqueMoves = _fight.moves as TorqueMoves
	_fight.cut_short()
	assert_true(d.own.pays(_fight, false))
	for i: int in 3:
		_step()
	assert_true(m.reel.winded, "his breath step is spent")
	var seen: BossRead = _fight.brain.seen
	seen.swinging = true
	seen.dist = _fight.body.radius_m + 0.1
	for i: int in m.tuning.hop_after + 2:
		assert_false(m.hop.wants(_fight, seen, m.reeling() or m.reel.winded))
	assert_true(m.hop.wants(_fight, seen, false), "with his feet he would have hopped")
	_fight.state = BossFight.State.WINDUP
	m.reel.step(_fight)
	assert_false(m.reel.winded, "a new tell: he has his feet back")


func test_without_the_stack_nothing_reels_or_walks_out_of_the_vent() -> void:
	assert_not_null(_enrol(["--boss-brain=on", "--defence-pays=on", "--boss=torque"]))
	assert_false(TorqueReel.begins(_fight, 0))
	var m: TorqueMoves = _fight.moves as TorqueMoves
	_vent(m)
	assert_false(TorqueVentWalk.step(m, _fight))


func test_in_his_vent_he_staggers_back_from_rivet_still_open() -> void:
	assert_not_null(_enrol(STACK))
	var m: TorqueMoves = _fight.moves as TorqueMoves
	_vent(m)
	var at: Vector2 = _fight.body.pos
	for i: int in 30:
		_fight.brain.feed(_fight, Vector2.ZERO)
		_fight.brain.settle()
		assert_true(TorqueVentWalk.step(m, _fight), "tick %d" % i)
	assert_almost_eq(_fight.body.pos.x - at.x, TorqueVentWalk.MPS * 0.5, 0.01, "away from Rivet")
	_fight.body.pos = Vector2(40.0, 0)
	_fight.brain.feed(_fight, Vector2.ZERO)
	_fight.brain.settle()
	assert_false(TorqueVentWalk.step(m, _fight), "Rivet out of reach: nothing to back from")


func _vent(m: TorqueMoves) -> void:
	m.heat.state = TorqueHeat.State.VENT
	_fight.state = BossFight.State.IDLE
	_fight.dazed = 60
	_fight.brain.feed(_fight, Vector2.ZERO)
	_fight.brain.settle()
