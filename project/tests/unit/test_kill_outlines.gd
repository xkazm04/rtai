extends GutTest
## n40 impact: the settled body's outline comes from a baked table (no GPU read on the frame of a
## kill), the same polygon the read would trace, and the table is not stale.

const STITCH: String = "res://features/characters/art/view/p70/cop_patrol_smg_stitch.png"
const RERUN: String = "stale: re-bake with node tools/dev/run.mjs bake_kill_outlines --windowed"


func before_each() -> void:
	KillOutlines.reset()
	ImpactN40.mode = &"on"


func after_each() -> void:
	ImpactN40.mode = &""
	KillOutlines.reset()
	LaunchArgs.parse()


func test_a_polygon_survives_the_encoding() -> void:
	var poly: PackedVector2Array = [
		Vector2(0, 0), Vector2(737, 3), Vector2(12, 481), Vector2(-2, 5)
	]
	assert_eq(KillOutlines.decode(KillOutlines.encode(poly)), poly)


func test_the_flag_reads_the_umbrella_and_an_explicit_off_wins() -> void:
	ImpactN40.mode = &""
	LaunchArgs.parse(["--n40=on"])
	assert_true(ImpactN40.on())
	LaunchArgs.parse(["--n40=on", "--impact-n40=off"])
	assert_false(ImpactN40.on())
	LaunchArgs.parse([])
	assert_false(ImpactN40.on(), "off by default")


func test_flag_off_bakes_nothing() -> void:
	ImpactN40.mode = &"off"
	var tex: Texture2D = load(STITCH)
	assert_true(KillOutlines.baked(tex, Vector2i(5, 5), Vector2i(2, 4)).is_empty())


func test_a_texture_without_a_file_is_a_miss() -> void:
	var img: Image = Image.create(10, 4, false, Image.FORMAT_RGBA8)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	assert_true(KillOutlines.baked(tex, Vector2i(5, 1), Vector2i(0, 0)).is_empty())


func test_the_baked_outline_is_the_traced_one() -> void:
	var tex: Texture2D = load(STITCH)
	var image: Image = tex.get_image()
	if image.is_compressed():
		@warning_ignore("return_value_discarded")
		image.decompress()
	var grid: Vector2i = Vector2i(RigHeadCard.FRAMES, 5)
	@warning_ignore("integer_division")
	var cell: Vector2i = image.get_size() / grid
	for x: int in grid.x:
		var frame: Vector2i = Vector2i(x, grid.y - 1)
		var live: PackedVector2Array = KillOutlines.centred(
			KillOutlines.measure(image, grid, frame), cell
		)
		assert_eq(KillOutlines.baked(tex, grid, frame), live, "cell %s" % frame)


func test_the_showcase_takes_the_baked_outline() -> void:
	var tex: Texture2D = load(STITCH)
	var grid: Vector2i = Vector2i(RigHeadCard.FRAMES, 5)
	var on: PackedVector2Array = GroundDropShowcase._outline(tex, grid, Vector2i(1, 4))
	assert_eq(on, KillOutlines.baked(tex, grid, Vector2i(1, 4)))
	assert_gt(on.size(), 8, "a body, not the empty-cell point")


func test_every_census_cell_is_baked_from_the_current_file() -> void:
	var table: Dictionary = KillOutlines.table()
	var entries: Array[Dictionary] = KillOutlineCensus.entries()
	assert_gt(entries.size(), 100, "the census finds the kill strips")
	var stale: PackedStringArray = PackedStringArray()
	for entry: Dictionary in entries:
		var path: String = entry["path"]
		var strip: Dictionary = table.get(path, {})
		var cells: Dictionary = strip.get("cells", {})
		var grid: Vector2i = entry["grid"]
		for frame: Vector2i in entry["frames"]:
			if not cells.has(KillOutlines.cell_key(grid, frame)):
				@warning_ignore("return_value_discarded")
				stale.append("%s %s" % [path, KillOutlines.cell_key(grid, frame)])
		if str(strip.get("md5", "")) != FileAccess.get_md5(path):
			@warning_ignore("return_value_discarded")
			stale.append("%s md5" % path)
	assert_eq(stale, PackedStringArray(), RERUN)
	assert_eq(table.size(), _paths(entries), "no strip the census no longer names")


func _paths(entries: Array[Dictionary]) -> int:
	var seen: Dictionary[String, bool] = {}
	for entry: Dictionary in entries:
		seen[str(entry["path"])] = true
	return seen.size()


func test_warm_parses_the_table_only_with_the_pass_on() -> void:
	ImpactN40.mode = &"off"
	KillOutlines.warm()
	assert_false(KillOutlines._loaded, "off: nothing parsed")
	ImpactN40.mode = &"on"
	KillOutlines.warm()
	assert_true(KillOutlines._loaded)
	assert_gt(KillOutlines._strips.size(), 100)
