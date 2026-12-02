extends GutTest
## Breakable props (w07 VC-16, --props-break): CityEdits finds standing breakables, knocks a
## prop with its shadow copy, opens only its own cells, forgets a dropped chunk; the residency
## re-stamps the sim so the cell reads walkable; a car at speed knocks one keeping 85 % of its
## speed for 4 hp, a slow car does not; the base world (flag off) knocks nothing.

const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"
const HYDRANT: int = 25
const LAMP: int = 24

var _gen: CityGen = null
var _chunk: CityChunk = null
var _hydrant: int = -1


class OnePropWorld:
	extends VehicleWorld
	var rec: PackedFloat64Array = PackedFloat64Array()
	var knocked: int = 0

	func breakables_near(at: Vector2, radius: float) -> PackedFloat64Array:
		var p: Vector2 = Vector2(rec[3], rec[4])
		return (
			rec if knocked == 0 and p.distance_to(at) <= radius + rec[5] else PackedFloat64Array()
		)

	func knock_prop(_rec: PackedFloat64Array, _o: int) -> bool:
		knocked += 1
		return true


func before_all() -> void:
	_gen = CityGen.from_tables(DISTRICT, TEXTURES)
	for c: Vector2i in [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(4, 4)]:
		_chunk = _gen.gen_chunk(c.x, c.y)
		_hydrant = _first(_chunk, HYDRANT)
		if _hydrant >= 0:
			return


func _first(chunk: CityChunk, tex: int) -> int:
	for i: int in chunk.tex.size():
		if chunk.tex[i] == tex and chunk.xf[i * CityChunk.XF_STRIDE + 3] < 0.5:
			return i
	return -1


func _at(i: int) -> Vector2:
	return Vector2(_chunk.xf[i * CityChunk.XF_STRIDE], _chunk.xf[i * CityChunk.XF_STRIDE + 1])


func _cell(cells: PackedByteArray, p: Vector2) -> int:
	var l: Vector2i = Vector2i(p.floor()) - _chunk.key() * SimConst.CHUNK_CELLS
	return cells[l.y * SimConst.CHUNK_CELLS + l.x]


func test_the_table_marks_smalls_and_poles() -> void:
	for tex: int in [HYDRANT, 26, 28, 37, 42, LAMP, 35, 36]:
		assert_true(_gen.breakable[tex], "breakable %d" % tex)
	for tex: int in [34, 39, 44]:
		assert_false(_gen.breakable[tex], "dumpster, crates, a parked car stay")


func test_a_knock_opens_the_hydrant_and_nothing_else() -> void:
	assert_gte(_hydrant, 0, "a hydrant in the sampled chunks")
	var edits: CityEdits = CityEdits.new(_gen)
	var at: Vector2 = _at(_hydrant)
	var near: PackedFloat64Array = edits.near(_chunk, at, 0.5)
	assert_gt(near.size(), 0)
	assert_eq(_cell(_chunk.cells, at), SimConst.C_PROP, "solid as baked")
	assert_true(edits.knock(_chunk, _hydrant))
	assert_false(edits.knock(_chunk, _hydrant), "once")
	assert_eq(_cell(edits.cells(_chunk), at), SimConst.C_WALK, "its cell opens")
	var changed: int = 0
	var after: PackedByteArray = edits.cells(_chunk)
	for k: int in after.size():
		changed += 1 if after[k] != _chunk.cells[k] else 0
	assert_between(changed, 1, 2, "a 0.5 m hydrant opens one or two cells")
	var again: PackedFloat64Array = edits.near(_chunk, at, 0.1)
	for o: int in range(0, again.size(), CityEdits.STRIDE):
		assert_ne(int(again[o + 2]), _hydrant, "a knocked prop is no longer found")
	edits.forget(_chunk.key())
	assert_eq(edits.cells(_chunk), _chunk.cells, "a dropped chunk forgets its knocks")


func test_the_restamp_reaches_the_sim() -> void:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	var res: CityResidency = CityResidency.new(ChunkSource.new(_gen), sim, SimConst.CITY_CHUNKS)
	res.edits = CityEdits.new(_gen)
	res.adopt(_chunk.key(), _chunk)
	var at: Vector2 = _at(_hydrant)
	assert_eq(sim.cell_at(at.x, at.y), SimConst.C_PROP)
	assert_true(res.edits.knock(_chunk, _hydrant))
	res.restamp(_chunk.key())
	assert_eq(sim.cell_at(at.x, at.y), SimConst.C_WALK)
	assert_eq(res.stamped, 1, "a re-stamp is not a new chunk")


func test_a_car_at_speed_knocks_a_prop_slow_does_not() -> void:
	var w: OnePropWorld = OnePropWorld.new()
	w.rec = PackedFloat64Array([0, 0, 1, 2.0, 0.0, 0.25])
	var rules: VehicleDamage = VehicleDamage.load_rules()
	var c: VehicleContacts = VehicleContacts.new(rules, VehicleProfile.load_all())
	var slow: VehicleBody = VehicleBody.new(
		1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
	)
	slow.vel = Vector2(5, 0)
	c.props(slow, w)
	assert_eq(w.knocked, 0, "5 m/s: the prop holds")
	var fast: VehicleBody = VehicleBody.new(
		2, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
	)
	fast.vel = Vector2(15, 0)
	c.props(fast, w)
	assert_eq(w.knocked, 1)
	assert_almost_eq(fast.speed(), 12.75, 1e-6, "15 % of the speed")
	assert_almost_eq(fast.hp_lost, 4.0, 1e-6, "4 hp, under the 8 hp bar")


func test_the_base_world_knocks_nothing() -> void:
	var w: VehicleWorld = VehicleWorld.new()
	assert_eq(w.breakables_near(Vector2.ZERO, 10.0).size(), 0)
	assert_eq(w.knock_near(Vector2.ZERO, 10.0), 0)
	assert_false(CityVehicleWorld.new(null).props_break, "flag absent: off")


func test_a_standing_neighbour_keeps_its_shared_cell() -> void:
	var c: CityChunk = CityChunk.new(0, 0)
	c.cells = CityChunk.zeros(CityChunk.CELLS)
	c.tex = PackedInt32Array([28, 28, 26])  # bench shadow, bench, trash can
	c.xf = PackedFloat32Array([10.5, 10.5, 0, 1, 10.5, 10.5, 0, 0, 11.6, 10.5, 0, 0])
	for x: int in [9, 10, 11]:
		c.cells[10 * SimConst.CHUNK_CELLS + x] = SimConst.C_PROP
	var edits: CityEdits = CityEdits.new(_gen)
	assert_true(edits.knock(c, 1))
	assert_true(edits.is_knocked(c.key(), 0), "the bench's shadow copy goes with it")
	assert_false(edits.is_knocked(c.key(), 2))
	var out: PackedByteArray = edits.cells(c)
	assert_eq(out[10 * SimConst.CHUNK_CELLS + 9], SimConst.C_WALK)
	assert_eq(out[10 * SimConst.CHUNK_CELLS + 10], SimConst.C_WALK)
	assert_eq(out[10 * SimConst.CHUNK_CELLS + 11], SimConst.C_PROP, "the can still holds cell 11")
