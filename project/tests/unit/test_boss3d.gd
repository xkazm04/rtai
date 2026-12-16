extends GutTest


func test_reference_and_example_have_distinct_rigs_and_routes() -> void:
	var book: Dictionary[StringName, DuelScore3D] = DuelScore3D.catalog()
	assert_eq(book[&"servo"].style, &"express")
	assert_ne(book[&"kiln"].rig, book[&"servo"].rig)
	for id: StringName in book[&"servo"].moves:
		assert_false(book[&"kiln"].moves.has(id))
	for score: DuelScore3D in book.values():
		assert_has(DuelCatalog3D.RIGS, score.rig)
		assert_has(DuelCatalog3D.STYLES, score.style)
		for key: StringName in score.phase_one + score.phase_two:
			assert_has(score.moves, key)
		for label: StringName in [&"BOSS", &"START", &"TITLE", &"DETAIL", &"WIN"]:
			var key: StringName = score.label(label)
			assert_ne(tr(key), String(key))


func test_failed_read_exposes_no_partial_catalog() -> void:
	for fault: String in [
		"duplicate", "missing", "empty", "mistyped", "timing", "rig", "duplicate_choice"
	]:
		var t: DataTable = DataTable.open(DuelScore3D.TABLE, DuelScore3D.SCHEMA)
		var rows: Array = t.array(t.raw, "bosses")
		var one: Dictionary = rows[0]
		match fault:
			"duplicate":
				rows.append(one)
			"missing":
				one["phase_two"] = ["unknown"]
			"empty":
				one["phase_one"] = []
			"mistyped":
				one["steps"] = [true]
			"duplicate_choice":
				one["phase_two"] = ["sort", "sort"]
			"rig":
				one["rig"] = "kiln"
			"timing":
				one["tell_reduction"] = 60
		var errors: Array[String] = []
		assert_true(DuelScore3D.parse(t, errors).is_empty(), fault)
		assert_false(errors.is_empty(), fault)


func test_pilot_reaches_both_phases_and_every_signature() -> void:
	for id: StringName in [&"servo", &"kiln"]:
		var d: DuelState3D = DuelState3D.new(id)
		d.approach = d.ARRIVAL
		var steps: int = 0
		var seen: Dictionary[StringName, bool] = {}
		var prior: StringName
		while not d.ended() and steps < 10800:
			DuelPilot3D.step(d)
			steps += 1
			if &"tell" in d.cues:
				assert_ne(d.move.id, prior)
				prior = d.move.id
			if &"impact" in d.cues and d.tick >= d.INTRO:
				seen[d.move.id] = true
		assert_eq(seen.size(), d.score.moves.size())
		assert_eq(d.hp, d.score.player_hp)
		assert_eq(d.hull, 0)
		assert_eq(d.phase, 2)
		assert_true(d.caught)
		if id == &"servo":
			assert_eq(steps, 1988)
			assert_eq(d.returns, 4)
		else:
			assert_eq(steps, 1821)
			assert_eq(d.returns, 1)


func test_control_hint_knows_when_rivet_already_clears_contact() -> void:
	var d := DuelState3D.new(&"servo")
	d.move = d.score.moves[&"sweep"]
	d.air = d.AIR_TIME
	assert_true(DuelLegend3D.covered(d, 12))
	assert_false(DuelLegend3D.covered(d, 1))
	d.move = d.score.moves[&"drop"]
	assert_false(DuelLegend3D.covered(d, 12))
	d.parry = 13
	assert_true(DuelLegend3D.covered(d, 12))
	assert_false(DuelLegend3D.covered(d, 13))


