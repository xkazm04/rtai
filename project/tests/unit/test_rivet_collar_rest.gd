extends GutTest
## n45 collar-rest (`--collar-rest-n45`): the steel collar on guard, hits, roll, hold, knock-down.


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _flags(rest: String, walk: String = "on") -> void:
	var args: Array[String] = ["--stand-n44=on", "--walk-collar-n45=" + walk]
	args.append("--collar-rest-n45=" + rest)
	LaunchArgs.parse(PackedStringArray(args))


func _path(own: String) -> String:
	return RivetStrips.DIR + own


func test_every_sheet_changes_and_keeps_its_size() -> void:
	_flags("on")
	for own: String in RivetCollar.REST:
		var drawn: String = RivetStand.sheet(_path(own))
		assert_eq(drawn, _path(RivetCollar.REST[own]))
		assert_eq(RivetCollar.strip(drawn), _path(own))
		var was: Image = (load(_path(own)) as Texture2D).get_image()
		var now: Image = (load(drawn) as Texture2D).get_image()
		assert_eq(now.get_size(), was.get_size(), own)


func test_off_or_alone_it_does_nothing() -> void:
	for flags: Array in [["off", "on"], ["on", "off"]]:
		_flags(str(flags[0]), str(flags[1]))
		for own: String in RivetCollar.REST:
			assert_eq(RivetStand.sheet(_path(own)), _path(own))


func test_the_first_guard_does_not_wait_for_its_sheet() -> void:
	_flags("on")
	var warm: Array = Array(RivetStripWarm.paths("p70", []))
	for own: String in RivetCollar.REST:
		if own.begins_with("p70"):
			assert_has(warm, _path(RivetCollar.REST[own]))


func _card(first: String) -> Sprite2D:
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	RivetFrames.set_strip(card, _path(first))
	return card


func test_the_roll_is_steel_from_the_run_and_shipped_from_a_gun() -> void:
	_flags("on")
	var rig: CutRig = add_child_autofree(CutRig.new())
	var from: Dictionary[String, bool] = {
		"p70/rivet_run8.png": true, "p70/rivet_run8_eq_pistol.png": false
	}
	for first: String in from:
		var card: Sprite2D = _card(first)
		for own: String in ["p70/rivet_roll.png", "p70/rivet_roll.png", "p70/rivet_knock.png"]:
			RivetCollar.put(rig, card, _path(own))
			var steel: bool = card.texture.resource_path.ends_with("_plate.png")
			assert_eq(steel, from[first], "%s after %s" % [own, first])


## The halves and the levels ask for the guard's shipped sheet by the texture's path.
func test_the_guard_wears_it_only_after_the_step() -> void:
	_flags("on")
	var card: Sprite2D = _card("p70/rivet_run8.png")
	for phase: PlayerGuardPose.Phase in [PlayerGuardPose.Phase.HELD, PlayerGuardPose.Phase.HIT]:
		for again: int in 2:
			PlayerGuardPose.apply(card, "p70", phase, 2)
			var pose: Sprite2D = card.get_node(PlayerGuardPose.CHILD) as Sprite2D
			assert_false(pose.texture.resource_path.ends_with("_plate.png"))
			RivetCollar.dress(card)
			assert_string_ends_with(pose.texture.resource_path, "_plate.png")


func test_a_guard_behind_a_gun_keeps_its_collar() -> void:
	_flags("on")
	var card: Sprite2D = _card("p70/rivet_eq_pistol.png")
	PlayerGuardPose.apply(card, "p70", PlayerGuardPose.Phase.HELD, 2)
	RivetCollar.dress(card)
	var pose: Sprite2D = card.get_node(PlayerGuardPose.CHILD) as Sprite2D
	assert_string_ends_with(pose.texture.resource_path, "/rivet_guard.png")
