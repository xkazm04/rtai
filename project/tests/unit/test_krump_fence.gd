extends GutTest
## The general's fencing (KrumpFence, n37): footwork in single steps with a plant, and the blade
## that takes the swing his dodge is not ready for.

var _fight: BossFight
var _moves: KrumpMoves
var _fence: KrumpFence
var _brain: BossBrain
var _table: KrumpTable = KrumpTable.shipped()


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, rng)
	_brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.brain = _brain
	_fight.start(spec.phases.size() - 1)
	_moves = _fight.moves as KrumpMoves
	_fence = _moves.fence
	_fight.body.pos = Vector2.ZERO
	_fight.body.facing = Vector2.RIGHT


func _foot(rivet: Vector2, ticks: int) -> void:
	for i: int in ticks:
		_brain.feed(_fight, rivet)
		_fence.footwork(_fight, _brain)


func test_it_is_the_last_stands_only() -> void:
	assert_true(_fence.on())
	var suit: BossFight = BossFight.new(_fight.spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	suit.start(0)
	assert_false((suit.moves as KrumpMoves).fence.on())
	assert_true(_fence.engaged(4.5))
	assert_false(_fence.engaged(4.6), "beyond far_m the shared mover runs him in")


func test_he_advances_one_step_then_plants() -> void:
	var rivet: Vector2 = Vector2(4.0, 0)  # guard_m 2.2: 1.8 m too far
	_foot(rivet, 1)
	assert_eq(_fence.steps, 1)
	assert_eq(_fight.body.pos, Vector2.ZERO, "the tick the step is chosen he has not moved")
	_foot(rivet, 8)  # step_s 0.13 = 8 ticks
	assert_almost_eq(_fight.body.pos, Vector2(0.9, 0), Vector2(0.001, 0.001))
	_foot(rivet, 7)  # rest_s 0.12 = 7 ticks: planted
	assert_almost_eq(_fight.body.pos, Vector2(0.9, 0), Vector2(0.001, 0.001))
	assert_eq(_fence.steps, 1)
	_foot(rivet, 1)
	assert_eq(_fence.steps, 2)


func test_he_retreats_from_a_rivet_inside_his_guard() -> void:
	_foot(Vector2(1.2, 0), 9)
	assert_almost_eq(_fight.body.pos, Vector2(-0.9, 0), Vector2(0.001, 0.001))


func test_at_his_guard_he_steps_round_rivet() -> void:
	_foot(Vector2(2.2, 0), 9)
	assert_almost_eq(absf(_fight.body.pos.y), 0.9, 0.001)
	assert_almost_eq(_fight.body.pos.x, 0.0, 0.001)


func test_the_blade_takes_a_swing_once_per_cooldown() -> void:
	_brain.feed(_fight, Vector2(2.0, 0))
	assert_true(_fence.parry(_fight, _brain.seen))
	assert_eq(_fence.parry_left, BossAttack.ticks(0.35))
	assert_true(_fence.covered())
	assert_false(_fence.parry(_fight, _brain.seen), "on its cooldown: the next swing lands")
	_fence.step(_fight, true)
	_fence.step(_fight, true)
	assert_eq(_fence.clashes, 1, "one clash per parry")
	for i: int in BossAttack.ticks(0.35):
		_fence.step(_fight, false)
	assert_false(_fence.covered())


func test_no_parry_from_behind_or_out_of_reach() -> void:
	_brain.feed(_fight, Vector2(-2.0, 0))
	assert_false(_fence.parry(_fight, _brain.seen), "his back is open")
	_brain.feed(_fight, Vector2(3.6, 0))
	assert_false(_fence.parry(_fight, _brain.seen), "beyond reach_m 3.2")


func test_the_moves_dodge_first_and_parry_second() -> void:
	var rivet: Vector2 = Vector2(2.0, 0)
	_brain.feed(_fight, rivet)
	_brain.seen.swinging = true
	_moves.brain_step(_fight, _brain)
	assert_eq(_fence.dodges, 1, "the first swing: the hop")
	for i: int in _table.dodge_ticks:
		@warning_ignore("return_value_discarded")
		_moves.tick(_fight, rivet, 0.6)
	_brain.seen.swinging = false
	_moves.brain_step(_fight, _brain)
	_brain.feed(_fight, _fight.body.pos + _fight.body.facing * 2.0)
	_brain.seen.swinging = true
	_moves.brain_step(_fight, _brain)
	assert_eq(_fence.dodges, 1)
	assert_eq(_fence.parries, 1, "the second, inside the dodge's cooldown: the blade")


func test_he_draws_before_his_first_blow_on_foot() -> void:
	for id: StringName in _fight.spec.phases[_fight.phase].attacks:
		assert_eq(_fight.ready_at[id], _fight.now() + KrumpMoves.DRAW_TICKS)
	var plain: BossFight = BossFight.new(_fight.spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	plain.start(plain.spec.phases.size() - 1)
	assert_true(plain.ready_at.is_empty(), "without the brain the base's last stand, untouched")
