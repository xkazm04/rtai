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
	assert_eq(feel.guard_phase(-1), 3)
	feel.swinging = true
	assert_eq(feel.guard_phase(-1), -1, "the swing keeps its cells")
	feel.on_guard(true, true, Vector2.RIGHT)
	assert_eq(feel.guard_phase(-1), -1, "nor does a parry's cross-block draw over a strike")
	assert_eq(feel.guard_phase(3), -1, "nor the broken guard's own row")
	feel.swinging = false
	assert_eq(feel.guard_phase(-1), 2)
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
