extends GutTest
## n45 first-poses: the sheets a scene can show are asked for before one of them is shown.

const VIEW: String = "res://features/characters/art/view/p70/"
## A small sheet nothing else in this file touches.
const SMALL: String = VIEW + "swat_head_card.png"

var _view: ViewMode = null


func before_each() -> void:
	_view = ViewMode._shared


func after_each() -> void:
	TextureThreads.override = -1
	ViewMode._shared = _view


func test_every_officer_kinds_poses_are_on_the_streets_list() -> void:
	var got: PackedStringArray = SceneSheets.street("p70")
	for file: String in [
		"cop_patrol_planted8_armed_walk.png",
		"cop_patrol_planted8_armed_run.png",
		"cop_riot_planted8_armed_walk.png",
		"cop_riot_attack.png",
		"swat_planted8_armed_walk.png",
		"swat_planted8_run.png",
	]:
		assert_has(got, VIEW + file)
	for path: String in got:
		assert_true(ResourceLoader.exists(path), path)
	assert_eq(SceneSheets.street("").size(), 0, "a flat view draws no cards")


func test_torques_list_is_what_his_view_draws() -> void:
	var got: PackedStringArray = TorqueActs.sheets(PackedStringArray(["p70", "p55"]))
	for art: String in ["p70", "p55"]:
		var base: CastCards.Sheets = CastCards.shipped().lookup(TorqueCard.ID, art)
		var own: CastCards.Sheets = TorqueWardrobe.dressed(base)
		for path: String in [own.walk, own.attack, own.hit]:
			assert_has(got, path)
			assert_eq(got.count(path), 1, "once: " + path)
	assert_eq(got.has(TorqueActs.SHEET), BossPoseFlag.on())
	assert_eq(got.has(TorqueTells.SHEET), TorqueLowFists.on())


func test_a_scene_holds_its_sheets_and_lets_them_go() -> void:
	# held here first, so no worker decodes under the headless renderer (TextureThreads)
	var mine: Texture2D = load(SMALL) as Texture2D
	TextureThreads.override = 1
	var host: Node = add_child_autofree(Node.new())
	SheetsAhead.attach(host, PackedStringArray([SMALL, VIEW + "no.png"]))
	var ahead: SheetsAhead = host.get_child(0)
	assert_true(ahead._batches[0].through(true))
	assert_true(ahead.collect(1000000), "all in")
	assert_eq(ahead.held.size(), 1, "a sheet that does not exist is passed over")
	assert_same(ahead.held[0], mine, "the very texture a first use loads")
	host.remove_child(ahead)
	assert_eq(ahead.held.size(), 0, "let go with the scene")
	ahead.free()


func test_a_scene_left_early_leaves_nothing_with_the_loader() -> void:
	var mine: Texture2D = load(SMALL) as Texture2D
	TextureThreads.override = 1
	var host: Node = add_child_autofree(Node.new())
	SheetsAhead.attach(host, PackedStringArray([SMALL]))
	var ahead: SheetsAhead = host.get_child(0)
	host.remove_child(ahead)
	assert_eq(
		ResourceLoader.load_threaded_get_status(mine.resource_path),
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,
		"fetched"
	)
	ahead.free()


func test_headless_asks_nothing() -> void:
	var host: Node = add_child_autofree(Node.new())
	SheetsAhead.attach(host, PackedStringArray([SMALL]))
	assert_eq(host.get_child_count(), 0)
