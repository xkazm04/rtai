extends GutTest
## d40 frames: the warms ask the view's art and, under the combined view, its boss art too.


func test_the_view_art_comes_first_and_none_twice() -> void:
	var arts: PackedStringArray = WarmArts.arts()
	assert_eq(arts[0], ViewMode.shared().art)
	var seen: Dictionary[String, bool] = {}
	for a: String in arts:
		assert_false(seen.has(a), "twice: " + a)
		seen[a] = true


func test_rivets_run_grid_is_asked_for_every_art() -> void:
	var files: PackedStringArray = PackedStringArray([RivetWalk.RUN])
	var got: PackedStringArray = WarmArts.rivet_paths(files)
	for art: String in WarmArts.arts():
		if not art.is_empty():
			assert_has(got, StreetWalkerCards.DIR + art + "/" + RivetWalk.RUN)
