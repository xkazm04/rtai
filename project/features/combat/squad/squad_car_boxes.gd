class_name SquadCarBoxes
extends RefCounted
## n40 squad: where the parked cars stand, for SquadCars. The gauntlet's street cars are low cover
## boxes of a car's footprint in the arena walls (GauntletCars). A stage whose cars are vehicle
## bodies (the free-roam fight pocket) may hand its VehicleService to the arena as the meta META:
## then every car of it that stands still with nobody seated is a box as well, read each tick.

const META: StringName = &"n40_squad_cars"
## A wreck can stay physically solid. The squad still abandons that post.
const STREET: StringName = &"n41_parked_cars"
const STILL_MPS: float = 0.3

var boxes: Array[Rect2] = []
var _static: Array[Rect2] = []
var _walls: ArenaWalls = null
var _count: int = -1


## A box with a parked car's footprint, either way round.
static func is_car(box: Rect2) -> bool:
	var foot: Vector2 = GauntletCars.FOOT
	return box.size.is_equal_approx(foot) or box.size.is_equal_approx(Vector2(foot.y, foot.x))


## The box of a car body at `at` heading `head` (the footprint along its longer axis).
static func of(at: Vector2, head: Vector2) -> Rect2:
	var foot: Vector2 = GauntletCars.FOOT
	var size: Vector2 = foot if absf(head.x) >= absf(head.y) else Vector2(foot.y, foot.x)
	return Rect2(at - size * 0.5, size)


func read(arena: CombatArena, check_live: bool = false) -> void:
	if check_live:
		_walls = null  # a replacement row need not change the box count
		_static = []
	_read_walls(arena.walls)
	if check_live and arena.has_meta(STREET):
		var parked: VehicleService = arena.get_meta(STREET)
		boxes = []
		for car: VehicleBody in parked.cars:
			if car.state == VehicleBody.State.WRECK or car.soul_hijacked or car.seated:
				continue
			var box: Rect2 = of(car.pos, car.head)
			if _static.has(box):
				boxes.append(box)
		return
	var held: Variant = arena.get_meta(META) if arena.has_meta(META) else null
	var svc: VehicleService = held if held is VehicleService else null
	if svc == null:
		boxes = _static
		return
	boxes = _static.duplicate()
	for car: VehicleBody in svc.cars:
		if check_live and (car.state == VehicleBody.State.WRECK or car.soul_hijacked):
			continue
		if not car.seated and car.vel.length() <= STILL_MPS:
			boxes.append(of(car.pos, car.head))


func _read_walls(w: ArenaWalls) -> void:
	if w == _walls and (w == null or w.boxes.size() == _count):
		return
	_walls = w
	_count = w.boxes.size() if w != null else -1
	_static = []
	if w == null:
		return
	for i: int in w.boxes.size():
		# A boss stage appends solids to boxes with no kind (boss_hook, krump_landing): unknown.
		if i < w.kinds.size() and w.kinds[i] == "cover_low" and is_car(w.boxes[i]):
			_static.append(w.boxes[i])
