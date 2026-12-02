extends GutTest
## The city arena audit's measures (w07 VC-12) on a hand-made 3 x 3-tile map (24 x 24 cells): a
## plaza tile in the middle of eight kerb tiles, a building strip along the south edge, one two-cell
## prop on the sidewalk, one prop inside the plaza and one parked car. Every count is exact.

const R: Rect2i = Rect2i(0, 0, 24, 24)


func _map() -> CityAuditMap:
	var m: CityAuditMap = CityAuditMap.new(24, 24)
	m.cells.fill(SimConst.C_WALK)
	for ty: int in 3:
		for tx: int in 3:
			m.set_tile(tx, ty, SimConst.T_CURB)
	m.set_tile(1, 1, SimConst.T_PLAZA)
	for y: int in range(20, 24):
		for x: int in 24:
			m.set_cell(x, y, SimConst.C_BUILD)
	m.set_cell(2, 2, SimConst.C_PROP)
	m.set_cell(3, 2, SimConst.C_PROP)
	m.set_cell(10, 10, SimConst.C_PROP)
	@warning_ignore("return_value_discarded")
	m.parked.append(Vector2(5.5, 18.2))
	return m


func test_walkable_m2_by_kind() -> void:
	var d: Dictionary = CityAuditCore.region(_map(), R)
	var walk: Dictionary = d["walk_m2"]
	assert_eq(_i(walk, "plaza"), 63, "the plaza tile less its prop")
	assert_eq(_i(walk, "sidewalk"), 414, "576 - 96 building - 63 plaza - 3 prop cells")
	assert_eq(_i(d, "walk_total_m2"), 477)
	assert_eq(_i(d, "kerb_m"), 64, "eight kerb tiles of 8 m")


func test_cover_pieces_and_parked_cars() -> void:
	var d: Dictionary = CityAuditCore.region(_map(), R)
	assert_eq(_i(d, "cover"), 2, "the two-cell prop is one piece")
	assert_eq(_i(d, "parked"), 1)
	assert_eq(CityAuditCore.cover_pieces(_map(), Rect2i(0, 0, 3, 3)), 1, "first cell (2, 2) inside")
	assert_eq(CityAuditCore.cover_pieces(_map(), Rect2i(3, 0, 5, 5)), 0, "counted where it starts")


func test_sight_lines_run_to_the_first_solid_cell() -> void:
	var m: CityAuditMap = _map()
	var only: Callable = func(x: int, y: int) -> bool: return x == 0 and y == 2
	assert_eq(
		CityAuditCore.sight_lines(m, R, only), PackedInt32Array([20]), "column 0 ends at y 20"
	)
	only = func(x: int, y: int) -> bool: return x == 5 and y == 2
	assert_eq(CityAuditCore.sight_lines(m, R, only), PackedInt32Array([20]), "x 4-23 past the prop")
	only = func(x: int, y: int) -> bool: return x == 1 and y == 2
	assert_eq(CityAuditCore.sight_lines(m, R, only), PackedInt32Array([20]), "column 1: 20 rows")
	var d: Dictionary = CityAuditCore.region(m, R)
	var s: Dictionary = d["sight"]
	assert_eq(_i(s, "max"), 24, "a full row")
	assert_eq(_i(s, "n"), 477)


func test_sight_lines_are_clipped_to_the_region() -> void:
	var only: Callable = func(x: int, y: int) -> bool: return x == 5 and y == 0
	var lines: PackedInt32Array = CityAuditCore.sight_lines(_map(), Rect2i(4, 0, 6, 1), only)
	assert_eq(lines, PackedInt32Array([6]))


func test_an_open_plaza_has_four_entrances() -> void:
	var d: Dictionary = CityAuditCore.region(_map(), R)
	var spaces: Array = d["spaces"]
	assert_eq(spaces.size(), 1)
	var sp: Dictionary = spaces[0]
	assert_eq(_s(sp, "kind"), "plaza")
	assert_eq(_i(sp, "m2"), 63)
	assert_eq(_i(sp, "entrances"), 4, "one per side; corners do not join")
	assert_eq(_i(sp, "cover"), 1, "the prop inside")


