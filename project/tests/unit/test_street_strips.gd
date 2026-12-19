extends GutTest
## perf L3: the strip cache hands out the very texture a plain load() did (no pixel can move),
## a prefetched strip included; the fall grid a row draws is found while the person stands.

## n11 it18: the suit falls through the drawn in-betweens (StreetFallBetween.swap).
const SUIT_FALL: String = "p70/ped_suit_between_fall.png"
const DIR: String = StreetWalkerCards.DIR


func test_path_of_names_the_rows_fall_grid() -> void:
	assert_eq(StreetWalkerFall.path_of("p70", "ped/head_hair"), SUIT_FALL)
	assert_eq(StreetWalkerFall.path_of("p55", "cop/head_cap"), "p55/cop_patrol_long_fall.png")


func test_path_of_falls_back_to_p70_for_a_p55_pedestrian() -> void:
	assert_eq(StreetWalkerFall.path_of("p55", "ped/head_hair"), SUIT_FALL)


func test_path_of_is_empty_for_a_row_with_no_grid() -> void:
	assert_eq(StreetWalkerFall.path_of("p70", "no/such_row"), "")


func test_get_tex_is_the_loaded_texture() -> void:
	var path: String = DIR + "p70/ped_suit_walk.png"
	var t: Texture2D = StreetStrips.get_tex(path)
	assert_not_null(t)
	assert_same(t, load(path) as Texture2D)
	assert_same(StreetStrips.get_tex(path), t)


func test_a_prefetched_strip_is_the_loaded_texture() -> void:
	var path: String = DIR + "p70/ped_hood_long_fall.png"
	StreetStrips.prefetch(path)
	var t: Texture2D = StreetStrips.get_tex(path)
	assert_not_null(t)
	assert_same(t, load(path) as Texture2D)
	assert_eq(t.get_width(), (load(path) as Texture2D).get_width())


func test_a_first_use_decode_is_counted_cold_and_a_cached_one_is_not() -> void:
	StreetStrips.reset_stats()
	var path: String = DIR + "p70/ped_worker_walk.png"
	var known: bool = StreetStrips.known(path)
	var first_get: Texture2D = StreetStrips.get_tex(path)
	assert_same(StreetStrips.get_tex(path), first_get)
	var s: Dictionary = StreetStrips.stats()
	var cold: int = s["cold"]
	var late: int = s["late"]
	assert_eq(cold, 0 if known else 1, "one cold miss, the second get is cached")
	assert_eq(late, 0, "headless never asks a worker: no late warm")
	if not known:
		var misses: Array = s["misses"]
		var first: Dictionary = misses[0]
		var got: String = first["path"]
		var kind: String = first["kind"]
		assert_eq(got, path)
		assert_eq(kind, "cold")
	StreetStrips.reset_stats()
	var zero: int = StreetStrips.stats()["cold"]
	assert_eq(zero, 0)


func test_the_gib_and_char_grids_go_through_the_cache() -> void:
	for row: String in GibCardPieces.GRIDS:
		if ResourceLoader.exists(GibCardPieces.GRIDS[row]) and GibCardPieces.enabled():
			assert_same(GibCardPieces.grid_of(row), StreetStrips.get_tex(GibCardPieces.GRIDS[row]))
			assert_true(StreetStrips.known(GibCardPieces.GRIDS[row]))
			return
	pass_test("no gib grid on disk")


func test_collect_skips_an_unrequested_path_and_never_reloads_a_cached_strip() -> void:
	StreetStrips.reset_stats()
	var unrequested: String = DIR + "no_strip_requested.png"
	assert_true(StreetStrips.collect_if_ready(unrequested))
	assert_false(StreetStrips.known(unrequested))
	var path: String = DIR + "p70/ped_worker_walk.png"
	var texture: Texture2D = StreetStrips.get_tex(path)
	var before: Dictionary = StreetStrips.stats()
	assert_true(StreetStrips.collect_if_ready(path))
	assert_same(StreetStrips.get_tex(path), texture)
	assert_eq(StreetStrips.stats(), before)
	StreetStrips.reset_stats()
