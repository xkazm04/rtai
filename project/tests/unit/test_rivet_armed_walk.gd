extends GutTest
## n45 armed-walk (`--armed-body-n45`): Rivet with a gun walks, runs and reloads in his bare body.

const CAMERAS: PackedStringArray = ["p70", "p55"]


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _flags(body: String) -> void:
	var args: Array[String] = ["--stand-n44=on", "--walk-collar-n45=on", "--collar-rest-n45=on"]
	args.append("--armed-body-n45=" + body)
	LaunchArgs.parse(PackedStringArray(args))


## Every walk and run grid with the gun painted in that changed.
func _grids() -> PackedStringArray:
	var out: PackedStringArray = []
	for art: String in CAMERAS:
		for gun: String in RivetArmedBody.grids(art):
			for kind: String in [RivetWalk.ARMED, RivetWalk.ARMED_RUN]:
				@warning_ignore("return_value_discarded")
				out.append("%s%s/%s%s.png" % [RivetStrips.DIR, art, kind, gun])
	return out


func test_his_walk_and_run_with_a_gun_are_his_bare_stride() -> void:
	_flags("on")
	assert_eq(_grids().size(), 8)
	for own: String in _grids():
		var body: String = RivetStand.sheet(own)
		assert_string_ends_with(body, "_body.png")
		assert_eq(RivetCollar.strip(body), own)
		assert_eq(_size(body), _size(own), own)
		var fast: bool = RivetWalk.is_run(own)
		var bare: String = own.get_base_dir().path_join(RivetWalk.RUN if fast else RivetWalk.STRIP)
		assert_eq(RivetArmedBody.stand(own), bare)
		assert_gt(RivetHips.starts(bare, 0), 0.0)
		for row: int in RivetWalk.ROWS:
			var metal: Color = RivetLevel.gain(bare, row * 8)
			assert_eq(RivetLevel.gain(own, row * RivetWalk.cols_of(own)), metal, own)


## A gun drawn in the grid ends where its round leaves it.
func test_the_grids_keep_the_gun_under_its_muzzle() -> void:
	for own: String in _grids():
		var was: Image = _pixels(own)
		_flags("on")
		var now: Image = _pixels(RivetStand.sheet(own))
		var cols: int = RivetWalk.cols_of(own)
		var cell: Vector2 = Vector2(was.get_size()) / Vector2(cols, RivetWalk.ROWS)
		for frame: int in cols * RivetWalk.ROWS:
			var at: Vector2 = RivetArmedRun.point(own, frame)
			if at == RivetArmedRun.NONE:
				continue
			@warning_ignore("integer_division")
			var from: Vector2 = Vector2(frame % cols, frame / cols) * cell
			var near: Rect2i = Rect2i(Vector2i(from + at) - Vector2i(6, 6), Vector2i(12, 12))
			var had: int = _metal(was.get_region(near))
			assert_gt(_metal(now.get_region(near)), had * 0.7, "%s %d" % [own, frame])


## Reloading he keeps his cells, his size in one strip and the point his legs join at.
func test_he_changes_the_magazine_in_his_own_helmet() -> void:
	for art: String in CAMERAS:
		for gun: String in RivetArmedBody.RELOADS:
			for end: String in ["", "_left"]:
				var own: String = (
					RivetStrips.DIR + art + "/" + RivetReload.PREFIX + gun + end + ".png"
				)
				_flags("off")
				assert_eq(RivetStand.sheet(own), own)
				var was: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, own, 1)
				_flags("on")
				var body: String = RivetStand.sheet(own)
				assert_string_ends_with(body, "_body.png")
				assert_eq(_size(body), _size(own), own)
				var now: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, own, 1)
				assert_eq(now.at, was.at, own)
				assert_ne(now.points, was.points, own)
				assert_eq(RivetLevel.size(own, 0), RivetLevel.size(own, 2), own)


## From a gun's twin he goes into a guard with the steel collar he had; from a shipped strip not.
func test_the_guard_keeps_the_collar_he_came_with() -> void:
	_flags("on")
	var rig: CutRig = add_child_autofree(CutRig.new())
	var guard: String = RivetStrips.DIR + "p70/rivet_guard.png"
	for gun: String in ["pistol", "gatling"]:
		var card: Sprite2D = add_child_autofree(Sprite2D.new())
		RivetCollar.put(rig, card, "%sp70/rivet_eq_%s.png" % [RivetStrips.DIR, gun])
		RivetCollar.put(rig, card, guard)
		var steel: bool = card.texture.resource_path != guard
		assert_eq(steel, gun == "pistol", gun)


func _size(path: String) -> Vector2:
	return (load(path) as Texture2D).get_size()


func _pixels(path: String) -> Image:
	var out: Image = (load(path) as Texture2D).get_image()
	if out.is_compressed():
		assert_eq(out.decompress(), OK)
	return out


func _metal(of: Image) -> int:
	var out: int = 0
	for y: int in of.get_height():
		for x: int in of.get_width():
			out += int(of.get_pixel(x, y).a > 0.5)
	return out


func test_off_his_shipped_grids_and_reloads_are_drawn() -> void:
	_flags("off")
	for own: String in _grids():
		assert_eq(RivetStand.sheet(own), own)
		assert_eq(RivetArmedBody.stand(own), own)