func test_a_walled_court_with_one_mouth_is_a_dead_end() -> void:
	var m: CityAuditMap = _map()
	m.space_of_tile[1 * m.tiles_w() + 1] = CityAuditMap.SPACE_COURT
	for k: int in range(7, 17):
		for at: Vector2i in [Vector2i(k, 7), Vector2i(k, 16), Vector2i(7, k), Vector2i(16, k)]:
			m.set_cell(at.x, at.y, SimConst.C_BUILD)
	m.set_cell(11, 7, SimConst.C_WALK)
	m.set_cell(12, 7, SimConst.C_WALK)
	var d: Dictionary = CityAuditCore.region(m, R)
	var spaces: Array = d["spaces"]
	var sp: Dictionary = spaces[0]
	var walk: Dictionary = d["walk_m2"]
	assert_eq(_s(sp, "kind"), "court")
	assert_eq(_i(sp, "entrances"), 1)
	assert_eq(_i(sp, "sight_max"), 16, "column 11 from y 0 through the mouth to the wall at y 16")
	assert_eq(_i(walk, "court"), 63)


func test_two_mouths_a_wall_apart_are_two_entrances() -> void:
	var m: CityAuditMap = _map()
	m.space_of_tile[1 * m.tiles_w() + 1] = CityAuditMap.SPACE_COURT
	for k: int in range(7, 17):
		for at: Vector2i in [Vector2i(k, 7), Vector2i(k, 16), Vector2i(7, k), Vector2i(16, k)]:
			m.set_cell(at.x, at.y, SimConst.C_BUILD)
	m.set_cell(9, 7, SimConst.C_WALK)
	m.set_cell(14, 7, SimConst.C_WALK)
	var d: Dictionary = CityAuditCore.region(m, R)
	var spaces: Array = d["spaces"]
	var sp: Dictionary = spaces[0]
	assert_eq(_i(sp, "entrances"), 2, "4 m of wall between them")
	m.set_cell(13, 7, SimConst.C_WALK)
	m.set_cell(12, 7, SimConst.C_WALK)
	d = CityAuditCore.region(m, R)
	spaces = d["spaces"]
	sp = spaces[0]
	assert_eq(_i(sp, "entrances"), 1, "a 2 m post between two openings does not split them")


func test_a_prop_on_the_edge_does_not_split_an_entrance() -> void:
	var m: CityAuditMap = _map()
	m.set_cell(11, 7, SimConst.C_PROP)
	var d: Dictionary = CityAuditCore.region(m, R)
	var spaces: Array = d["spaces"]
	var sp: Dictionary = spaces[0]
	assert_eq(_i(sp, "entrances"), 4)
	assert_eq(_i(sp, "cover"), 2)


func test_zone_summary_rates() -> void:
	var d: Dictionary = CityAuditCore.region(_map(), R)
	d["zone"] = "mixed"
	var blocks: Array[Dictionary] = [d]
	var zones: Dictionary = CityAuditSummary.zones(blocks)
	var z: Dictionary = zones["mixed"]
	var spaces: Dictionary = z["spaces"]
	var plaza: Dictionary = spaces["plaza"]
	assert_eq(_f(z, "cover_per_100m2"), snappedf(200.0 / 477.0, 0.001))
	assert_eq(_f(z, "parked_per_100m_kerb"), snappedf(100.0 / 64.0, 0.001))
	assert_eq(_i(plaza, "n"), 1)
	assert_eq(_i(plaza, "dead_ends"), 0)


func _i(d: Dictionary, key: String) -> int:
	return d[key]


func _f(d: Dictionary, key: String) -> float:
	return d[key]


func _s(d: Dictionary, key: String) -> String:
	return d[key]
