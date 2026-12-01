extends GutTest
## The riot, SWAT and lancer eight-drawing walks: wiring, scale and registration tables.


func test_riot_eight_is_the_cop_rig_walk_and_the_four_stays_one_value() -> void:
	var rig: CutRig = autofree(CutRig.new())
	var four: String = StreetWalkerCards.DIR + "p70/" + CastRiotAnchors.FOUR
	var eight: String = StreetCopWalk.patrol_path(rig, four)
	assert_eq(eight.get_file(), CastRiotAnchors.WALK)
	assert_eq(StreetCopWalk.patrol_path(rig, eight), eight)
	assert_eq(CastRiotAnchors.WALK, CastRiotAnchors.EIGHT)
	assert_eq(StreetCopWalk.rows_of("p70/" + CastRiotAnchors.EIGHT), 8)
	assert_eq(StreetCopWalk.rows_of("p70/" + CastRiotAnchors.FOUR), 4)
	assert_true(CastCards.anchored("p55/" + CastRiotAnchors.EIGHT))
	assert_eq(CastCardKinds.four_of(CastRiotAnchors.EIGHT), CastRiotAnchors.FOUR)


func test_riot_eight_keeps_the_shipped_screen_size() -> void:
	for pitch: String in ["p70", "p55"]:
		var four: float = StreetCopWalk.fill_of(pitch + "/" + CastRiotAnchors.FOUR)
		var eight: float = StreetCopWalk.fill_of(pitch + "/" + CastRiotAnchors.EIGHT)
		assert_almost_eq(eight, four * StreetCopWalk.CELL_RATIO, 0.0001)


func test_riot_marks_cover_five_facings_of_eight_drawings() -> void:
	assert_eq(CastRiotAnchors.WALK70.size(), 40)
	assert_eq(CastRiotAnchors.WALK55.size(), 40)
	var pose: StreetPatrolPose = StreetPatrolPose.new()
	var step: float = pose.configure("p70/" + CastRiotAnchors.EIGHT, 8, false)
	assert_eq(step, CastRiotAnchors.WALK_STEP_M)
	assert_between(step, 0.15, 0.30)
	assert_eq(pose.marks.size(), 40)


func test_planted_contact_cycles_all_eight_drawings_at_the_step() -> void:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure("p70/" + CastRiotAnchors.EIGHT)
	assert_eq(contact.drawings, 8)
	assert_eq(contact.step_m, CastRiotAnchors.WALK_STEP_M)
	var seen: Dictionary[int, bool] = {}
	var at: Vector2 = Vector2.ZERO
	for tick: int in 200:
		at += Vector2.RIGHT * 2.8 * 32.0 * SimClock.TICK_DT
		@warning_ignore("return_value_discarded")
		contact.place(at, Vector2i(2, 0), Vector2(0.27, 0.25), 32.0)
		seen[posmod(contact.cell, 8)] = true
	assert_eq(seen.size(), 8)


func test_swat_swaps_to_the_eight_run_above_the_patrol_run_speed() -> void:
	var rig: CutRig = autofree(CutRig.new())
	var four: String = StreetWalkerCards.DIR + "p70/" + CastSwatAnchors.FOUR
	assert_eq(StreetCopWalk.patrol_path(rig, four).get_file(), CastSwatAnchors.WALK)
	rig.speed_now = 6.0 * SimConst.PX_PER_M
	assert_eq(StreetCopWalk.patrol_path(rig, four).get_file(), CastSwatAnchors.RUN_EIGHT)
	assert_eq(StreetCopWalk.rows_of("p55/" + CastSwatAnchors.RUN_EIGHT), 8)
	assert_true(CastCardKinds.running(CastSwatAnchors.RUN_EIGHT, StreetCopWalk.RUN))
	assert_eq(CastSwatAnchors.RUN70.size(), 40)
	assert_eq(CastSwatAnchors.WALK55.size(), 40)


func test_lancer_card_walks_the_eight_and_keeps_the_four_selectable() -> void:
	var cards: CastCards = CastCards.shipped()
	for pitch: String in ["p70", "p55"]:
		var sheets: CastCards.Sheets = cards.lookup(&"rocket_trooper", pitch)
		assert_eq(sheets.walk.get_file(), CastLancerAnchors.WALK)
		assert_true(CastCards.anchored(sheets.walk))
	assert_eq(CastCardKinds.four_of(CastLancerAnchors.EIGHT), CastLancerAnchors.FOUR)
	assert_between(CastLancerAnchors.WALK_STEP_M, 0.15, 0.30)


## n31-10: walking sideways the upper body holds its line (the toe-off drawings used to drop the
## whole cop 5-8 px at 32 px/m, the cap dip seen in play). The torso mark stands for the head:
## its cell height is fixed and the drawn head top sits within 2 cell px of steady on these sheets.
func test_side_walk_torso_holds_its_line_within_four_screen_pixels() -> void:
	for strip: String in [StreetCopWalk.EIGHT, CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]:
		var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
		contact.configure("p70".path_join(strip))
		contact.travel = Vector2.LEFT
		var face: Vector2i = RigHeadCard.frame_of(PI)
		var texel: Vector2 = Vector2(0.3173, 0.3173)
		var stance: float = contact.step_m * 32.0 * (contact.drawings >> 1)
		var low: float = INF
		var high: float = -INF
		var at: Vector2 = Vector2.ZERO
		while -at.x < stance * 6.0:
			var xf: Transform2D = contact.place(at, face, texel, 32.0)
			var ink: Vector4 = contact.registered.marks[face.x * 8 + posmod(contact.cell, 8)]
			if -at.x > stance * 2.0:
				low = minf(low, (xf * Vector2(ink.z, ink.w)).y)
				high = maxf(high, (xf * Vector2(ink.z, ink.w)).y)
			at += Vector2.LEFT * 3.2 * 32.0 * SimClock.TICK_DT
		assert_lte(high - low, 4.0, "%s torso travel %.2f px" % [strip, high - low])


