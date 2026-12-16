extends GutTest


func test_reference_and_example_have_distinct_rigs_and_routes() -> void:
	var book: Dictionary[StringName, DuelScore3D] = DuelScore3D.catalog()
	assert_eq(book[&"servo"].style, &"express")
	assert_ne(book[&"kiln"].rig, book[&"servo"].rig)
	assert_false(book[&"kiln"].moves.has(&"drop"))
	for score: DuelScore3D in book.values():
		assert_has(DuelCatalog3D.RIGS, score.rig)
		assert_has(DuelCatalog3D.STYLES, score.style)
		for key: StringName in score.phase_one + score.phase_two:
			assert_has(score.moves, key)
		for label: StringName in [&"BOSS", &"START", &"TITLE", &"DETAIL", &"WIN"]:
			var key: StringName = score.label(label)
			assert_ne(tr(key), String(key))


func test_failed_read_exposes_no_partial_catalog() -> void:
	for fault: String in ["duplicate", "missing", "empty", "mistyped", "timing"]:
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
			"timing":
				one["tell_reduction"] = 60
		var errors: Array[String] = []
		assert_true(DuelScore3D.parse(t, errors).is_empty(), fault)
		assert_false(errors.is_empty(), fault)


func test_reference_pilot_is_unchanged_and_example_can_win() -> void:
	for id: StringName in [&"servo", &"kiln"]:
		var d: DuelState3D = DuelState3D.new(id)
		d.approach = d.ARRIVAL
		var steps: int = 0
		while not d.ended() and steps < 10800:
			DuelPilot3D.step(d)
			steps += 1
		assert_eq(d.hull, 0)
		assert_eq(d.phase, 2)
		assert_true(d.caught)
		if id == &"servo":
			assert_eq(steps, 2465)
			assert_eq(d.returns, 6)
		else:
			assert_eq(d.returns, 1)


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
