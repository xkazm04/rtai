extends GutTest
## Krump's own moves (KrumpMoves): the airstrike's ring stands ahead of Rivet, phase 2 walks more
## shells along his path, he ejects into the last stand, and on foot he hops out of a swing.

var _fight: BossFight
var _moves: KrumpMoves
var _table: KrumpTable = KrumpTable.shipped()
var _r: float = CombatTuning.shipped().rivet["radius_m"]


func before_each() -> void:
	_enter(0)


func _enter(phase: int) -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(10, 0))
	_fight.start(phase)
	_moves = _fight.moves as KrumpMoves


func _strike(target: Vector2) -> BossAttack:
	var a: BossAttack = _fight.spec.attacks[KrumpMoves.AIRSTRIKE]
	_fight.begin(a, target)
	return a


func test_the_airstrike_ring_stands_on_rivet_not_on_the_suit() -> void:
	var target: Vector2 = Vector2(-12, 3)
	var a: BossAttack = _strike(target)
	for i: int in 3:
		assert_eq(_fight.step(i + 1, target, _r), 0.0)
	assert_almost_eq(_fight.origin.distance_to(target), 0.0, 0.01)
	assert_true(_fight.locked)
	var hit: float = 0.0
	for i: int in a.windup + a.active:  # Rivet stays: it lands
		hit += _fight.step(i + 4, target, _r)
	assert_eq(hit, a.damage)


func test_a_step_out_of_the_fixed_ring_dodges_it() -> void:
	var target: Vector2 = Vector2(-12, 3)
	var a: BossAttack = _strike(target)
	var away: Vector2 = target + Vector2(0, a.radius_m + _r + 0.5)
	var hit: float = 0.0
	for i: int in a.windup + a.active + 2:
		hit += _fight.step(i + 1, target if i < 20 else away, _r)
	assert_almost_eq(_fight.origin.distance_to(target), 0.0, 0.01, "the ring did not follow")
	assert_eq(hit, 0.0)


func test_phase_two_walks_extra_shells_and_leaves_nothing_behind() -> void:
	_enter(1)
	assert_gt(_table.strike_extra[1], 0)
	assert_eq(_table.strike_extra[0], 0, "phase 1: the one ring")
	var target: Vector2 = Vector2(-12, 3)
	var a: BossAttack = _strike(target)
	@warning_ignore("return_value_discarded")
	_fight.step(1, target, _r)
	assert_eq(_moves.strikes.shells.size(), _table.strike_extra[1])
	var last: int = a.length() + _table.strike_every * 3 + _table.strike_tell
	var hit: float = 0.0
	for i: int in last:  # Rivet keeps running: every ring lands on empty floor
		hit += _fight.step(i + 2, Vector2(-12, 30 + i), _r)
	assert_eq(_moves.strikes.shells.size(), 0, "no shell stays on the floor")
	assert_eq(_moves.strikes.called, _table.strike_extra[1])
	assert_eq(hit, 0.0)


func test_a_shell_lands_once_on_a_rivet_who_stays() -> void:
	var s: KrumpStrikes = KrumpStrikes.new(_table)
	s.call_in(1)
	var hit: float = 0.0
	for i: int in _table.strike_every + _table.strike_tell + 5:
		if i == _table.strike_every + 3:
			assert_ne(s.threat_away(Vector2.ZERO, _r), Vector2.ZERO, "the bot reads the ring")
		hit += s.step(Vector2.ZERO, _r, Vector2.ZERO)
	assert_eq(hit, _table.strike_damage)
	assert_eq(s.landed, 1)


func test_he_ejects_into_the_last_stand() -> void:
	var last: int = _fight.spec.phases.size() - 1
	var suit_r: float = _fight.body.radius_m
	_enter(last)
	assert_true(_moves.ejected)
	assert_eq(_fight.body.radius_m, _table.general_radius_m)
	assert_lt(_fight.body.radius_m, suit_r)
	assert_almost_eq(_fight.body.pos.distance_to(_moves.wreck_at), _table.eject_m, 0.001)
	assert_eq(_fight.spec.brain, _table.general_brain)
	assert_eq(_moves.solids().size(), 1, "the empty suit is cover")
	assert_true(_moves.solids()[0].has_point(_moves.wreck_at))
	assert_false(KrumpShield.up(_fight, _moves.ejected))


func test_on_foot_he_hops_out_of_a_swing_then_may_strike() -> void:
	_enter(_fight.spec.phases.size() - 1)
	var brain: BossBrain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))
	var rivet: Vector2 = _fight.body.pos + Vector2.LEFT * (_table.dodge_reach_m - 0.5)
	var from: Vector2 = _fight.body.pos
	brain.feed(_fight, rivet)
	brain.seen.swinging = true
	_moves.brain_step(_fight, brain)
	assert_eq(_moves.fence.dodges, 1)
	for id: StringName in _fight.spec.phases[_fight.phase].attacks:
		assert_gte(_fight.ready_at[id], _fight.now() + _table.dodge_ticks, "no blow mid hop")
	for i: int in _table.dodge_ticks:
		@warning_ignore("return_value_discarded")
		_moves.tick(_fight, rivet, _r)
	assert_almost_eq(_fight.body.pos.distance_to(from), _table.dodge_m, 0.01)
	assert_gt(_fight.body.pos.distance_to(rivet), _table.dodge_reach_m, "out of the blade's reach")
	brain.seen.swinging = false
	_moves.brain_step(_fight, brain)
	brain.seen.swinging = true
	_moves.brain_step(_fight, brain)
	assert_eq(_moves.fence.dodges, 1, "the dodge has a cooldown")


func test_the_suit_never_dodges() -> void:
	var brain: BossBrain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))
	brain.feed(_fight, _fight.body.pos + Vector2.LEFT * 2.0)
	brain.seen.swinging = true
	_moves.brain_step(_fight, brain)
	assert_eq(_moves.fence.dodges, 0)


func test_the_sheet_column_follows_the_facing() -> void:
	assert_eq(KrumpBodyView.column(Vector2.DOWN), 0)
	assert_eq(KrumpBodyView.column(Vector2.RIGHT), 2)
	assert_eq(KrumpBodyView.column(Vector2.LEFT), 2)
	assert_eq(KrumpBodyView.column(Vector2.UP), 4)
