extends GutTest
## wk 05 GA-08: in the streamed city every solid prop stands on its footprint's dark base (with
## --city-bases), no passable prop gets one, and off draws nothing (the before).

const TABLE: String = "res://data/tables/city_textures.json"


func after_each() -> void:
	CityPropBases.mode = &""


func _rows() -> Array:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	return d["textures"]


func test_every_solid_prop_and_no_passable_one_gets_a_base() -> void:
	CityPropBases.mode = &"on"
	var item: RID = RenderingServer.canvas_item_create()
	var solid: int = 0
	for row: Dictionary in _rows():
		if row["class"] != "prop":
			continue
		var name: String = row["name"]
		var want: bool = row["solid"] == true
		CityPropBases.draw(item, name, Vector2(64, 64), Vector2(32, 48))
		assert_eq(CityPropBases.wants(name), want, name)
		solid += int(want)
	RenderingServer.free_rid(item)
	assert_gt(solid, 40, "the city's solid props")


func test_off_is_the_before() -> void:
	CityPropBases.mode = &"off"
	var item: RID = RenderingServer.canvas_item_create()
	CityPropBases.draw(item, "dumpster", Vector2.ZERO, Vector2(64, 64))
	assert_false(CityPropBases.wants("dumpster"))
	RenderingServer.free_rid(item)


func test_the_base_is_the_footprint_within_a_quarter_metre() -> void:
	var px: float = SimConst.PX_PER_M
	var r: Rect2 = CityPropBases.footprint(Vector2(10, 4) * px, Vector2(2.0, 1.2) * px)
	assert_almost_eq(r.size, Vector2(2.0, 1.2), Vector2.ONE * 0.001)
	assert_almost_eq(r.get_center(), Vector2(10, 4), Vector2.ONE * 0.001)
	var outer: Rect2 = Rect2()
	for s: Dictionary in PropBase.shapes(r, PropBase.TINT, px):
		for p: Vector2 in s["points"]:
			outer = Rect2(p, Vector2.ZERO) if outer.size == Vector2.ZERO else outer.expand(p)
	var grown: Vector2 = outer.size / px - r.size
	assert_lte(grown.x, 0.5 + 0.001, "the rim stays within 0.25 m each side")
	assert_lte(grown.y, 0.5 + 0.001)
