extends GutTest


func test_register_reads_rendered_cells_and_counts_only_the_changed_ink() -> void:
	var plate: TellStillPlate = TellStillPlate.new()
	var a: Image = Image.create(384, 384, false, Image.FORMAT_RGBA8)
	a.fill(CastPlate.PAPER)
	a.fill_rect(Rect2i(1, 1, 170, 170), Ink.INK)
	var b: Image = a.duplicate()
	b.fill_rect(Rect2i(40, 40, 20, 15), Ink.VERMILION)
	var c: Image = a.duplicate()
	c.fill_rect(Rect2i(70, 50, 15, 10), Ink.CREAM)
	var frames: Dictionary = {
		"idle": {32: a, 64: a, "cell": "ready"},
		"mid": {32: b, 64: b, "cell": "aim"},
		"strike": {32: c, 64: c, "cell": "fire"},
	}
	plate.rows["patrol_pistol"] = {"archetype": "patrol_cop"}
	plate.shots["patrol_pistol"] = frames
	var folder: String = ProjectSettings.globalize_path(TestTmp.dir("tell_stills"))
	assert_true(plate.write(folder, 55, "", [["patrol_pistol"]]))
	var raw: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(folder.path_join("tells.json"))
	)
	var pitch: float = raw.pitch
	var cells: Dictionary = raw.kinds.patrol_pistol.cells
	var diff: Dictionary = raw.kinds.patrol_pistol.diff
	assert_eq(str(raw.schema), "gtai.foe-tells/1")
	assert_eq(pitch, 55.0)
	assert_eq(cells, {"idle": "ready", "mid": "aim", "strike": "fire"})
	for key: String in ["idle_32_mid", "idle_32_strike", "idle_64_mid", "idle_64_strike"]:
		var pixels: float = diff[key].changed_px
		assert_eq(pixels, 300.0 if key.ends_with("mid") else 150.0)


func test_missing_exposure_is_identified_as_missing_ink() -> void:
	var plate: TellStillPlate = TellStillPlate.new()
	var empty: Dictionary = plate._diffs({})
	for key: String in ["idle_32_mid", "idle_32_strike", "idle_64_mid", "idle_64_strike"]:
		var pixels: int = empty[key].changed_px
		assert_eq(pixels, 0)
		assert_eq(str(empty[key].note), "missing shot")


func test_a_missing_strike_prevents_publishing_a_successful_register_row() -> void:
	var plate: TellStillPlate = TellStillPlate.new()
	plate.rows["warden"] = {"archetype": "appliance_warden"}
	plate.shots["warden"] = {}
	var folder: String = ProjectSettings.globalize_path(TestTmp.dir("tell_missing_strike"))
	assert_false(plate.write(folder, 55, "", [["warden"]]))
	assert_false(FileAccess.file_exists(folder.path_join("tells.json")))
