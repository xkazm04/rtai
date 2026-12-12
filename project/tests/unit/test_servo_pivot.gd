extends GutTest
## n38 gap 2: between blows a Rivet far off Servo's facing meets a burst pivot (ServoPivot,
## servo.json duel.pivot): he whips round, hops to his standoff, then waits out a cooldown.

const RIVET_R: float = 0.6
## The pivot the tests run (the shipped block may differ; these numbers pin the formulas).
const PIVOT: Dictionary = {
	"pivot": {"cd_s": 2.0, "deg": 70.0, "dps": 720.0, "hop_m": 1.2, "s": 0.25, "stand_m": 3.2}
}


func _servo(seed_v: int = 4) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(seed_v)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


func _answer(f: BossFight) -> ServoAnswer:
	return (f.moves as ServoMoves).duel.answer


## Degrees between his facing and Rivet after `ticks` with Rivet at his flank.
func _flank(pivot: bool, ticks: int) -> float:
	var f: BossFight = _servo()
	_answer(f).pivot = ServoPivot.from_row(PIVOT if pivot else {})
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000  # no attack: only the movement
	var at: Vector2 = f.body.pos + Vector2(0.0, 3.2)
	for i: int in ticks:
		@warning_ignore("return_value_discarded")
		f.step(i, at, RIVET_R)
	return rad_to_deg(absf(f.body.facing.angle_to((at - f.body.pos).normalized())))


func test_a_rivet_at_his_flank_meets_a_burst_pivot() -> void:
	var turn: float = BossAttack.opt(BossSpec.shipped(&"servo").brain, "turn_dps", 0.0)
	assert_gt(_flank(false, 15), 90.0 - turn * 16.0 / 60.0 - 1.0, "his standing turn: 130 deg/s")
	assert_lt(_flank(true, 15), 1.0, "the pivot: square to Rivet in a quarter second")


func test_the_pivot_hops_him_to_his_standoff_and_waits_its_cooldown() -> void:
	var f: BossFight = _servo()
	var pv: ServoPivot = ServoPivot.from_row(PIVOT)
	_answer(f).pivot = pv
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000
	var p: Vector2 = f.body.pos
	var hug: Vector2 = p + Vector2(0.0, 1.8)  # at his flank, inside his standoff
	for i: int in pv.ticks + 1:
		@warning_ignore("return_value_discarded")
		f.step(i, hug, RIVET_R)
	assert_eq(pv.count, 1)
	assert_almost_eq(f.body.pos.distance_to(hug), 3.0, 0.3, "1.2 m out, then a footwork step")
	var other: Vector2 = f.body.pos + f.body.facing.rotated(PI / 2.0) * 3.0  # to his flank again
	for i: int in 60:
		@warning_ignore("return_value_discarded")
		f.step(pv.ticks + 1 + i, other, RIVET_R)
	assert_eq(pv.count, 1, "no second pivot inside cd_s")
	assert_eq(ServoPivot.from_row({}).on(), false, "no block: no pivot")


func test_the_shipped_pivot_is_on() -> void:
	var pv: ServoPivot = ServoDuel.shipped().answer.pivot
	assert_true(pv.on())
	assert_eq(pv.ticks, 15, "a quarter second")
	assert_gt(pv.dps, 3.0 * BossAttack.opt(BossSpec.shipped(&"servo").brain, "turn_dps", 0.0))


func test_right_behind_him_the_snap_blows_answer_not_the_pivot() -> void:
	var f: BossFight = _servo()
	var pv: ServoPivot = ServoPivot.from_row(PIVOT)
	_answer(f).pivot = pv
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000
	var back: Vector2 = f.body.pos + Vector2(3.0, 0.0)  # facing LEFT: dead behind
	for i: int in 10:
		@warning_ignore("return_value_discarded")
		f.step(i, back, RIVET_R)
	assert_eq(pv.count, 0)
