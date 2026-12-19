extends GutTest
## n36 testmenu: the test menu's handoff (TestModeLaunch) and the menu's choices.

const Menu = preload("res://dev/test_menu/test_menu.gd")
const Street = preload("res://dev/gauntlet/gauntlet.gd")
const Yard = preload("res://dev/survival/survival.gd")
const RangeEntry = preload("res://dev/range/range.gd")


func after_each() -> void:
	TestModeLaunch.clear()


func test_choose_hands_the_scene_its_play_flags_and_seed() -> void:
	TestModeLaunch.choose(TestModeLaunch.SURVIVAL, 5)
	assert_eq(TestModeLaunch.scene, "res://dev/survival/survival.tscn")
	assert_eq(Array(TestModeLaunch.flags), ["--pick-view", "--controls=wheel", "--seed=5"])
	assert_true(TestModeLaunch.handed("res://dev/survival/survival.tscn"))
	assert_false(TestModeLaunch.handed("res://dev/gauntlet/gauntlet.tscn"))


func test_handoff_reads_under_the_command_line() -> void:
	TestModeLaunch.choose(TestModeLaunch.WAVES, 3)
	var args: ArenaArgs = TestModeLaunch.args_for(
		TestModeLaunch.WAVES, ["--seed=9", "--bot=expert"]
	)
	assert_eq(args.text("--seed"), "9", "a command-line flag wins")
	assert_eq(args.text("--controls"), "wheel", "the handoff fills what the line leaves out")
	assert_true(args.has("--pick-view"))
	assert_eq(args.text("--bot"), "expert")


func test_no_handoff_for_another_scene_or_after_clear() -> void:
	TestModeLaunch.choose(TestModeLaunch.RANGE, 1)
	var other: ArenaArgs = TestModeLaunch.args_for(TestModeLaunch.SURVIVAL, [])
	assert_eq(other.values.size(), 0, "survival launched directly reads only its command line")
	TestModeLaunch.clear()
	assert_eq(TestModeLaunch.args_for(TestModeLaunch.RANGE, []).values.size(), 0)
	assert_false(TestModeLaunch.handed(TestModeLaunch.RANGE))


func test_handed_flags_pass_each_modes_flag_check() -> void:
	var known: Array[PackedStringArray] = [
		Street.KNOWN_FLAGS, Yard.KNOWN_FLAGS, RangeEntry.KNOWN_FLAGS
	]
	var paths: Array[String] = [TestModeLaunch.WAVES, TestModeLaunch.SURVIVAL, TestModeLaunch.RANGE]
	for i: int in paths.size():
		TestModeLaunch.choose(paths[i], 1)
		var args: ArenaArgs = TestModeLaunch.args_for(paths[i], [])
		assert_eq(Street.invalid_flag(args, known[i]), "", paths[i])


func test_menu_opens_each_mode_through_the_handoff() -> void:
	var menu: Menu = Menu.new()
	Menu.seed_value = 12
	menu.open_mode(2)
	assert_eq(TestModeLaunch.scene, TestModeLaunch.RANGE)
	assert_true(TestModeLaunch.flags.has("--seed=12"))
	menu.open_mode(0)
	assert_eq(TestModeLaunch.scene, TestModeLaunch.SURVIVAL)
	menu.free()


func test_seed_steps_and_clamps() -> void:
	var menu: Menu = Menu.new()
	var label: Label = Label.new()
	menu._seed_label = label
	Menu.seed_value = 0
	menu.step_seed(-1)
	assert_eq(Menu.seed_value, 0)
	menu.step_seed(1)
	assert_eq(Menu.seed_value, 1)
	Menu.seed_value = 1
	label.free()
	menu.free()


func test_digit_keys_name_their_number() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = OS.find_keycode_from_string("2")
	assert_eq(TestMenuStyle.digit_of(key), 2)
	key.physical_keycode = OS.find_keycode_from_string("Kp 3")
	assert_eq(TestMenuStyle.digit_of(key), 3)
	key.physical_keycode = OS.find_keycode_from_string("Q")
	assert_eq(TestMenuStyle.digit_of(key), -1)


func test_menu_lists_every_mode_with_its_strings() -> void:
	var paths: Array[String] = []
	for row: Array in Menu.MODES:
		paths.append(str(row[0]))
		var title: StringName = row[1]
		var hint: StringName = row[2]
		assert_ne(Loc.lookup(title), "", "%s has a name" % title)
		assert_ne(Loc.lookup(hint), "", "%s has a hint" % hint)
	assert_eq(Menu.MODES.size(), 6)
	assert_has(paths, TestModeLaunch.METER)
	assert_has(paths, TestModeLaunch.CITY)
	assert_has(paths, TestModeLaunch.ARENA)


func test_six_opens_the_cab_with_the_selected_seed() -> void:
	var menu: Menu = Menu.new()
	var old: int = Menu.seed_value
	Menu.seed_value = 19
	menu.open_mode(5)
	Menu.seed_value = old
	menu.free()
	assert_true(TestModeLaunch.handed(TestModeLaunch.METER))
	var scene: PackedScene = load(TestModeLaunch.METER)
	var cab: World = scene.instantiate()
	assert_eq(cab._seed_from_args(), 19)
	cab.free()
