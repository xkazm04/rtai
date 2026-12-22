extends GutTest
## What a boss does with a read (BossBet): the held beat, the cut to a side, and what a lost bet
## costs him.

const RIVET: Vector2 = Vector2(2.6, 0.0)
const RIVET_R: float = 0.45

var _f: BossFight
var _bet: BossBet
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	_f = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	_f.start()
	_bet = BossBet.new(BossMindTable.new())
	_tick = 0


func _row(id: StringName) -> BossAttack:
	return _f.spec.attacks[id]


## Ticks from `id`'s first tell tick to its strike with the bet on it.
func _tell(id: StringName) -> int:
	_f.begin(_row(id), RIVET)
	var n: int = 0
	while _f.state == BossFight.State.WINDUP and n < 600:
		_tick += 1
		n += 1
		_bet.step(_f, RIVET)
		@warning_ignore("return_value_discarded")
		_f.step(_tick, RIVET, RIVET_R)
	return n


func test_a_held_beat_falls_exactly_that_much_later() -> void:
	var plain: int = _tell(&"press_jab")
	before_each()
	_bet.place(BossBet.HOLD, 0.0, 18)
	assert_eq(_tell(&"press_jab"), plain + 18)


func test_a_cut_still_reaches_a_rivet_who_stands() -> void:
	for id: StringName in _f.spec.attacks:
		var a: BossAttack = _row(id)
		if a.damage <= 0.0 or a.shape == BossAttack.Shape.NONE:
			continue
		_f.attack = a
		_bet.place(BossBet.CUT, -1.0, 0)
		var at: Vector2 = Vector2(maxf(minf(a.max_m, a.range_m) * 0.7, 1.5), 0.0)
		var aim: Vector2 = (at + _bet.aside(_f, at)).normalized()
		assert_gt(aim.y, 0.0, "%s looks to the side" % id)
		if a.shape != BossAttack.Shape.CIRCLE:
			assert_true(BossZone.hits(a, Vector2.ZERO, aim, at, RIVET_R), String(id))


func test_the_step_across_ends_at_the_lock() -> void:
	_f.begin(_row(&"press_jab"), RIVET)
	_bet.place(BossBet.CUT, -1.0, 0)
	_f.t = 6
	_f.locked = false
	_bet.step(_f, RIVET)
	assert_gt(_f.body.pos.y, 0.0, "round Rivet, to his left")
	var at: Vector2 = _f.body.pos
	_f.locked = true
	_bet.step(_f, RIVET)
	assert_eq(_f.body.pos, at)


func test_a_lost_bet_holds_his_recovery_open() -> void:
	_f.begin(_row(&"press_jab"), RIVET)
	_bet.place(BossBet.HOLD, 0.0, 0)
	_f.state = BossFight.State.RECOVER
	_f.t = 5
	_bet.lose(_f, true)
	for i: int in _bet.table.caught_ticks:
		_f.t += 1
		_bet.step(_f, RIVET)
	assert_eq(_f.t, 5, "the clock stood")
	assert_gt(_f.body.pos.length(), 0.6, "and he went on past")
	_f.t += 1
	_bet.step(_f, RIVET)
	assert_eq(_f.t, 6, "then it runs")
