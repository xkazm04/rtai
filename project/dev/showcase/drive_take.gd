extends Node
## w07 VC-09/VC-10 drive take (dev, windowed films for owner Calls 4-6): the free-roam World at the
## drive start (toner_room), Rivet seated in the parked sedan, VehicleAutopilot driving a left-turn
## loop round the block south of it (four junction turns, 8 m/s entries) until --quit-after. The
## camera, handling and steering come from their own flags (--car-cam, --car-handling,
## --car-steer); film it with Godot's --write-movie. People walk, traffic is off (a jam would
## stop the scripted loop).

const KNOWN_FLAGS: PackedStringArray = []
const WORLD: String = "res://boot/main.tscn"
## The loop's points (metres) and entry speeds round the block south of the start, left turns
## through each junction's centre tile (the lane cross; its corner tiles are kerb and walk), lanes
## kept right: west on y 1034, south on x 970, east on y 1102, north on x 1038.
const ROUTE: Array[Array] = [
	[Vector2(976, 1034), 8.0],
	[Vector2(970, 1044), 10.0],
	[Vector2(970, 1096), 8.0],
	[Vector2(978, 1102), 10.0],
	[Vector2(1032, 1102), 8.0],
	[Vector2(1038, 1094), 10.0],
	[Vector2(1038, 1040), 8.0],
	[Vector2(1030, 1034), 10.0],
]


class TakeInput:
	extends InputSource
	var pilot: VehicleAutopilot
	var service: VehicleService

	func sample(_tick: int) -> TickInput:
		if service.driving == null:
			return TickInput.new()
		return pilot.input_for(service.driving)


func _ready() -> void:
	DriveStart.place_override = "toner_room"
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	var world: World = main.get_node("World") as World
	var svc: VehicleService = world.vehicles
	for sys: WorldSystem in world.loop()._systems:
		if sys is CitySystem:  # people, no traffic: a jam would stop the scripted loop
			(sys as CitySystem).spawner.targets = CityTargets.street(80, 0, 0)
	var car: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var input: TakeInput = TakeInput.new()
	input.service = svc
	input.pilot = VehicleAutopilot.new()
	input.pilot.screen = VehicleControls.screen_on()
	for row: Array in ROUTE:
		var at: Vector2 = row[0]
		var entry: float = row[1]
		input.pilot.add(at, entry)
	world.loop().set_input(input)
	Log.info("drive-take", "seated in car %d at %s" % [car.id, car.pos])


func _exit_tree() -> void:
	DriveStart.place_override = ""
