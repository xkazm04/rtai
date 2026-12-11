extends GutTest
## The general's held beat (KrumpBeat, krump.json fence.beat, n37): a cut held at the top of its
## tell for an exact number of ticks, never another blow, and learnt from what it cost Rivet.

const CFG: Dictionary = {
	"at_s": 0.07, "hold_s": [0.25, 0.25], "ids": ["sabre_cut"], "learn": 0.1, "p": [0.2, 1.0]
}

var _fight: BossFight
var _beat: KrumpBeat


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_beat = KrumpBeat.new()


func _setup(p_start: float) -> void:
	var cfg: Dictionary = CFG.duplicate()
	cfg["p_start"] = p_start
	_beat.setup(cfg, RngRegistry.new(5).stream(&"t"))


## Ticks the tell of `id` takes from its first tick to its blow, the beat stepping each tick.
func _tell_ticks(id: StringName) -> int:
	_fight.state = BossFight.State.IDLE
	_beat.step(_fight, 1.0)
	_fight.attack = _fight.spec.attacks[id]
	_fight.state = BossFight.State.WINDUP
	_fight.t = 0
	var n: int = 0
	while _fight.t < _fight.attack.windup and n < 500:
		_fight.t += 1
		n += 1
		_beat.step(_fight, 1.0)
	_fight.state = BossFight.State.ACTIVE
	_beat.step(_fight, 1.0)
	return n


func test_a_held_cut_stands_still_for_its_hold_then_falls() -> void:
	_setup(1.0)  # p 1: every cut of ids is held
	var windup: int = _fight.spec.attacks[&"sabre_cut"].windup
	var seen: Array[int] = []
	_fight.attack = _fight.spec.attacks[&"sabre_cut"]
	_fight.state = BossFight.State.WINDUP
	_fight.t = 0
	for i: int in windup + 30:
		_fight.t += 1
		_beat.step(_fight, 1.0)
		seen.append(_fight.tell_left())
	assert_eq(_beat.held, 1)
	assert_eq(seen.count(5), 16, "the tick it reaches 5 ticks left, then 15 ticks of hold")
	assert_eq(seen.count(4), 1, "then the tell runs on")


func test_the_hold_adds_exactly_hold_s() -> void:
	_setup(1.0)
	var windup: int = _fight.spec.attacks[&"sabre_cut"].windup
	assert_eq(_tell_ticks(&"sabre_cut"), windup + 15)


func test_never_held_at_p_zero_nor_for_another_blow() -> void:
	var off: Dictionary = CFG.duplicate()
	off["p"] = [0.0, 0.0]
	off["p_start"] = 0.0
	_beat.setup(off, RngRegistry.new(5).stream(&"t"))
	var cut: int = _fight.spec.attacks[&"sabre_cut"].windup
	assert_eq(_tell_ticks(&"sabre_cut"), cut)
	_setup(1.0)
	var back: int = _fight.spec.attacks[&"sabre_back"].windup
	assert_eq(_tell_ticks(&"sabre_back"), back, "not in ids")
	assert_eq(_beat.held, 0)


func test_off_without_a_row() -> void:
	_beat.setup({}, null)
	assert_false(_beat.on())
	assert_eq(_tell_ticks(&"sabre_cut"), _fight.spec.attacks[&"sabre_cut"].windup)


func test_what_worked_comes_back_and_what_failed_is_dropped() -> void:
	_setup(1.0)
	assert_gt(_tell_ticks(&"sabre_cut"), 0)
	assert_eq(_beat.held, 1)
	_fight.state = BossFight.State.RECOVER
	_beat.step(_fight, 0.8)  # it cost Rivet hp
	assert_almost_eq(_beat.p, 1.0, 0.0001, "already at the top of its range")
	assert_eq(_beat.worked, 1)
	assert_gt(_tell_ticks(&"sabre_cut"), 0)
	_fight.state = BossFight.State.RECOVER
	_beat.step(_fight, 1.0)  # Rivet took nothing (parried, blocked clean, out of reach)
	assert_almost_eq(_beat.p, 0.9, 0.0001)
	assert_eq(_beat.telemetry(), {"held": 2, "worked": 1, "p": 0.9})
	_beat.p = 0.25
	assert_gt(_tell_ticks(&"sabre_cut"), 0)  # held or not, an unheld cut is not judged
	_fight.state = BossFight.State.RECOVER
	_beat.step(_fight, 1.0)
	assert_true(_beat.p >= 0.2 - 0.0001, "never below p's min")


func test_only_quick_blows_a_guard_stops_are_held_in_each_phase() -> void:
	var table: KrumpTable = KrumpTable.shipped()
	for phase: BossSpec.Phase in _fight.spec.phases:
		var row: Dictionary = BossAttack.opt_object(table.beat, String(phase.id))
		for id: Variant in row.get("ids", []):
			var a: BossAttack = _fight.spec.attacks[StringName(str(id))]
			assert_true(phase.attacks.has(a.id), "%s is thrown in %s" % [id, phase.id])
			assert_true(a.parryable and a.blockable and a.tier == &"quick", String(a.id))
