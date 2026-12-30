extends GutTest
## n45 walk-collar (`--walk-collar-n45`): one steel collar on the bare stand, walk and run.

const ARTS: Array[String] = ["p70", "p55"]


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _flags(on: String, stand: String = "on") -> void:
	LaunchArgs.parse(PackedStringArray(["--stand-n44=" + stand, "--walk-collar-n45=" + on]))


## The strips he is drawn from when bare: standing, walking, running.
func _bare(art: String) -> Array[String]:
	var dir: String = RivetStrips.DIR + art + "/"
	return [RivetStand.base(art), dir + RivetWalk.STRIP, dir + RivetWalk.RUN]


func test_all_three_bare_sheets_change_together_at_both_pitches() -> void:
	_flags("on")
	for art: String in ARTS:
		for path: String in _bare(art):
			var drawn: String = RivetStand.sheet(path)
			assert_string_ends_with(drawn, "_plate.png")
			assert_true(ResourceLoader.exists(drawn), drawn)


func test_a_twin_has_the_cells_of_its_sheet() -> void:
	_flags("on")
	for art: String in ARTS:
		for path: String in _bare(art):
			var was: Texture2D = load(path)
			var now: Texture2D = load(RivetStand.sheet(path))
			assert_eq(now.get_size(), was.get_size(), path)


func test_off_draws_the_shipped_sheets() -> void:
	_flags("off")
	for art: String in ARTS:
		for path: String in _bare(art):
			assert_false(RivetStand.sheet(path).ends_with("_plate.png"), path)
	_flags("on", "off")
	for art: String in ARTS:
		for path: String in _bare(art):
			assert_eq(RivetStand.sheet(path), path, "the twins are made from the n44 sheets")


func test_an_armed_sheet_has_no_twin() -> void:
	_flags("on")
	var pistol: String = RivetStrips.DIR + "p70/rivet_run8_eq_pistol.png"
	assert_eq(RivetStand.sheet(pistol), pistol)


## Only the texture is another: the card keeps the strip's own path, which every table is keyed by.
func test_the_card_keeps_its_strip() -> void:
	_flags("on")
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	var run: String = RivetStrips.DIR + "p70/" + RivetWalk.RUN
	RivetFrames.set_strip(card, run)
	assert_eq(str(card.get_meta(RivetFrames.ON)), run)
	assert_string_ends_with(card.texture.resource_path, "_plate.png")
	assert_eq(card.vframes, RivetWalk.ROWS)


func test_the_twins_are_loaded_before_he_needs_them() -> void:
	_flags("on")
	for art: String in ARTS:
		var warm: PackedStringArray = RivetStripWarm.paths(art, [])
		for path: String in _bare(art):
			assert_has(Array(warm), RivetStand.sheet(path))


## A strike on the run is graded by its own strip, not by the twin's file (RivetHalves).
func test_the_claw_changes_too_and_keeps_its_tables() -> void:
	_flags("on")
	for art: String in ARTS:
		assert_eq(RivetCollar.claws(art).size(), 2, art)
		for file: String in [RivetStrike.STRIP, RivetBlow.FILE]:
			var path: String = RivetStrips.DIR + art + "/" + file
			var drawn: String = RivetStand.sheet(path)
			assert_string_ends_with(drawn, "_plate.png")
			assert_eq((load(drawn) as Texture2D).get_size(), (load(path) as Texture2D).get_size())
			assert_eq(RivetCollar.strip(drawn), path)
			assert_true(RivetLevel.knows(RivetCollar.strip(drawn)), path)
			assert_has(Array(RivetStripWarm.paths(art, [])), drawn)


func test_the_plasma_cut_keeps_the_collar_of_its_armed_sheets() -> void:
	_flags("on")
	var rig: CutRig = add_child_autofree(CutRig.new())
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	var path: String = RivetStrips.DIR + "p70/" + RivetStrike.STRIP
	RivetCollar.put(rig, card, path)
	assert_string_ends_with(card.texture.resource_path, "_plate.png", "a bare claw")
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, "plasma_sword")
	RivetCollar.put(rig, card, path)
	assert_eq(card.texture.resource_path, path)


## BC7 works in blocks of four: a sheet of another size is stretched on import, its cells too.
func test_a_twin_is_stretched_no_other_way_than_its_sheet() -> void:
	for own: String in RivetCollar.TWINS:
		var was: Image = (load(RivetStrips.DIR + own) as Texture2D).get_image()
		var now: Image = (load(RivetStrips.DIR + RivetCollar.TWINS[own]) as Texture2D).get_image()
		assert_eq(now.get_size(), was.get_size(), own)
