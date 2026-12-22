extends GutTest
## n44 slide: the slide is a move of the shared dodge player, its touch points are whole, a held
## pose settles inside its bounds, and the road's marks are bounded and gone soon after.


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _slide() -> RivetDodgeMove:
	for m: RivetDodgeMove in RivetDodge.moves():
		if m.id == RivetSlideSettle.MOVE:
			return m
	return null


func test_the_slide_is_chosen_before_the_roll_and_fits_the_recovery() -> void:
	assert_eq(RivetDodge.moves()[0].id, RivetSlideSettle.MOVE, "both flags on: the slide is drawn")
	var motion: PlayerMotion = PlayerMotion.shipped()
	assert_lte(_slide().ticks, motion.roll_ticks + motion.recovery_ticks)
	assert_lte(_slide().starts(1), motion.iframe_from + 1, "he is down as the blow passes")
	assert_gte(_slide().starts(2), motion.iframe_to, "and stays down while it cannot hit him")


func test_its_sheet_is_loaded_before_the_first_slide() -> void:
	var none: Array[StringName] = []
	var sheet: String = _slide().path("p70")
	assert_false(sheet in RivetStripWarm.paths("p70", none), "nothing more with the flag off")
	LaunchArgs.parse(PackedStringArray(["--slide-n44=on"]))
	assert_true(sheet in RivetStripWarm.paths("p70", none))


func test_every_facing_has_its_touch_points() -> void:
	for art: String in ["p55", "p70"]:
		for part: StringName in [&"claw", &"boot"] as Array[StringName]:
			for pose: int in RivetSlideMarks.POSES:
				for octant: int in 8:
					var at: Vector2 = RivetSlideMarks.touch_px(part, art, pose, octant)
					assert_between(
						at.length(), 5.0, 120.0, "%s %s %d %d" % [art, part, pose, octant]
					)


func test_a_held_pose_settles_and_stays_in_bounds() -> void:
	var move: RivetDodgeMove = _slide()
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	for tick: int in move.ticks:
		card.transform = Transform2D.IDENTITY
		RivetSlideSettle.settle(card, move, tick, Vector2.RIGHT)
		assert_between(card.scale.y, 0.88, 1.12, "tick %d" % tick)
		assert_lt(absf(card.rotation), 0.12)
		assert_lt(card.position.length(), 1.1)


func test_marks_exist_only_with_the_flag() -> void:
	assert_null(RivetSlideMarks.attach(self, null, null))


func test_marks_are_bounded_and_die_out() -> void:
	var marks: RivetSlideMarks = autofree(RivetSlideMarks.new())
	for i: int in 90:
		marks._age()
		marks._throw(1, Vector2(i, 0.0), Vector2(i, 9.0), Vector2.RIGHT)
		marks._scratch(&"claw", Vector2(i, 0.0), Vector2.RIGHT)
		assert_lte(marks.count(), RivetSlideMarks.MAX_BITS + RivetSlideMarks.MAX_LINES)
	for i: int in RivetSlideMarks.LINE_STAY + RivetSlideMarks.LINE_FADE + 1:
		marks._age()
	assert_eq(marks.count(), 0)


## The slide is only drawn: the roll's own ease-out is a body braking on the road, and the poses are
## timed to it (up once he is slower than a walk).
func test_the_slide_keeps_the_roll_s_own_way_over_the_ground() -> void:
	LaunchArgs.parse(PackedStringArray(["--slide-n44=on"]))
	var motion: PlayerMotion = PlayerMotion.shipped()
	LaunchArgs.parse(PackedStringArray())
	assert_null(motion.pace, "no pace of its own")
	var brake: float = RollPace.share_of(null, _slide().starts(2), motion.roll_ticks)
	var rise: float = RollPace.share_of(null, _slide().starts(3), motion.roll_ticks)
	assert_between(brake * motion.roll_m / SimClock.TICK_DT, 4.0, 7.0, "the boot bites")
	assert_lt(rise * motion.roll_m / SimClock.TICK_DT, 3.0, "he gets up as he stops")
