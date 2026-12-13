extends GutTest
## n39 rivet: his boots on the ground (RivetSway.boots, RivetDust): a hard stop out of a run
## skids once, a start out of standing kicks a puff, a walk and a steady run kick nothing.


func _run(sway: RivetSway, vel: Vector2, ticks: int) -> void:
	for i: int in ticks:
		sway.boots(vel)


func test_a_run_that_stops_dead_skids_once() -> void:
	var sway: RivetSway = RivetSway.new()
	_run(sway, Vector2.ZERO, 10)
	_run(sway, Vector2(9.0, 0.0), 30)
	assert_eq(sway.starts, 1, "out of standing: one puff")
	assert_eq(sway.skids, 0, "a steady run")
	_run(sway, Vector2.ZERO, 30)
	assert_eq(sway.skids, 1)
	assert_eq(sway.starts, 1)


func test_a_reversal_out_of_a_run_skids() -> void:
	var sway: RivetSway = RivetSway.new()
	_run(sway, Vector2(9.0, 0.0), 30)
	_run(sway, Vector2(-9.0, 0.0), 3)
	assert_eq(sway.skids, 1)


## The sim's own curves (round 3, a staged sprint in the hub, his position every tick).
func test_the_games_own_dead_stop_and_sprint_start_kick_dust() -> void:
	var sway: RivetSway = RivetSway.new()
	_run(sway, Vector2.ZERO, 10)
	for i: int in 24:
		sway.boots(Vector2(minf(0.4 * i, 9.3), 0.0))
	assert_eq(sway.starts, 1, "a sprint out of standing gains 0.4 m/s a tick")
	_run(sway, Vector2(9.3, 0.0), 20)
	for i: int in 16:
		sway.boots(Vector2(maxf(9.3 - 0.6 * i, 0.0), 0.0))
	assert_eq(sway.skids, 1, "a dead stop sheds 0.6 m/s a tick")
	var walk: RivetSway = RivetSway.new()
	_run(walk, Vector2(9.3, 0.0), 30)
	for i: int in 16:
		walk.boots(Vector2(maxf(9.3 - 0.6 * i, 6.75), 0.0))
	assert_eq(walk.skids, 0, "sprint let go, the stick held: he slows to the walk")
	var back: RivetSway = RivetSway.new()
	_run(back, Vector2(-9.3, 0.0), 30)
	for i: int in 12:
		back.boots(Vector2(-9.3 + 0.4 * i, 0.0))
	assert_eq(back.skids, 1, "the stick thrown the other way brakes 0.4 m/s a tick")


func test_a_walk_that_stops_and_a_slow_stop_do_not() -> void:
	var sway: RivetSway = RivetSway.new()
	_run(sway, Vector2(6.75, 0.0), 30)
	_run(sway, Vector2.ZERO, 30)
	assert_eq(sway.skids, 0, "a walk")
	var eased: RivetSway = RivetSway.new()
	_run(eased, Vector2(9.0, 0.0), 30)
	for i: int in 45:
		eased.boots(Vector2(9.0 - 0.2 * i, 0.0))
	assert_eq(eased.skids, 0, "he eased off over two thirds of a second")


func test_the_dust_flies_the_way_he_was_going_and_fades() -> void:
	var dust: RivetDust = autofree(RivetDust.new())
	dust.kick(Vector2(2.0, 3.0), Vector2.RIGHT, 1.0)
	assert_eq(dust.count(), RivetDust.STREAKS)
	dust.kick(Vector2.ZERO, Vector2.ZERO, 1.0)
	assert_eq(dust.count(), RivetDust.STREAKS, "no direction, no dust")
	for i: int in RivetDust.LIFE:
		dust.step()
	assert_eq(dust.count(), 0)


func test_a_roll_kicks_dust_off_and_throws_more_where_he_lands() -> void:
	var sway: RivetSway = RivetSway.new()
	sway.dust = autofree(RivetDust.new())
	sway.rolled(true, Vector2.RIGHT)
	var off: int = sway.dust.count()
	assert_gt(off, 0, "the push-off")
	sway.rolled(false, Vector2.RIGHT)
	assert_gt(sway.dust.count() - off, off, "the landing throws more")
	var bare: RivetSway = RivetSway.new()
	bare.rolled(true, Vector2.RIGHT)
	assert_null(bare.dust, "no dust node (a unit of the sim side): nothing to do")
