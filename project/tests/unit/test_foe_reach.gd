extends GutTest

var _guard: TestStateGuard


func before_each() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_each() -> void:
	_guard.restore(get_tree())


func _cast(path: String) -> FoeSupport:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(path)
	return FoeSupport.new(FoeSupportProfile.cast(contact.path, contact.registered))


func test_backward_run_lands_on_the_grounded_drawing_after_flight() -> void:
	# A reverse cycle starts with the flight cell. Clamping the next landing
	# to that raised boot dragged a planted shoe through 31 to 44 pixels.
	_retreat(StreetCopWalk.RUN, 1, 0.333887)
	_retreat(CastContractorAnchors.RUN_EIGHT, 2, 0.333333)
	_retreat(CastSwatAnchors.RUN_EIGHT, 1, 0.381325)
	_retreat(CastGunnerAnchors.RUN_EIGHT, 3, 0.366667)


func _retreat(strip: String, column: int, scale_px: float) -> void:
	for mirror: int in 2:
		var step: FoeSupport = _cast("p55/" + strip)
		var heading := Vector2i(column, mirror)
		var delta: Vector2 = Vector2.LEFT * (2.4 if not mirror else -2.4)
		_hold(step, heading, delta, scale_px)


func test_backpedalling_across_the_upper_diagonal_does_not_drag_the_last_boot() -> void:
	# Wave eight, gunner 82 at frames 13418–13428. Movement and facing differ.
	var step: FoeSupport = _cast("p70/" + CastGunnerAnchors.EIGHT)
	_hold(step, Vector2i(3, 1), Vector2(-0.576172, 1.37771), 0.30399)


func test_unbraced_patrol_turn_does_not_move_the_whole_drawing_to_prefer_row_zero() -> void:
	# A stationary officer turned from the rear to a diagonal over the same boot.
	var step: FoeSupport = _cast("p70/" + StreetCopWalk.EIGHT)
	var stance := FoeLanding.new(step.book)
	var previous := Vector2(-5.3, -4.2)
	stance.turn(Vector2i(3, 0), Vector2.ONE * 0.297924, Vector2.ZERO, previous)
	assert_lt(stance.sole.distance_to(previous), 1.0)
	assert_lt(absf(stance.sole.x - stance.foot(stance.row()).x), 5.0)
	stance.braced = true
	stance.turn(Vector2i(3, 0), Vector2.ONE * 0.297924, Vector2.ZERO, previous)
	assert_eq(stance.row(), 0)


func test_shield_brace_releases_over_the_first_walking_boot() -> void:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.head_card = Sprite2D.new()
	rig.add_child(rig.head_card)
	rig.react = HumanReact.new()
	rig.react.slide = Vector2.RIGHT * 0.2
	rig.global_position = Vector2(700, 200)
	var step: FoeSupport = _cast("p70/" + CastRiotAnchors.EIGHT)
	var scale_px: Vector2 = Vector2.ONE * 0.29
	var contact := StreetCopWalk.RigContact.new()
	rig.head_card.set_meta(StreetCopWalk.CONTACT, contact)
	var old: Transform2D = StreetWalkerHit.shield_pose(rig, scale_px)
	assert_eq(old.origin, rig.global_position, "the original grid still follows the rig")
	contact.support = step
	contact.pinned = true
	for frame: int in 10:
		var heading := Vector2i(3, 1) if frame < 4 else Vector2i(4, 0)
		rig.global_position += Vector2(0.6, -0.91)
		var walk: Transform2D = step.draw(rig.global_position, heading, scale_px, Vector2.ZERO)
		var mark: Vector4 = step.book.ink(heading, step.row)
		var actual: Transform2D = StreetWalkerHit.shield_pose(rig, scale_px)
		assert_almost_eq(actual * Vector2(mark.x, mark.y), step.shoe, Vector2.ONE * 0.001)
		assert_almost_eq(actual.get_rotation(), old.get_rotation(), 0.001)
		assert_eq(contact.placed, actual)
		assert_eq(step.placed, walk, "the previous reaction never feeds the next placement")


