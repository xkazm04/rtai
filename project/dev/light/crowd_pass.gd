extends Node
## n43 light, the film of a car passing a crowd at dusk: the free-roam city at the drive start with
## a busy pavement and no traffic, Rivet at the wheel holding a town speed west along the street.
## The people's shadows swing as his headlights and the street lamps go by (--light-n43=on|off).

const WORLD: String = "res://boot/main.tscn"
const PEOPLE: int = 420
const SPEED: float = 7.0
const NEEDS_WINDOW: bool = true

var _input: CarReelInput = null


func _ready() -> void:
	DriveStart.place_override = "toner_room"
	@warning_ignore("return_value_discarded")
	SkyN39.enter(&"city_chase")  # the dusk place, before the world
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	var world: World = main.get_node("World") as World
	for sys: WorldSystem in world.loop()._systems:
		if sys is CitySystem:
			(sys as CitySystem).spawner.targets = CityTargets.street(PEOPLE, 0, 0)
	var svc: VehicleService = world.vehicles
	var car: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var kerb: Vector2 = Vector2(700, car.pos.y - 2.0)
	_input = CarReelInput.new(svc, [{"aim": kerb, "mps": SPEED, "until": ["never"]}])
	world.loop().set_input(_input)


func _exit_tree() -> void:
	DriveStart.place_override = ""
