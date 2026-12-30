extends GutTest
## n45 armed-body (`--armed-body-n45`): Rivet with a gun stands and fires on the bare Rivet's body.

const CAMERAS: PackedStringArray = ["p70", "p55"]


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _flags(body: String, stand: String = "on") -> void:
	LaunchArgs.parse(PackedStringArray(["--stand-n44=" + stand, "--armed-body-n45=" + body]))


## Every strip of the guns that changed, with its lifted rows.
func _strips() -> Dictionary[String, float]:
	var out: Dictionary[String, float] = {}
	for art: String in CAMERAS:
		for gun: String in RivetArmedBody.GUNS:
			for end: String in RivetArmedBody.ENDS:
				var own: String = "%s/rivet_eq_%s%s.png" % [art, gun, end]
				var lifted: String = own.replace("_noflash", "")
				out[RivetStrips.DIR + own] = RivetArmedBody.RISE.get(lifted, 0.0)
	return out


func _high(path: String) -> int:
	return (load(path) as Texture2D).get_height()


func test_every_strip_of_a_gun_changes_and_keeps_its_cells() -> void:
	_flags("on")
	var strips: Dictionary[String, float] = _strips()
	assert_eq(strips.size(), 30)
	for own: String in strips:
		var body: String = RivetStand.sheet(own)
		assert_string_ends_with(body, "_body.png")
		assert_true(RivetStrips.has_file(body), body)
		assert_eq(RivetArmedBody.strip(body), own)
		var was: int = (load(own) as Texture2D).get_width()
		assert_eq((load(body) as Texture2D).get_width(), was, own)
		assert_almost_eq(_high(body) - _high(own), int(strips[own]), 3, own)


func test_off_or_without_the_bare_stand_nothing_changes() -> void:
	for flags: Array in [["off", "on"], ["on", "off"]]:
		_flags(str(flags[0]), str(flags[1]))
		for own: String in _strips():
			assert_eq(RivetStand.sheet(own), own)
			assert_eq(RivetArmedBody.stand(own), own)
			assert_eq(RivetArmedBody.muzzle(own, 5, Vector2(9.0, 9.0)), Vector2(9.0, 9.0))


func test_another_gun_keeps_its_strip() -> void:
	_flags("on")
	for gun: String in ["gatling", "hand_cannon", "pistol_reload", "plasma_rifle"]:
		var own: String = "%sp70/rivet_eq_%s.png" % [RivetStrips.DIR, gun]
		assert_eq(RivetStand.sheet(own), own)


## The muzzle, from the ground he stands on, is where the shipped strip has it.
func test_the_round_leaves_from_the_same_place() -> void:
	for own: String in _strips():
		if own.contains("_noflash"):
			continue
		for cell: int in 8:
			_flags("off")
			var was: Vector2 = RivetMuzzle.point(own, cell) * RivetRes.of(own)
			_flags("on")
			var now: Vector2 = RivetMuzzle.point(own, cell) * RivetRes.of(own)
			if was.x < 0.0:
				assert_lt(now.x, 0.0)
				continue
			if RivetArmedBody.TIPS.has("%s:%d" % [own.trim_prefix(RivetStrips.DIR), cell]):
				continue
			var body: String = RivetStand.sheet(own)
			assert_almost_eq(now.x, was.x, 0.01)
			assert_almost_eq(_high(body) - now.y, _high(own) - was.y, 3.0, "%s %d" % [own, cell])


## Gloria's own tips: metal under the point, none a few texels on along the barrel.
func test_glorias_round_leaves_from_her_tip() -> void:
	_flags("on")
	var ways: Dictionary[String, Vector2] = {
		"_diag.png:0": Vector2(0.8, 0.6), ".png:4": Vector2(1.0, -0.3), ".png:5": Vector2.RIGHT
	}
	for end: String in ways:
		var own: String = RivetStrips.DIR + "p70/rivet_eq_gloria" + end.get_slice(":", 0)
		var cell: int = end.get_slice(":", 1).to_int()
		var at: Vector2 = RivetMuzzle.point(own, cell) * RivetRes.of(own)
		var calm: String = RivetStand.sheet(own.replace(".png", "_noflash.png"))
		var image: Image = (load(calm) as Texture2D).get_image()
		if image.is_compressed():
			assert_eq(image.decompress(), OK)
		var cells: int = 4 if end.begins_with("_diag") else 8
		at.x += cell * image.get_width() / float(cells)
		assert_gt(image.get_pixelv(at - ways[end] * 8.0).a, 0.5, end)
		assert_lt(image.get_pixelv(at + ways[end] * 8.0).a, 0.5, end)


func test_he_has_the_bare_stands_metal_and_size() -> void:
	_flags("on")
	for art: String in CAMERAS:
		var bare: String = RivetStand.base(art)
		for gun: String in RivetArmedBody.GUNS:
			var own: String = "%s%s/rivet_eq_%s.png" % [RivetStrips.DIR, art, gun]
			for face: int in 5:
				assert_eq(RivetLevel.gain(own, face), RivetLevel.gain(bare, face), own)
			assert_eq(RivetArmedBody.stand(own), bare)


func test_the_first_shot_does_not_wait_for_its_sheet() -> void:
	_flags("on")
	var warm: Array = Array(RivetStripWarm.paths("p70", [&"pistol"]))
	for end: String in RivetArmedBody.ENDS:
		assert_has(warm, "%sp70/stand/rivet_eq_pistol%s_body.png" % [RivetStrips.DIR, end])
	assert_does_not_have(warm, "%sp70/rivet_eq_pistol.png" % RivetStrips.DIR)


## The sheets still show the steel hoop the owner refused: the night does not turn them on.
func test_the_night_leaves_it_off_until_its_sheets_are_made_again() -> void:
	LaunchArgs.parse(PackedStringArray(["--n45=on"]))
	assert_false(RivetArmedBody.on())