func test_fresh_profile_stands_under_the_shoulders_before_the_first_turn() -> void:
	# Facing right then up-right four frames after a fresh attachment.
	# Starting the long stance at its full reach moved a boot by 15 px.
	var scale_px: Vector2 = Vector2.ONE * 0.305882
	for mirror: int in 2:
		var step: FoeSupport = _cast("p70/" + CastLancerAnchors.EIGHT)
		var heading := Vector2i(2, mirror)
		var pose: Transform2D = step.draw(Vector2.ZERO, heading, scale_px, Vector2.ZERO)
		var shoe: Vector2 = step.shoe
		assert_eq(step.row, 0)
		assert_almost_eq(pose.y.x, 0.0, 0.001)
		assert_lt(shoe.length(), 12.0)
		assert_eq(step.draw(Vector2.ZERO, heading, scale_px, Vector2.ZERO), pose)
		heading.x = 3
		pose = step.draw(Vector2.ZERO, heading, scale_px, Vector2.ZERO)
		assert_lt(step.shoe.distance_to(shoe), 11.1)
		assert_gt(pose.determinant(), 0.0)


func test_full_speed_profile_strafe_has_room_to_land_across_the_body() -> void:
	# Facing right while stepping up the screen. The front and rear drawings of the
	# long steps put the two ends of the same stance more than 32 pixels apart.
	var up: Vector2 = Vector2.UP * SimConst.PX_PER_M / SimClock.TICK_RATE
	var face := Vector2i(2, 0)
	_hold(_cast("p55/" + CastThugAnchors.EIGHT), face, up * 2.4, 0.473333)
	_hold(_cast("p55/" + CastGunnerAnchors.EIGHT), face, up * 2.2, 0.366667)
	_hold(_cast("p55/" + CastSwatAnchors.EIGHT), face, up * 3.4, 0.381325)


func test_same_painted_leg_reversing_in_place_does_not_take_a_second_step() -> void:
	var scale_px: Vector2 = Vector2.ONE * (64.0 / NewFoeCard.STAND_PX)
	var data := FoeSupportProfile.pair(&"pouncer")
	var seen: int = 0
	for col: int in 5:
		for mirror: int in 2:
			var step := FoeSupport.new(data)
			var face := Vector2i(col, mirror)
			var at := Vector2.ZERO
			for i: int in 6:
				at += Vector2(-2.6528, -6.9795)
				var pose: Transform2D = step.draw(at, face, scale_px, Vector2.ZERO)
				assert_gt(pose.determinant(), 0.0)
			var prior: Vector2 = step.shoe
			var row: int = step.row
			at += Vector2(-1.4426, 1.198)
			var landing: Transform2D = step.draw(at, face, scale_px, Vector2.ZERO)
			assert_gt(landing.determinant(), 0.0)
			if row != 0 and step.row == row:
				seen += 1
				assert_lt(step.shoe.distance_to(prior), 2.0)
	assert_gt(seen, 0)


func _hold(step: FoeSupport, heading: Vector2i, delta: Vector2, scale_px: float) -> void:
	var previous: Vector2
	var leg: int = -1
	var total: float = 0.0
	var seen: int = 0
	var marked: int = 0
	for tick: int in 96:
		var at: Vector2 = Vector2(400, 120) + tick * delta
		var xf: Transform2D = step.draw(at, heading, Vector2.ONE * scale_px, Vector2.ZERO)
		var point: Vector4 = step.book.ink(heading, step.row)
		var toe: Vector2 = xf * Vector2(point.x, point.y)
		var side: int = step.row >> 2
		if side != leg:
			if marked == 15:
				seen += 1
				assert_lt(total, 4.0, "%s column %d tick %d" % [step.book.strip, heading.x, tick])
			marked = 0
			total = 0.0
			leg = side
		var phase: int = step.row % 4
		if step.book.grounded(heading.x, step.row):
			if marked & 7:
				total += toe.distance_to(previous)
			previous = toe
		marked |= 1 << phase
	assert_gt(seen, 2, "observed multiple complete steps on the same trajectory")
