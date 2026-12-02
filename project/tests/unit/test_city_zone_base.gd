extends GutTest
## Zone inheritance and turf (w07 VC-14): a zone row with `base` takes every key of that row and
## overrides what it names (chains resolve, unknown or circular bases stop); rows without `base`
## come back as they are; `faction` reaches CityZones.faction_at and the turf_point places rule.

const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"


func test_a_base_row_gives_every_key_and_the_row_overrides() -> void:
	var rows: Array = [
		{"id": "a", "big_share": 0.5, "plaza_share": 0.2, "doc": "a"},
		{"id": "b", "base": "a", "plaza_share": 0.4, "faction": "kings"},
		{"id": "c", "base": "b", "big_share": 0.1},
	]
	var out: Array[Dictionary] = CityZones.resolved(rows)
	var first: Dictionary = rows[0]
	assert_eq(out[0], first, "a row without base is unchanged")
	assert_eq(
		JSON.stringify(out[1], "", true),
		JSON.stringify(
			{"id": "b", "big_share": 0.5, "plaza_share": 0.4, "doc": "a", "faction": "kings"},
			"",
			true
		)
	)
	assert_eq(
		JSON.stringify(out[2], "", true),
		JSON.stringify(
			{"id": "c", "big_share": 0.1, "plaza_share": 0.4, "doc": "a", "faction": "kings"},
			"",
			true
		),
		"a chain resolves"
	)


func test_unknown_and_circular_bases_stop() -> void:
	var rows: Array = [
		{"id": "a", "base": "b", "big_share": 0.5},
		{"id": "b", "base": "a", "plaza_share": 0.3},
		{"id": "c", "base": "nowhere", "big_share": 0.2},
	]
	var out: Array[Dictionary] = CityZones.resolved(rows)
	var a: float = out[0]["big_share"]
	var b: float = out[0]["plaza_share"]
	assert_eq([a, b], [0.5, 0.3], "a circle stops after MAX_BASE")
	var lost: Dictionary = rows[2]
	assert_eq(out[2], lost, "an unknown base is ignored")


func test_the_shipped_rows_resolve_to_what_they_name() -> void:
	var district: Dictionary = CityGen.read_json(DISTRICT)
	var rows: Array = district["zones"]
	var out: Array[Dictionary] = CityZones.resolved(rows)
	for i: int in rows.size():
		var row: Dictionary = rows[i]
		if not row.has("base"):
			assert_eq(out[i], row, str(row["id"]))
			continue
		var base: Dictionary = {}
		for r: Dictionary in rows:
			if str(r["id"]) == str(row["base"]):
				base = r
		for key: String in base:
			if not row.has(key) and key != "base":
				assert_eq(str(out[i][key]), str(base[key]), "%s inherits %s" % [row["id"], key])


func test_faction_at_reads_the_zone_map() -> void:
	var z: CityZones = (
		CityZones
		. from_district(
			{
				"zones": [{"id": "mixed"}, {"id": "turf", "base": "mixed", "faction": "kings"}],
				"zone_map":
				{"default": "mixed", "rects": [{"zone": "turf", "chunks": [2, 3, 1, 1]}]},
			}
		)
	)
	var c: float = SimConst.CHUNK_M
	assert_eq(z.faction_at(Vector2(2.5, 3.5) * c), &"kings")
	assert_eq(z.faction_at(Vector2(1.5, 3.5) * c), &"")
	assert_eq(z.of_chunk(2, 3).id, &"turf")


func test_turf_point_picks_a_block_of_the_faction_zone() -> void:
	var g: CityGen = CityGen.from_tables(DISTRICT, TEXTURES)
	g.zones = (
		CityZones
		. from_district(
			{
				"zones": [{"id": "mixed"}, {"id": "turf", "base": "mixed", "faction": "kings"}],
				"zone_map":
				{"default": "mixed", "rects": [{"zone": "turf", "chunks": [2, 3, 2, 2]}]},
			}
		)
	)
	var places: CityPlaces = CityPlaces.new(
		g, {"places": [{"id": "t", "rule": "turf_point", "zone": "turf", "near": [0.5, 0.5]}]}
	)
	var p: Dictionary = places.place("t")
	assert_false(p.is_empty())
	var block: Rect2i = p["block"]
	assert_eq(g.zones.faction_at(Vector2(block.position) * SimConst.TILE_M), &"kings")


func test_the_shipped_placeholder_turf_has_its_place() -> void:
	var g: CityGen = CityGen.from_tables(DISTRICT, TEXTURES)
	var p: Dictionary = CityPlaces.shipped(g).place("turf_a")
	assert_false(p.is_empty())
	var door: Vector2 = p["door"]
	var block: Rect2i = p["block"]
	assert_eq(g.zones.of_tile(block.position).faction, &"unassigned")
	assert_eq(g.zones.of_tile(block.position).id, &"turf_a")
	assert_lt(door.distance_to(Vector2(320, 1600)), 128.0, "near the turf's middle")
