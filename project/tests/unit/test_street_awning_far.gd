extends GutTest
## An awning far out in the city is drawn whole: at a kilometre from the origin a stripe in world px
## is too thin for the engine's triangulation (an engine error fails this test).


func test_an_awning_a_kilometre_out_draws_without_an_error() -> void:
	var at: Vector2 = Vector2(962.4, 1034.4) * SimConst.PX_PER_M
	var strip: Rect2 = Rect2(at, Vector2(600.0, 60.0))
	var place: StreetPlace = StreetPlace.new(StreetLifeTable.shared(), 7, strip.get_center(), strip)
	for i: int in 12:
		place.awnings.append(Rect2(at + Vector2(i * 47.3, -50.0), Vector2(44.8, 17.0)))
	var cast: StreetCast = StreetCast.new()
	cast.places = [place]
	cast.view = strip.grow(400.0)
	add_child_autofree(cast)
	cast.add_place(place)
	for k: float in [1.0, 0.4, 0.0]:
		place.awning_k = k
		cast.refresh()
		await wait_process_frames(2)
	assert_engine_error_count(0)
	assert_eq((cast.get_child(0) as StreetAwningArt).drawn_k, 0.0, "it was drawn at every step")
