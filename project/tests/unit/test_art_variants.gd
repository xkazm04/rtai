extends GutTest
## 05 GA-10: a variant row takes over the shipped path for both load paths, keeps the shipped
## resource_path, and its guard refuses a sheet whose size, grid or soles moved.

const DIR: String = "res://tests/support/art_variants/"
const SHIPPED: String = DIR + "shipped.png"


func after_each() -> void:
	ArtVariants.restore()


func _row(variant: String, extra: Dictionary = {}) -> Dictionary:
	var row: Dictionary = {
		"id": "probe_kit", "default": "off", "grid": [2, 1], "files": {SHIPPED: DIR + variant}
	}
	row.merge(extra, true)
	return row


func _rows(variant: String, extra: Dictionary = {}) -> Array[Dictionary]:
	var rows: Array[Dictionary] = [_row(variant, extra)]
	return rows


func _centre(tex: Texture2D) -> Color:
	var img: Image = tex.get_image()
	if img.is_compressed():
		@warning_ignore("return_value_discarded")
		img.decompress()
	return img.get_pixel(4, 4)


func test_flags_and_defaults() -> void:
	var rows: Array[Dictionary] = _rows("variant_ok.png")
	assert_eq(ArtVariants.flag_of("plasma_blade"), "--art-plasma-blade")
	assert_false(ArtVariants.picks(rows, [])["probe_kit"], "default off")
	assert_true(ArtVariants.picks(rows, ["--art-probe-kit=on"])["probe_kit"])
	assert_true(ArtVariants.picks(rows, ["--art-probe-kit"])["probe_kit"], "bare flag is on")
	rows[0]["default"] = "on"
	assert_false(ArtVariants.picks(rows, ["--art-probe-kit=off"])["probe_kit"], "off is the before")
	assert_true(ArtVariants.picks(rows, ["--art-other=off"])["probe_kit"])


func test_off_keeps_the_shipped_pixels() -> void:
	var rows: Array[Dictionary] = _rows("variant_ok.png")
	assert_eq(ArtVariants.apply(rows, ArtVariants.picks(rows, [])).size(), 0)
	assert_eq(_centre(load(SHIPPED) as Texture2D), Color.WHITE)


func test_on_takes_over_both_load_paths_under_the_shipped_name() -> void:
	var rows: Array[Dictionary] = _rows("variant_ok.png")
	var refused: PackedStringArray = ArtVariants.apply(rows, {"probe_kit": true})
	assert_eq(refused.size(), 0, ", ".join(refused))
	var direct: Texture2D = load(SHIPPED)
	assert_eq(_centre(direct), Color.BLACK, "load() hands back the variant")
	assert_eq(direct.resource_path, SHIPPED, "every resource_path comparison still matches")
	assert_eq(ResourceLoader.load_threaded_request(SHIPPED), OK)
	var threaded: Texture2D = ResourceLoader.load_threaded_get(SHIPPED)
	assert_eq(_centre(threaded), Color.BLACK, "load_threaded_request hands back the variant")
	ArtVariants.restore()
	var own: Texture2D = load(SHIPPED)
	assert_eq(_centre(own), Color.WHITE, "restore gives the shipped pixels back")


func test_the_guard_refuses_a_moved_size_or_sole() -> void:
	var wide: PackedStringArray = ArtVariants.apply(_rows("variant_wide.png"), {"probe_kit": true})
	assert_eq(wide.size(), 1)
	assert_string_contains(wide[0], "width 20")
	var sole: PackedStringArray = ArtVariants.apply(_rows("variant_sole.png"), {"probe_kit": true})
	assert_eq(sole.size(), 1)
	assert_string_contains(sole[0], "sole row 1")
	var kept: Texture2D = load(SHIPPED)
	assert_eq(_centre(kept), Color.WHITE, "a refused variant leaves the shipped sheet")


func test_a_tall_pad_or_own_anchors_pass() -> void:
	var tall: Array[Dictionary] = _rows("variant_tall.png", {"tall_pad": 2})
	assert_eq(ArtVariants.apply(tall, {"probe_kit": true}).size(), 0, "2 rows over every cell")
	ArtVariants.restore()
	var unpadded: Array[Dictionary] = _rows("variant_tall.png")
	assert_eq(ArtVariants.apply(unpadded, {"probe_kit": true}).size(), 1, "taller without a pad")
	var own: Array[Dictionary] = _rows("variant_wide.png", {"anchors": true})
	assert_eq(ArtVariants.apply(own, {"probe_kit": true}).size(), 0, "a row with its own anchors")


func test_the_shipped_table_parses_and_names_real_files() -> void:
	var rows: Array[Dictionary] = ArtVariants.load_rows()
	for row: Dictionary in rows:
		var files: Dictionary = row["files"]
		for shipped: String in files:
			var variant: String = files[shipped]
			assert_true(ResourceLoader.exists(shipped), shipped)
			assert_true(ResourceLoader.exists(variant), variant)
			assert_eq(variant.get_file(), shipped.get_file(), "same file name")
	assert_eq(ArtVariants.apply(rows, ArtVariants.picks(rows, [])).size(), 0)


func test_a_missing_variant_file_is_refused() -> void:
	var refused: PackedStringArray = ArtVariants.apply(_rows("no_such.png"), {"probe_kit": true})
	assert_eq(refused.size(), 1)
	assert_string_contains(refused[0], "missing file")


func test_the_guard_reads_every_grid_row_and_defaults_to_one_cell() -> void:
	var lower: Array[Dictionary] = _rows("variant_sole.png", {"grid": [2, 2]})
	var refused: PackedStringArray = ArtVariants.apply(lower, {"probe_kit": true})
	assert_eq(refused.size(), 1, "the second grid row's soles moved")
	assert_string_contains(refused[0], "cell 0,1")
	var whole: Array[Dictionary] = _rows("variant_sole.png")
	assert_true(whole[0].erase("grid"))
	assert_eq(ArtVariants.apply(whole, {"probe_kit": true}).size(), 1, "no grid: one cell")


func test_every_shipped_row_passes_its_guard_when_on() -> void:
	var rows: Array[Dictionary] = ArtVariants.load_rows()
	for row: Dictionary in rows:
		var on: Dictionary[String, bool] = {row["id"]: true}
		var one: Array[Dictionary] = [row]
		var refused: PackedStringArray = ArtVariants.apply(one, on)
		assert_eq(refused.size(), 0, ", ".join(refused))
		ArtVariants.restore()
