extends GutTest
## n44: a car parked in an alley stood on the roof of the house south of it. Under the tilt a roof
## is drawn as far north of its walls as the house is high, parked cars are drawn over every roof,
## and the generator put every other alley car flush to that south wall. On many seeds, in every
## kind of block: no parked car may lie where a roof is drawn.

const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"
const FACADES: String = "res://data/tables/city_facades.json"
const SEEDS: int = 24
## One a seed, in turn: downtown's alleys and courts round the start, then the turf.
const CHUNKS: Array[Vector2i] = [
	Vector2i(7, 7), Vector2i(8, 7), Vector2i(7, 8), Vector2i(8, 8), Vector2i(2, 12)
]
const PITCH: float = 70.0
const GRAZE_M: float = 0.05

var _names: Array[String] = []
var _building: Array[bool] = []
var _height: Dictionary = {}


func before_all() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FACADES))
	var k: float = d["height_k"]
	k /= tan(deg_to_rad(PITCH))
	var by_name: Dictionary = d["by_name"]
	by_name[""] = d["default"]
	for name: String in by_name:
		var row: Dictionary = by_name[name]
		var h: float = row["height_m"]
		_height[name] = h * k
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEXTURES))
	for row: Dictionary in t["textures"]:
		_names.append(str(row["name"]))
		_building.append(row["class"] == "building")


func test_no_parked_car_lies_under_a_drawn_roof_on_any_seed() -> void:
	var cars: int = 0
	var bad: PackedStringArray = PackedStringArray()
	for s: int in SEEDS:
		var g: CityGen = CityGen.from_tables(DISTRICT, TEXTURES)
		g.seed_value = s + 1
		var at: Vector2i = CHUNKS[s % CHUNKS.size()]
		cars += _check(g, g.gen_chunk(at.x, at.y), s + 1, bad)
	gut.p("%d parked cars, %d under a roof" % [cars, bad.size()])
	assert_gt(cars, 200, "the check sees parked cars")
	assert_eq(bad.size(), 0, ", ".join(bad.slice(0, 8)))


func _check(g: CityGen, chunk: CityChunk, s: int, bad: PackedStringArray) -> int:
	var cars: Array[Rect2] = []
	var roofs: Array[Rect2] = []
	for k: int in chunk.command_count():
		var o: int = k * CityChunk.XF_STRIDE
		var t: int = chunk.tex[k]
		if chunk.xf[o + 3] > 0.5:  # a shadow
			continue
		var box: Rect2 = _box(g.sizes[t], Vector2(chunk.xf[o], chunk.xf[o + 1]), chunk.xf[o + 2])
		if VehicleParked.row(t) >= 0:
			cars.append(box)
		elif _building[t]:
			var up: float = _height.get(_names[t], _height[""])
			roofs.append(Rect2(box.position - Vector2(0.0, up), box.size))
	for car: Rect2 in cars:
		for roof: Rect2 in roofs:
			if roof.intersects(car.grow(-GRAZE_M)):
				@warning_ignore("return_value_discarded")
				bad.append("seed %d %s" % [s, car.get_center()])
				break
	return cars.size()


static func _box(size: Vector2, at: Vector2, rot: float) -> Rect2:
	var turned: bool = absf(sin(rot)) > 0.5
	var ext: Vector2 = Vector2(size.y, size.x) if turned else size
	return Rect2(at - ext * 0.5, ext)
