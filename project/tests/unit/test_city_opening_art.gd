extends GutTest
## wk 05 (07's VC-13 ask): with --city-openings-art an alley tile draws the alley ground art;
## off draws nothing (the before), and a non-alley asphalt tile draws nothing either.

const P: int = CityGen.PERIOD

var _g: CityGen = null
var _tex: CityTextures = null


func before_all() -> void:
	_g = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)
	_tex = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))


func before_each() -> void:
	CityOpeningArt._alley = null
	CityOpeningArt.bind(_g)


func after_each() -> void:
	CityOpeningArt.mode = &""
	CityOpeningArt.gen = null
	CityOpeningArt._alley = null


## The centre (metres) of an alley tile: the first alley block scanning the district.
func _alley_centre() -> Vector2:
	for by: int in 32:
		for bx: int in 32:
			if CityOpenings.block_kind(_g, bx, by) == CityOpenings.ALLEY:
				var t: Vector2i = Vector2i(bx * P + 5, by * P + CityOpenings.ALLEY_ROW)
				return (Vector2(t) + Vector2.ONE * 0.5) * SimConst.TILE_M
	return Vector2(-1.0, -1.0)


func _draw(mode: StringName, at: Vector2) -> bool:
	CityOpeningArt.mode = mode
	var item: RID = RenderingServer.canvas_item_create()
	CityOpeningArt.draw(item, _tex, CityOpeningArt.T_ASPHALT, at)
	RenderingServer.free_rid(item)
	return CityOpeningArt._alley != null


func test_an_alley_tile_draws_the_alley_art() -> void:
	var at: Vector2 = _alley_centre()
	assert_ne(at, Vector2(-1.0, -1.0), "the district has an alley")
	assert_true(_draw(&"on", at))


func test_off_is_the_before() -> void:
	assert_false(_draw(&"off", _alley_centre()))


func test_a_street_draws_nothing() -> void:
	assert_false(_draw(&"on", Vector2(4.0, 4.0)))  # tile (0, 0): a junction, not an alley
