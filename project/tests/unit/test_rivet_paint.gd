extends GutTest
## n45 neck-stand (`--painted-neck-n45`): the stand with the stripes painted on his neck.

const ARTS: PackedStringArray = ["p70", "p55"]
const OLD_GUNS: PackedStringArray = [
	"assault_rifle",
	"chainsaw",
	"electro_baton",
	"flamethrower",
	"gatling",
	"hand_cannon",
	"katana",
	"plasma_rifle",
	"plasma_sword",
	"rocket_launcher",
]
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
	for file: String in ["rivet_walk_eq_pistol.png", "rivet_eq_pistol.png"]:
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


func _card(path: String, cols: int, rows: int, frame: int) -> Sprite2D:
	var card: Sprite2D = Sprite2D.new()
	autofree(card)
	if ResourceLoader.exists(path):  # painted since
		card.texture = load(path)
	else:
		card.texture = PlaceholderTexture2D.new()
		card.texture.resource_path = path
	card.hframes = cols
	card.vframes = rows
	card.frame = frame
	return card


## A painted walk that missed these tables would slide, and a painted guard lose tint and weapon.
func test_a_painted_sheet_keeps_the_numbers_of_its_own() -> void:
	_flags("on")
	for art: String in ARTS:
		var dir: String = RivetStrips.DIR + art
		var step: int = StrideMatch.PROFILE_ROW * 8 + 1
		var walk: Sprite2D = _card(dir + "/stand/rivet_walk8" + RivetPaint.END, 8, 8, step)
		var row: Vector4 = StrideMatch.STANCES[dir + "/rivet_walk8.png"]
		var cycle: float = StrideMatch.cycle_length(row.x, int(row.z), 8, 1.0)
		assert_eq(StrideMatch.profile_cycle(walk, 1.0, -1.0), cycle, art)
		var guard: Sprite2D = _card(dir + "/stand/rivet_guard" + RivetPaint.END, 5, 4, 7)
		assert_eq(RivetPaint.sheet_of(guard), dir + "/" + PlayerGuardPose.STRIP)
		assert_true(RivetLevel.knows(RivetPaint.sheet_of(guard)), art)
		assert_eq(RivetGuardProp.row_of(guard), &"mid")
		var beat: Sprite2D = _card(dir + "/stand/rivet_beat" + RivetPaint.END, 5, 4, 1)
		assert_eq(RivetGuardProp.row_of(beat), &"deflect")


## Whatever has been painted so far: its own sheet's size, and its own sheet is there.
func test_every_painted_sheet_has_its_own_beside_it() -> void:
	_flags("on")
	for art: String in ARTS:
		var dir: String = RivetStrips.DIR + art + "/stand"
		var found: int = 0
		for file: String in ResourceLoader.list_directory(dir):
			if not file.ends_with(RivetPaint.END):
				continue
			found += 1
			var painted: Texture2D = load(dir.path_join(file))
			var own: String = RivetPaint.strip(dir.path_join(file))
			assert_true(ResourceLoader.exists(own), own)
			assert_eq(painted.get_size(), (load(own) as Texture2D).get_size(), file)
			assert_eq(RivetPaint.twin(own), dir.path_join(file))
		assert_gt(found, 0, art)


## n45 neck-arms: the weapons still held by his older drawing (tools/art/rivet_paint_old.py). Only
## his neck changes: silhouette, gun, muzzle and feet are the shipped texels.
func test_an_old_armed_sheet_is_the_shipped_one_but_for_his_neck() -> void:
	for art: String in ARTS:
		for file: String in ["rivet_eq_assault_rifle", "rivet_eq_katana", "rivet_eq_plasma_rifle"]:
			var own: String = "%s%s/%s.png" % [RivetStrips.DIR, art, file]
			_flags("off")
			assert_eq(RivetStand.sheet(own), own)
			_flags("on")
			var drawn: String = RivetStand.sheet(own)
			assert_string_ends_with(drawn, "/stand/" + file + RivetPaint.END)
			assert_eq(RivetPaint.strip(drawn), own)
			var share: Vector2 = _changed(_image(own), _image(drawn))
			assert_between(share.x, 0.002, 0.12, "%s %s: texels of his neck" % [art, file])
			assert_eq(share.y, 0.0, "%s %s: his outline" % [art, file])


## Every weapon a fight hands out has all its sheets painted, so his neck never changes in mid step.
func test_no_sheet_of_a_painted_weapon_is_left_out() -> void:
	_flags("on")
	for art: String in ARTS:
		for file: String in ResourceLoader.list_directory(RivetStrips.DIR + art):
			for gun: String in OLD_GUNS:
				var his: bool = "_eq_" + gun in file or "reload_" + gun in file
				if his and file.ends_with(".png"):
					var own: String = RivetStrips.DIR + art + "/" + file
					assert_ne(RivetPaint.twin(own), own, own)


## Of the texels he has: the share that changed, and how many changed between air and body.
func _changed(was: Image, now: Image) -> Vector2:
	var body: int = 0
	var other: int = 0
	var edge: int = 0
	for y: int in was.get_height():
		for x: int in was.get_width():
			var a: Color = was.get_pixel(x, y)
			var b: Color = now.get_pixel(x, y)
			body += int(a.a > 0.5)
			other += int(a != b)
			edge += int((a.a > 0.5) != (b.a > 0.5))
	return Vector2(float(other) / body, edge)
