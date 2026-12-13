extends GutTest
## n39 rivet: the drawn row a beat puts on the figure, and the facing it is drawn in
## (RivetBeatRows): the generated cells for a perfect parry, a hit from the front and the fall.


func _run(feel: RivetBeats, ticks: int) -> void:
	for i: int in ticks:
		feel.step()


func test_a_perfect_parry_throws_his_arms_open_and_a_plain_one_crosses_them() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_guard(true, true, Vector2.RIGHT)
	assert_eq(feel.guard_phase(-1), RivetBeatRows.DEFLECT)
	feel.on_guard(true, false, Vector2.RIGHT)
	assert_eq(feel.guard_phase(-1), RivetBeatRows.CROSS)
	feel.on_guard(false, false, Vector2.RIGHT)
	assert_eq(feel.guard_phase(-1), RivetBeatRows.CROSS)


func test_the_fall_is_two_cells_and_then_the_sprawl_he_keeps() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.swinging = true
	feel.on_death(Vector2.LEFT, RivetBeatRows.facing(Vector2.LEFT))
	assert_eq(feel.guard_phase(-1), RivetBeatRows.FALL, "even out of a swing")
	_run(feel, RivetBeatRows.FALL_TICKS)
	assert_eq(feel.guard_phase(-1), RivetBeatRows.LAND)
	_run(feel, RivetBeatRows.LAND_TICKS)
	assert_eq(feel.guard_phase(-1), -1, "the sprawl cell is the card's own")
	_run(feel, 300)
	assert_eq(feel.guard_phase(-1), -1)


func test_a_blow_is_faced_from_where_it_came() -> void:
	assert_eq(RivetBeatRows.facing(Vector2.LEFT), 0, "it flew left: it came from the right")
	assert_eq(RivetBeatRows.facing(Vector2.UP), 2, "it came from the camera's side")
	assert_eq(RivetBeatRows.facing(Vector2.RIGHT), 4)
	assert_eq(RivetBeatRows.facing(Vector2.DOWN), 6)
	assert_eq(RivetBeatRows.facing(Vector2.ZERO), -1)


func test_a_heavy_hit_from_the_front_bends_him_away_from_it() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.on_hurt(Vector2.LEFT, 1.0, RivetBeatRows.facing(Vector2.LEFT))
	var row: int = feel.guard_phase(-1)
	assert_eq(row, RivetBeatRows.HIT)
	assert_eq(RivetBeatRows.fitted(feel, row, 0), RivetBeatRows.HIT, "he looked at it")
	assert_eq(RivetBeatRows.fitted(feel, row, 2), RivetBeatRows.HIT, "from his side: still a hit")
	assert_eq(RivetBeatRows.oct(feel, RivetBeatRows.HIT, 2), 0, "drawn facing the blow")
	assert_eq(RivetBeatRows.fitted(feel, row, 4), RivetBeatRows.FLUNG, "in the back: no turn")
	assert_eq(RivetBeatRows.oct(feel, RivetBeatRows.FLUNG, 4), 4, "his own facing")
	assert_eq(RivetBeatRows.oct(feel, RivetBeatRows.CROSS, 3), 3)
	feel.on_hurt(Vector2.LEFT, 0.35, 0)
	assert_eq(feel.guard_phase(-1), -1, "a round only tips him")


func test_with_the_fall_drawn_the_squash_waits_for_the_sprawl() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.falls = true
	feel.on_death(Vector2.LEFT)
	assert_eq(RivetBeatPose.scale(feel), Vector2.ONE, "the fall cells are drawn as painted")
	_run(feel, RivetBeatRows.FALL_TICKS + RivetBeatRows.LAND_TICKS)
	assert_lt(RivetBeatPose.scale(feel).y, 0.9, "the sprawl lands")
	_run(feel, 20)
	assert_almost_eq(RivetBeatPose.scale(feel).y, 1.0, 0.001, "and settles")


func test_with_a_gun_or_a_blade_in_hand_a_heavy_hit_keeps_his_own_cells() -> void:
	var feel: RivetBeats = RivetBeats.new()
	feel.armed = true
	feel.on_hurt(Vector2.LEFT, 1.0, RivetBeatRows.facing(Vector2.LEFT))
	assert_eq(feel.guard_phase(-1), -1, "the rows draw bare claws: the weapon would blink out")
	assert_ne(RivetBeatPose.push(feel), Vector2.ZERO, "the lean still throws him")
	feel.on_death(Vector2.LEFT, RivetBeatRows.facing(Vector2.LEFT))
	assert_eq(feel.guard_phase(-1), RivetBeatRows.FALL, "he drops it when he dies")
