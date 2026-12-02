extends GutTest
## DriveStart (w07 VC-18): a place id resolves to its door, `x,y` to metres, an unknown place to
## INF; the sedan stands in the lane beside Rivet; nothing wanted = nothing placed.

var _gen: CityGen = CityGen.from_tables(
	"res://data/tables/city_district.json", "res://data/tables/city_textures.json"
)


func after_each() -> void:
	DriveStart.place_override = ""


func test_metres_and_unknown_places() -> void:
	assert_eq(DriveStart.resolve(_gen, "300.5,412"), Vector2(300.5, 412))
	assert_eq(DriveStart.resolve(_gen, "no_such_place"), Vector2.INF)


func test_a_place_resolves_to_its_door_on_a_sidewalk() -> void:
	var at: Vector2 = DriveStart.resolve(_gen, "toner_room")
	assert_ne(at, Vector2.INF)
	var p: Dictionary = CityPlaces.shipped(_gen).place("toner_room")
	var door: Vector2 = p["door"]
	assert_eq(at, door)


func test_the_sedan_stands_in_the_lane_beside_him() -> void:
	var spot: Array[Vector2] = DriveStart.car_spot("toner_room", Vector2(100, 200))
	assert_eq(spot[0], Vector2(103, 208.5))
	assert_eq(spot[1], Vector2.LEFT)
	spot = DriveStart.car_spot("100,200", Vector2(100, 200))
	assert_eq(spot[0], Vector2(103, 200))


func test_the_override_wins_and_empty_places_nothing() -> void:
	assert_eq(DriveStart.wanted(), "", "no flag in the test run")
	DriveStart.place_override = "toner_room"
	assert_eq(DriveStart.wanted(), "toner_room")
	var svc: VehicleService = VehicleService.new()
	assert_null(DriveStart.place_at(null, svc, ""))
