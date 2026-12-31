extends GutTest
## n45 krump-call (--krump-call-n45): he holds a flare up while he calls the shells, his arm comes
## down as the first lands, and each shell that lands bursts once, inside its shadow.

const RAISED: Vector2i = Vector2i(KrumpSuitSheet.Sheet.TELLS, KrumpSuitSheet.Tell.HAMMER)
const POINT: Vector2i = Vector2i(KrumpSuitSheet.Sheet.ACTS, KrumpSuitSheet.Act.POINT)

var _f: BossFight
var _s: KrumpStrikes


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_f = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_s = (_f.moves as KrumpMoves).strikes
	KrumpCall.forced = 1
	BossPoseFlag.forced = 1


func after_each() -> void:
	KrumpCall.forced = -1
	BossPoseFlag.forced = -1


func _in(blow: StringName, state: BossFight.State, t: int = 20) -> void:
	_f.attack = _f.spec.attacks[blow]
	_f.state = state
	_f.t = t


func test_the_arm_is_up_until_the_shell_lands_and_then_points() -> void:
	_in(KrumpMoves.AIRSTRIKE, BossFight.State.WINDUP)
	assert_eq(KrumpSuitSheet.cell(_f, 0), RAISED)
	assert_eq(KrumpSuitSheet.strike_cell(_f), POINT, "the limbs set out for it")
	_in(KrumpMoves.AIRSTRIKE, BossFight.State.ACTIVE)
	assert_eq(KrumpSuitSheet.cell(_f, 0), POINT)
	KrumpCall.forced = 0
	_in(KrumpMoves.AIRSTRIKE, BossFight.State.WINDUP)
	assert_eq(KrumpSuitSheet.cell(_f, 0), POINT, "off: as shipped")
	assert_eq(KrumpSuitSheet.strike_cell(_f), KrumpSuitSheet.NO_CELL)


func test_no_other_blow_is_drawn_or_posed_otherwise() -> void:
	for blow: StringName in _f.spec.attacks:
		if blow == KrumpMoves.AIRSTRIKE:
			continue
		for state: BossFight.State in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
			_in(blow, state)
			KrumpCall.forced = 1
			var on: Array = [KrumpSuitSheet.cell(_f, 0), KrumpSuitSheet.strike_cell(_f)]
			assert_false(KrumpCall.calling(_f), String(blow))
			KrumpCall.forced = 0
			assert_eq(on, [KrumpSuitSheet.cell(_f, 0), KrumpSuitSheet.strike_cell(_f)])


func test_his_own_shell_bursts_once_and_a_broken_call_does_not() -> void:
	var b: KrumpShellBurst = KrumpShellBurst.new()
	_in(KrumpMoves.AIRSTRIKE, BossFight.State.WINDUP)
	b.step(_f, _s)
	_f.state = BossFight.State.DOWN
	b.step(_f, _s)
	assert_eq(b.bursts.size(), 0, "his stance broke: no shell")
	_f.state = BossFight.State.WINDUP
	b.step(_f, _s)
	_f.state = BossFight.State.ACTIVE
	b.step(_f, _s)
	b.step(_f, _s)
	assert_eq(b.bursts.size(), 1)


func test_each_extra_shell_bursts_where_it_lands_and_a_cleared_one_does_not() -> void:
	var b: KrumpShellBurst = KrumpShellBurst.new()
	_s.call_in(2)
	for i: int in _s.table.strike_every * 2 + _s.table.strike_tell + 2:
		@warning_ignore("return_value_discarded")
		_s.step(Vector2(50.0, float(i)), 0.4, Vector2.ZERO)
		b.step(_f, _s)
	assert_eq(b.bursts.size(), 2)
	assert_ne(b.bursts[0].at, b.bursts[1].at)
	_s.call_in(1)
	for i: int in _s.table.strike_every + 5:
		@warning_ignore("return_value_discarded")
		_s.step(Vector2.ZERO, 0.4, Vector2.ZERO)
		b.step(_f, _s)
	_s.shells.clear()  # the eject
	b.step(_f, _s)
	assert_eq(b.bursts.size(), 2)


func test_a_burst_is_no_wider_than_its_shadow() -> void:
	var airstrike: BossAttack = _f.spec.attacks[KrumpMoves.AIRSTRIKE]
	for reach: float in [airstrike.radius_m, _s.table.strike_radius_m]:
		assert_lte(KrumpShellBurst.core_m(reach), reach * KrumpTells.SHADOW_K)
