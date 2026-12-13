extends GutTest
## n39 rivet: what lands on Rivet's body (RivetBeats): blows, his own weight, his death.


func _run(feel: RivetBeats, ticks: int) -> void:
	for i: int in ticks:
		feel.step()


func test_a_round_tips_him_less_than_a_slab() -> void:
	var slab: RivetBeats = RivetBeats.new()
	slab.on_hurt(Vector2.RIGHT, 1.0)
	var round_hit: RivetBeats = RivetBeats.new()
	round_hit.on_hurt(Vector2.RIGHT, 0.35)
	assert_gt(RivetBeatPose.push(slab).x, RivetBeatPose.push(round_hit).x * 2.0)
	assert_gt(RivetBeatPose.push(round_hit).x, 0.05, "but a round still shows")


func test_a_heavy_blow_flings_his_arms_unless_he_is_swinging() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_hurt(Vector2.RIGHT, 1.0)
	assert_eq(feel.guard_phase(-1), RivetBeatRows.HIT)
	feel.swinging = true
	assert_eq(feel.guard_phase(-1), -1, "the swing keeps its cells")
	feel.on_guard(true, true, Vector2.RIGHT)
	_run(feel, RivetBeats.BRACE[RivetBeats.Beat.PERFECT])
	assert_eq(feel.guard_phase(-1), -1, "nor a parry's cross-block, once its brace let go")
	assert_eq(feel.guard_phase(3), -1, "nor the broken guard's own row")
	feel.swinging = false
	assert_eq(feel.guard_phase(-1), RivetBeatRows.DEFLECT)
	feel.on_hurt(Vector2.RIGHT, 1.0)
	_run(feel, RivetBeats.STAGGER_TICKS)
	assert_eq(feel.guard_phase(-1), -1)
	feel.on_hurt(Vector2.RIGHT, 0.35)
	assert_eq(feel.guard_phase(-1), -1, "a round does not")


func test_his_weight_leans_into_a_start_and_back_off_a_stop() -> void:
	var feel: RivetBeats = RivetBeats.new()
	for i: int in 12:
		feel.drift(Vector2(30.0, 0.0))
	assert_gt(feel.sway.x, 0.12, "leans the way he speeds up")
	assert_lte(feel.sway.length(), RivetBeats.SWAY_MAX)
	for i: int in 8:
		feel.drift(Vector2(-60.0, 0.0))
	assert_lt(feel.sway.x, -0.1, "and back as he brakes")
	for i: int in 60:
		feel.drift(Vector2.ZERO)
	assert_eq(feel.sway, Vector2.ZERO, "upright at a steady pace")


func test_death_drops_him_and_the_collar_gutters_out() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	feel.on_death(Vector2.LEFT)
	assert_eq(feel.beat, RivetBeats.Beat.DEATH)
	assert_gt(RivetBeatPose.scale(feel).y, 1.2, "lands stretched")
	assert_eq(RivetBeatPose.glow(feel), 1.0)
	_run(feel, 5)
	assert_lt(RivetBeatPose.scale(feel).y, 0.9, "squashes")
	_run(feel, 20)
	assert_almost_eq(RivetBeatPose.scale(feel).y, 1.0, 0.001, "settles")
	assert_eq(RivetBeatPose.glow(feel), 0.0, "the collar is dark")
	_run(feel, 600)
	assert_eq(feel.beat, RivetBeats.Beat.DEATH, "until he is alive again")
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.DEATH)


func test_hurt_tips_him_the_way_the_blow_went() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_opening(false, Vector2.RIGHT)
	feel.on_hurt(Vector2(0.0, 1.0))
	assert_eq(feel.beat, RivetBeats.Beat.HURT, "a blow that lands ends the stance")
	assert_gt(RivetBeatPose.push(feel).y, 0.3)
	assert_almost_eq(RivetBeatPose.push(feel).x, 0.0, 0.001)
	assert_gt(RivetBeatPose.slide(feel).y, 0.05)


func test_the_roll_tucks_in_and_lands_with_a_squash() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_roll(true)
	assert_eq(feel.beat, RivetBeats.Beat.TUCK)
	assert_lt(RivetBeatPose.scale(feel).x, 0.9, "the ball starts small")
	_run(feel, 6)
	assert_eq(feel.beat, RivetBeats.Beat.NONE)
	feel.on_roll(false)
	assert_eq(feel.beat, RivetBeats.Beat.LAND)
	assert_lt(RivetBeatPose.scale(feel).y, 0.9, "he lands low")
	assert_gt(RivetBeatPose.scale(feel).x, 1.0, "and wide")
	_run(feel, 8)
	assert_eq(feel.beat, RivetBeats.Beat.NONE)


func test_a_roll_keeps_what_it_earned() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_roll(true)
	feel.on_opening(true, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	_run(feel, 7)
	feel.on_roll(false)
	assert_eq(feel.beat, RivetBeats.Beat.READY, "the landing does not cut the stance")
	feel.on_roll(true)
	assert_eq(feel.beat, RivetBeats.Beat.TUCK, "a new roll drops it")


func test_the_brace_holds_through_a_swing_pressed_on_the_parry() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(true, false, Vector2.RIGHT)
	feel.swinging = true
	assert_eq(feel.guard_phase(-1), 2, "attack on the parry's own tick: the cross-block shows")
	_run(feel, RivetBeats.BRACE[RivetBeats.Beat.PARRY] - 1)
	assert_eq(feel.guard_phase(-1), 2)
	_run(feel, 1)
	assert_eq(feel.guard_phase(-1), -1, "then the swing has him")


func test_an_answer_pressed_behind_the_brace_winds_up_when_it_lets_go() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(true, true, Vector2.RIGHT)
	feel.on_opening(false, Vector2.RIGHT)
	feel.on_swing(true, false, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT, "the brace is not cut by the answer")
	_run(feel, RivetBeats.BRACE[RivetBeats.Beat.PERFECT] - 1)
	assert_eq(feel.beat, RivetBeats.Beat.PERFECT)
	_run(feel, 1)
	assert_eq(feel.beat, RivetBeats.Beat.WIND)
	feel.on_swing(false, true, Vector2.RIGHT)
	assert_eq(feel.beat, RivetBeats.Beat.LUNGE)


func test_the_clash_point_is_at_arms_length_only_under_the_flag() -> void:
	var r: Fighter = Fighter.new()
	r.pos = Vector2(3.0, 4.0)
	r.radius_m = 0.4
	r.facing = Vector2.RIGHT
	var edge: Vector2 = r.pos + Vector2(0.0, 0.4)
	assert_eq(RivetBeatPose.clash_at(r, edge), edge, "flag off: where the duel put it")
	LaunchArgs.parse(["--rivet-feel=draw"])
	var out: Vector2 = RivetBeatPose.clash_at(r, edge)
	assert_almost_eq(out.y - r.pos.y, 0.4 + RivetBeatPose.CLASH_OUT_M, 0.001)
	assert_almost_eq(out.x, r.pos.x, 0.001, "along the line from him to the contact")
	var reach: float = 0.4 + RivetBeatPose.CLASH_OUT_M
	assert_eq(RivetBeatPose.clash_at(r, r.pos), r.pos + r.facing * reach, "no line: his facing")
	LaunchArgs.parse([])
