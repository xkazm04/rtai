extends GutTest
## n40 --squad-n40: the car boxes SquadCars works from (SquadCarBoxes): the street's parked cars
## in the walls, and a stage's still car bodies handed over as arena meta.


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.walls = ArenaWalls.new()
	var crates: Rect2 = Rect2(Vector2(9, 0), Vector2(4, 1))
	arena.walls.boxes = [Rect2(Vector2(0, 0), GauntletCars.FOOT), crates]
	arena.walls.kinds = ["cover_low", "cover_low"]
	return arena


func test_the_walls_low_car_boxes_and_no_crate_row() -> void:
	var where: SquadCarBoxes = SquadCarBoxes.new()
	where.read(_arena())
	assert_eq(where.boxes.size(), 1)


func test_a_stages_still_unseated_cars_are_boxes_too() -> void:
	var arena: CombatArena = _arena()
	var svc: VehicleService = VehicleService.new()
	var still: VehicleBody = VehicleBody.new(1, null, Vector2(20, 5), Vector2.UP)
	var moving: VehicleBody = VehicleBody.new(2, null, Vector2(30, 5), Vector2.RIGHT)
	moving.vel = Vector2(6, 0)
	var sat: VehicleBody = VehicleBody.new(3, null, Vector2(40, 5), Vector2.RIGHT)
	sat.seated = true
	svc.cars = [still, moving, sat]
	arena.set_meta(SquadCarBoxes.META, svc)
	var where: SquadCarBoxes = SquadCarBoxes.new()
	where.read(arena)
	assert_eq(where.boxes.size(), 2, "the street's car and the still cruiser")
	var box: Rect2 = where.boxes[1]
	assert_true(box.has_point(Vector2(20, 5)))
	assert_gt(box.size.y, box.size.x, "a car heading north is long north-south")
	assert_true(SquadCarBoxes.is_car(box))


func test_boxes_with_no_kind_are_skipped_not_an_error() -> void:
	var arena: CombatArena = _arena()
	arena.walls.boxes.append(Rect2(Vector2(30, 0), GauntletCars.FOOT))  # a boss stage's solid, no kind
	var where: SquadCarBoxes = SquadCarBoxes.new()
	where.read(arena)
	assert_eq(where.boxes.size(), 1, "only the kinded street car")
