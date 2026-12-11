extends GutTest
## What Rivet beats is dropped (TorqueRead.fade, torque.json read.fade, BossMoves.pick_k): a row
## Rivet keeps beating is picked at less of its weight, a row that gets through keeps all of it,
## and every other boss's picker weights are untouched.

var _t: TorqueTuning = TorqueTuning.shipped()


func _blows(r: TorqueRead, id: StringName, clean: int, beaten: int) -> void:
	for i: int in clean:
		r.blow(id, &"", true)
	for i: int in beaten:
		r.blow(id, TorqueRead.BLOCK, false)


func test_the_shipped_numbers() -> void:
	assert_eq(_t.read_fade, Vector3(0.15, 3.0, 0.6), "min 0.15, after 3 tries, full at 0.6")


func test_a_row_is_judged_only_after_enough_tries() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	_blows(r, &"spin_kick", 0, 2)
	assert_eq(r.fade(&"spin_kick"), 1.0, "two blocked spins: too few to judge")
	assert_eq(r.fade(&"cross"), 1.0, "a row never thrown keeps its weight")


func test_a_row_rivet_keeps_beating_fades() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	_blows(r, &"spin_kick", 0, 3)
	# record = (0 + 1) / (3 + 2) = 0.2; 0.2 over full 0.6 = 1/3; 0.15 + 0.85 / 3
	assert_almost_eq(r.fade(&"spin_kick"), 0.15 + 0.85 / 3.0, 0.0001)
	_blows(r, &"spin_kick", 0, 40)
	assert_almost_eq(r.fade(&"spin_kick"), 0.15 + 0.85 * (1.0 / 45.0) / 0.6, 0.0001, "toward min")


func test_a_row_that_gets_through_keeps_its_weight_and_one_that_starts_landing_comes_back() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	_blows(r, &"cross", 3, 1)
	assert_eq(r.fade(&"cross"), 1.0, "3 of 4 through: (3 + 1) / 6 is past full")
	for i: int in 6:
		r.blow(&"feint", TorqueRead.ROLL, false, false)
	assert_eq(r.fade(&"feint"), 1.0, "a feint is bait: never judged by landing")
	var last: StringName = r.recent[r.recent.size() - 1]
	assert_eq(last, TorqueRead.ROLL, "but how Rivet met it still counts in the read")
	_blows(r, &"jab", 0, 6)
	var low: float = r.fade(&"jab")
	_blows(r, &"jab", 4, 0)
	assert_gt(r.fade(&"jab"), low, "the jab starts landing: it comes back")


func test_without_fade_numbers_nothing_fades() -> void:
	var off: TorqueRead = TorqueRead.new(TorqueTuning.new())
	_blows(off, &"spin_kick", 0, 20)
	assert_eq(off.fade(&"spin_kick"), 1.0)


func test_the_picker_hook_is_one_for_every_other_boss_and_the_read_for_torque() -> void:
	assert_eq(BossMoves.new().pick_k(&"jab"), 1.0, "the base moves never scale a weight")
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var fight: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	var moves: TorqueMoves = fight.moves as TorqueMoves
	_blows(moves.mind, &"spin_kick", 0, 4)
	assert_eq(moves.pick_k(&"spin_kick"), moves.mind.fade(&"spin_kick"))
	assert_lt(moves.pick_k(&"spin_kick"), 1.0)
