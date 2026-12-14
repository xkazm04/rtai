extends GutTest
## n40 souls: what the thrown car leaves and draws: the curb box it takes with it (DentCurbGap)
## and the speed lines behind it (DentFlingView).


func test_a_thrown_car_takes_its_curb_box_out_of_the_walls() -> void:
	var stations: ArenaStations = ArenaStations.new()
	var station: ArenaStation = ArenaStation.new()
	for at: Vector2 in [Vector2(4.0, 4.9), Vector2(20.0, 4.9)]:
		var prop: ArenaStation.Prop = ArenaStation.Prop.new()
		prop.kind = "cover_low"
		prop.at = at
		prop.size = Vector2(4.6, 1.9)
		station.props.append(prop)
	stations.stations.append(station)
	var base: Vector2 = Vector2(100.0, 0.0)
	var walls: ArenaWalls = ArenaWalls.from_stations(stations, base)
	var across: Array[Vector2] = [Vector2(104.0, 2.0), Vector2(104.0, 8.0)]
	assert_true(walls.blocks(across[0], across[1]), "the parked car's box stops a round")
	assert_true(DentCurbGap.lift(stations, walls, base, Vector2(104.0, 4.9)))
	assert_false(walls.blocks(across[0], across[1]), "the gap it left stops nothing")
	assert_eq(walls.boxes.size(), 1, "the other car keeps its box")
	assert_false(DentCurbGap.lift(stations, walls, base, Vector2(110.0, 4.9)), "no box there")


func test_the_speed_lines_grow_as_the_car_gathers_speed() -> void:
	assert_eq(DentFlingView.line_m(0.0), 0.0, "nothing on the press tick")
	assert_lt(DentFlingView.line_m(0.2), DentFlingView.line_m(0.4))
	assert_eq(DentFlingView.line_m(1.0), DentFlingView.LINE_M, "the longest on landing")