func test_preview_mounts_swappable_art_with_the_correct_sockets() -> void:
	var previous: Viewport.MSAA = get_viewport().msaa_3d
	for id: StringName in [&"servo", &"kiln"]:
		for key: StringName in DuelCatalog3D.STYLES:
			var stage: DuelStage3D = DuelStage3D.new()
			stage.boss_id = id
			stage.art = key
			stage.preview = true
			add_child(stage)
			assert_eq(stage.hud.lettering != null, key == &"edition")
			assert_eq(stage.style.rig, stage.rig)
			assert_not_null(stage.rig.body)
			assert_eq(stage.rig.feet.size(), 2)
			assert_eq(stage.rig.rotors.is_empty(), id == &"kiln")
			assert_null(stage.audio)
			stage.free()
			assert_eq(get_viewport().msaa_3d, previous)


func _check_tool(d: DuelState3D, rig: DuelRig3D, elapsed: int) -> void:
	for i: int in 2:
		var expected: Vector2
		if d.move.id == &"sweep":
			if (2 * i - 1) != d.pattern.side:
				continue
			expected = d.pattern.sweep_at(elapsed)
		else:
			expected = d.pattern.clamp_at(i, elapsed)
		var center: Vector3 = rig.impacts[i].global_position
		assert_lt(Vector2(center.x, center.z).distance_to(expected), .001)


func test_pose_centres_track_active_contacts_on_both_sides() -> void:
	for boss: StringName in [&"servo", &"kiln"]:
		var d := DuelState3D.new(boss)
		d.move = d.score.moves[&"sweep" if boss == &"servo" else &"clamp"]
		d.duration = d.move.tell
		var rig: DuelRig3D = DuelCatalog3D.rig_for(d.score.rig)
		add_child(rig)
		rig.setup(DuelKit3D.new())
		d.tick = d.INTRO
		for side: float in [-1., 1.]:
			d.pattern.side = side
			d.facing = Vector2.DOWN.rotated(1.47 * side)
			d.pattern.aim(d.boss, d.facing, d.player, d.score.radius)
			for elapsed: int in range(-d.duration, DuelThreat3D.last(d.move.id) + 1):
				d.tick += 1
				d.left = -elapsed
				rig.animate(d)
				if elapsed >= 0:
					_check_tool(d, rig, elapsed)
		rig.free()


func test_rim_preserves_both_parcel_gaps_and_covers_the_target() -> void:
	var p := DuelPattern3D.new()
	for column: bool in [true, false]:
		p.column = column
		for i: int in 24:
			var dir: Vector2 = Vector2.RIGHT.rotated(TAU * i / 24.)
			p.aim(Vector2.ZERO, dir, Vector2.RIGHT * 12., 12.)
			for mark: Vector2 in p.marks:
				assert_lte(mark.length(), 12.001)
			for j: int in 2:
				assert_almost_eq(p.marks[j].distance_to(p.marks[j + 1]), p.PITCH, .001)
			var nearest: float = INF
			for mark: Vector2 in p.marks:
				nearest = minf(nearest, mark.distance_to(Vector2.RIGHT * 12.))
			assert_lt(nearest, 2.)


func test_training_controls_are_independent_and_default_to_off() -> void:
	var d := DuelState3D.new(&"servo")
	d.tick = d.INTRO
	var panel := DuelPause3D.new()
	panel.state = d
	panel.settings = SettingsStore.open("", "")
	add_child(panel)
	var mark := DuelWarning3D.new()
	mark.project(d)
	assert_false(mark.visible)
	assert_false(panel.settings.b(&"hud_boss_areas"))
	assert_false(panel.settings.b(&"hud_boss_timing"))
	panel._toggle(true)
	mark.project(d)
	assert_true(mark.visible)
	assert_true(panel.settings.b(&"hud_boss_areas"))
	assert_false(d.show_timing)
	panel._toggle(false)
	panel._toggle(true)
	mark.project(d)
	assert_false(mark.visible)
	assert_true(d.show_timing)
	assert_true(panel.settings.b(&"hud_boss_timing"))
	assert_not_null(d.move)
	assert_eq(d.eta(), d.left)
	panel.free()
	mark.free()
