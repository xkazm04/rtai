extends GutTest
## n12: Rivet's drawn strips are fetched before the fight asks for them; the warm lists exactly
## the shipped files his pose can ask for, and RivetFrames hands out the same textures.

const DIR: String = RivetStrips.DIR + "p70/"

var _view: ViewMode = null


func test_paths_list_the_base_strips_and_each_carried_weapons_own() -> void:
	var weapons: Array[StringName] = [&"pistol", &"", &"rocket_launcher"]
	var paths: PackedStringArray = RivetStripWarm.paths("p70", weapons)
	for file: String in [
		"rivet_frames.png",
		"rivet_walk8.png",
		"rivet_eq_pistol.png",
		"rivet_eq_pistol_left.png",
		"rivet_reload_pistol.png",
		"rivet_walk_eq_pistol.png",
		"rivet_run8_eq_pistol.png",
		"rivet_eq_rocket_launcher.png",
	]:
		assert_true(paths.has(DIR + file), file)
	assert_false(paths.has(DIR + "rivet_eq_gatling.png"), "a gun he does not carry")


func test_paths_hold_only_shipped_files_once_each() -> void:
	var weapons: Array[StringName] = [&"pistol", &"pistol", &"flamethrower"]
	var paths: PackedStringArray = RivetStripWarm.paths("p70", weapons)
	assert_true(paths.has(DIR + "rivet_eq_flamethrower_diag.png"), "the diagonal cut")
	for p: String in paths:
		assert_true(ResourceLoader.exists(p), p)
		assert_eq(paths.count(p), 1, p)


func test_paths_match_what_the_pose_asks_for() -> void:
	var paths: PackedStringArray = RivetStripWarm.paths("p70", [&"pistol"] as Array[StringName])
	assert_true(paths.has(RivetStrips.strip_of("p70", &"pistol")))
	assert_true(paths.has(RivetStrips.left_of("p70", &"pistol")))


func test_no_art_key_no_paths() -> void:
	assert_eq(RivetStripWarm.paths("", [&"pistol"] as Array[StringName]).size(), 0)


func test_a_prefetched_strip_is_the_loaded_texture() -> void:
	var path: String = DIR + "rivet_eq_pistol.png"
	StreetStrips.prefetch(path)
	assert_same(StreetStrips.get_tex(path), load(path) as Texture2D)


func test_warm_still_loads_the_carried_guns_art() -> void:
	var art: WeaponArt = WeaponArt.new()
	var slots: Array[StringName] = [&"pistol", &"", &"", &""]
	RivetStripWarm.warm(slots, ArsenalTable.shipped(), art)
	var id: StringName = ArsenalTable.shipped().art_id(&"pistol")
	assert_true(art.has(id), "the pistol has weapon art")
	assert_same(art.held_texture(id), art.held_texture(id), "cached by the warm")


func before_each() -> void:
	_view = ViewMode._shared  # the suite runs under the flat default: hand it back untouched


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())  # a unit run carries no user args
	TextureThreads.override = -1
	ViewMode._shared = _view


func _warm(view: String, weapon: StringName) -> void:
	ViewMode.select(view)
	var slots: Array[StringName] = [weapon, &"", &"", &""]
	RivetStripWarm.warm(slots, ArsenalTable.shipped(), WeaponArt.new())


## The gun's strips as they lie on disk: a list the warm's own list has no say in.
func _shipped_strips(weapon: StringName) -> Array[String]:
	var out: Array[String] = []
	for file: String in ResourceLoader.list_directory(DIR):
		if file.begins_with("rivet_") and file.contains(String(weapon)) and file.ends_with(".png"):
			out.append(DIR + file)
	return out


## StreetStrips keeps what an earlier test fetched: forget these, or known() proves nothing.
func _forget(paths: Array[String]) -> void:
	for p: String in paths:
		if StreetStrips.known(p):
			@warning_ignore("return_value_discarded")
			StreetStrips.get_tex(p)
		@warning_ignore("return_value_discarded")
		StreetStrips._tex.erase(p)


## Loads here, on the main thread, all the warm will ask for, and hands it back to be held: a
## threaded request for a cached texture is done at once, so no worker decodes under the headless
## renderer, which is not thread-safe (TextureThreads).
func _cached(view: String, weapon: StringName) -> Array[Resource]:
	ViewMode.select(view)
	var held: Array[Resource] = []
	for p: String in RivetStripWarm.paths(ViewMode.shared().art, [weapon] as Array[StringName]):
		held.append(load(p))
	return held


func test_warm_asks_a_worker_for_every_strip_of_the_carried_gun() -> void:
	LaunchArgs.parse(PackedStringArray())
	var shipped: Array[String] = _shipped_strips(&"gatling")
	assert_has(shipped, DIR + "rivet_reload_gatling_left.png")
	_forget(shipped)
	var held: Array[Resource] = _cached("combo", &"gatling")
	TextureThreads.override = 1  # a real renderer's path (headless never asks a worker)
	_warm("combo", &"gatling")
	for p: String in shipped:
		assert_true(StreetStrips.known(p), p)
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(p)
		assert_eq(status, ResourceLoader.THREAD_LOAD_LOADED, "no worker decodes " + p)
		@warning_ignore("return_value_discarded")
		StreetStrips.get_tex(p)
	assert_gt(held.size(), shipped.size(), "the bare-clawed strips were held as well")


func test_a_flat_view_fetches_no_strip() -> void:
	LaunchArgs.parse(PackedStringArray())
	_forget([DIR + "rivet_eq_hand_cannon_left.png"] as Array[String])
	_warm("top", &"hand_cannon")
	assert_false(StreetStrips.known(DIR + "rivet_eq_hand_cannon_left.png"), "no cards, no strips")


func test_strip_prefetch_off_fetches_no_strip() -> void:
	LaunchArgs.parse(PackedStringArray(["--strip-prefetch=off"]))
	_forget([DIR + "rivet_eq_machine_pistol_left.png"] as Array[String])
	_warm("combo", &"machine_pistol")
	assert_false(StreetStrips.known(DIR + "rivet_eq_machine_pistol_left.png"), "the before")


func test_headless_asks_no_worker_and_loads_on_first_use() -> void:
	LaunchArgs.parse(PackedStringArray())
	assert_false(
		TextureThreads.allowed(), "the unit run is headless: its renderer is not thread-safe"
	)
	_warm("combo", &"molotov")
	var path: String = DIR + "rivet_eq_molotov_left.png"
	assert_false(StreetStrips.known(path), "no worker decode under the dummy renderer")
	assert_not_null(StreetStrips.get_tex(path), "loaded in place on first use")


func test_the_n17_twins_and_thrust_cells_are_warmed() -> void:
	var weapons: Array[StringName] = [&"pistol", &"katana"]
	var paths: PackedStringArray = RivetStripWarm.paths("p70", weapons)
	for file: String in [
		"rivet_eq_pistol_noflash.png",
		"rivet_eq_pistol_diag.png",
		"rivet_eq_pistol_diag_noflash.png",
		"rivet_eq_katana_thrust.png",
		"rivet_eq_katana_thrust_recover.png",
	]:
		assert_true(paths.has(DIR + file), file)