## n31-13 GLIDE_NO_STEP: walking toward the camera (S, SE) the figure follows the sim point and
## keeps only its drawn bob (the foot lock held each stance, then jumped: 10-36 px).
func test_toward_walk_torso_follows_the_ground_point_within_four_screen_pixels() -> void:
	for strip: String in [StreetCopWalk.EIGHT, CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]:
		for direction: Vector2 in [Vector2.DOWN, Vector2(1, 1).normalized()]:
			var travel: float = _torso_travel("p70".path_join(strip), direction)
			assert_lte(travel, 4.0, "%s %s torso travel %.2f px" % [strip, direction, travel])


func _torso_travel(path: String, direction: Vector2) -> float:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(path)
	contact.travel = direction
	var face: Vector2i = RigHeadCard.frame_of(direction.angle())
	var texel: Vector2 = Vector2(0.3173, 0.3173)
	var stance: float = contact.step_m * 32.0 * (contact.drawings >> 1)
	var low: float = INF
	var high: float = -INF
	var at: Vector2 = Vector2.ZERO
	while at.length() < stance * 6.0:
		var xf: Transform2D = contact.place(at, face, texel, 32.0)
		var ink: Vector4 = contact.registered.marks[face.x * 8 + posmod(contact.cell, 8)]
		if at.length() > stance * 2.0:
			low = minf(low, (xf * Vector2(ink.z, ink.w)).y - at.y)
			high = maxf(high, (xf * Vector2(ink.z, ink.w)).y - at.y)
		at += direction * 3.2 * 32.0 * SimClock.TICK_DT
	return high - low


func test_diagonal_step_selects_only_the_redrawn_walks_and_facings() -> void:
	for flag: String in ["on", "off"]:
		LaunchArgs.parse(["--cop-step=" + flag])
		for art: String in ["p70", "p55"]:
			for file: String in [
				StreetCopWalk.EIGHT,
				CastRiotAnchors.EIGHT,
				CastSwatAnchors.EIGHT,
				StreetCopWalk.RUN,
				CastSwatAnchors.RUN_EIGHT,
				CastLancerAnchors.EIGHT
			]:
				var contact := StreetCopWalk.Contact.new()
				contact.configure(art.path_join(file))
				var redrawn: bool = (
					file in [StreetCopWalk.EIGHT, CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]
				)
				for col: int in 5:
					var held: bool = flag == "on" and redrawn and col in [1, 3]
					assert_eq(contact.registered.plants(col), held, "%s %s %d" % [flag, file, col])
					if held:
						assert_false(contact.registered.glides(col))
						assert_eq(contact.registered.share(col), 0.0)
	LaunchArgs.parse()


func test_each_redrawn_boot_holds_through_three_drawing_changes_then_releases() -> void:
	LaunchArgs.parse([])
	for art: String in ["p70", "p55"]:
		for file: String in [StreetCopWalk.EIGHT, CastRiotAnchors.EIGHT, CastSwatAnchors.EIGHT]:
			for col: int in [1, 3]:
				for flip: int in 2:
					_check_hold(art.path_join(file), Vector2i(col, flip))
	LaunchArgs.parse()


func _check_hold(path: String, face: Vector2i) -> void:
	var contact := StreetCopWalk.Contact.new()
	contact.configure(path)
	var dir := Vector2(-1 if face.y else 1, 1 if face.x == 1 else -1).normalized()
	# Off-pool and quest hosts acquire their heading after the first drawing.
	var anchor: Vector2
	var scale_px := Vector2(0.31, 0.34)
	for tick: int in 65:
		var step: float = (
			CopDiagonalStep.drawing_metres(contact.registered, face.x, contact.step_m) * 32.0
		)
		var distance: float = (tick * 0.25 + 0.001) * step if tick else 0.0
		var xf: Transform2D = contact.place(dir * distance, face, scale_px, 32.0)
		var ink: Vector4 = contact.registered.marks[face.x * 8 + contact.cell % 8]
		var dot: Vector2 = xf * Vector2(-ink.x if face.y else ink.x, ink.y)
		if tick % 16 == 0:
			if tick > 0:
				assert_gt((dot - anchor).dot(dir), 1.0, path)
			anchor = dot
		assert_almost_eq(dot, anchor, Vector2.ONE * 0.01, "%s %s %d" % [path, face, tick])


func test_each_diagonal_shoe_is_centred_on_its_own_stance() -> void:
	var pose := StreetPatrolPose.new()
	assert_gt(pose.configure("p70/" + CastRiotAnchors.EIGHT, 8, false), 0.0)
	var scale_px := Vector2(0.25, 0.33)
	var at := Vector2(8.0, -4.0)
	for col: int in [1, 3]:
		for flip: int in 2:
			var sign_x: float = -1.0 if flip else 1.0
			for r: int in 8:
				var base: int = col * 8 + r - r % 4
				var mid := Vector2.ZERO
				for j: int in 4:
					var mark: Vector4 = pose.marks[base + j]
					mid += Vector2(mark.x * sign_x, mark.y * 0.5) * 0.25
				var ink: Vector4 = pose.marks[col * 8 + r]
				var xf: Transform2D = pose.pose(at, r, Vector2i(col, flip), scale_px, 0.5)
				var boot: Vector2 = xf * Vector2(ink.x * sign_x, ink.y)
				assert_almost_eq(boot, at + mid * scale_px, Vector2.ONE * 0.001)
