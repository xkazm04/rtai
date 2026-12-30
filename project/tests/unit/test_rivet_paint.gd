extends GutTest
## n45 neck-stand (`--painted-neck-n45`): the stand with the stripes painted on his neck.

const ARTS: PackedStringArray = ["p70", "p55"]
const NECK: Dictionary[String, Vector2i] = {"p70": Vector2i(66, 146), "p55": Vector2i(44, 108)}


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _flags(paint: String, stand: String = "on") -> void:
	LaunchArgs.parse(PackedStringArray(["--stand-n44=" + stand, "--painted-neck-n45=" + paint]))


func _image(path: String) -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(path))


func test_the_stand_is_drawn_from_its_painted_twin() -> void:
	_flags("on")
	for art: String in ARTS:
		var own: String = RivetStand.base(art)
		var drawn: String = RivetStand.sheet(own)
		assert_string_ends_with(drawn, "/stand/rivet_frames_paint.png")
		assert_eq(RivetPaint.strip(drawn), own)
		assert_eq((load(drawn) as Texture2D).get_size(), (load(own) as Texture2D).get_size())
		assert_has(RivetStripWarm.paths(art, []), drawn)


func test_off_or_without_the_bare_stand_nothing_changes() -> void:
	for flags: Array in [["off", "on"], ["on", "off"]]:
		_flags(str(flags[0]), str(flags[1]))
		for art: String in ARTS:
			var own: String = RivetStand.base(art)
			assert_eq(RivetStand.sheet(own), own)


func test_a_sheet_without_a_twin_is_drawn_as_it_is() -> void:
	_flags("on")
	for file: String in ["rivet_walk8.png", "rivet_eq_pistol.png"]:
		var own: String = RivetStrips.DIR + "p70/" + file
		assert_eq(RivetStand.sheet(own), own)
		assert_eq(RivetPaint.strip(own), own)


## Helmet, legs and the six old poses are the shipped texels: only the rows of NECK may differ.
func test_only_his_neck_is_painted_anew() -> void:
	for art: String in ARTS:
		var dir: String = RivetStrips.DIR + art + "/stand/"
		var was: Image = _image(dir + "rivet_frames.png")
		var now: Image = _image(dir + "rivet_frames_paint.png")
		@warning_ignore("integer_division")
		var cell: int = was.get_width() / RivetFrames.BASE_CELLS
		var old: Rect2i = Rect2i(cell * 8, 0, cell * 6, was.get_height())
		assert_eq(now.get_region(old).get_data(), was.get_region(old).get_data(), art)
		var under: int = was.get_height() - NECK[art].y
		for rows: Vector2i in [Vector2i(0, NECK[art].x), Vector2i(NECK[art].y, under)]:
			var part: Rect2i = Rect2i(0, rows.x, cell * 8, rows.y)
			assert_eq(now.get_region(part).get_data(), was.get_region(part).get_data(), art)
