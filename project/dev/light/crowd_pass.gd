extends Node
## n43 light, the film of a car passing a crowd at dusk: the free-roam city at the drive start with
## a busy pavement and no traffic, Rivet at the wheel holding a town speed west along the street.
## The people's shadows swing as his headlights and the street lamps go by (--light-n43=on|off).

const WORLD: String = "res://boot/main.tscn"
const PEOPLE: int = 420
const SPEED: float = 6.0
const KERB_SIDE_M: float = 1.7
const CROWD: int = 80
const CROWD_STEP_M: float = 0.8
## Where they walk, from the car's lane: along the kerb and, on his other side, down the road.
const ROWS_M: Array[float] = [-3.4, 1.0, -3.9, -3.5, 1.5, -4.4]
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
	_queue(world, car.pos)
	var kerb: float = car.pos.y - KERB_SIDE_M
	var out: Vector2 = Vector2(car.pos.x - 22.0, kerb)
	_input = (
		CarReelInput
		. new(
			svc,
			[
				{"aim": out, "mps": SPEED, "until": ["x_lt", out.x + 4.0]},
				{"aim": Vector2(car.pos.x - 400.0, kerb), "mps": SPEED, "until": ["never"]},
			]
		)
	)
	world.loop().set_input(_input)


## A crowd along the kerb the car is about to pass, two deep, walking both ways.
func _queue(world: World, from: Vector2) -> void:
	for sys: WorldSystem in world.loop()._systems:
		if not sys is CitySystem:
			continue
		for i: int in CROWD:
			var at: Vector2 = from + Vector2(-16.0 - i * CROWD_STEP_M, ROWS_M[i % ROWS_M.size()])
			var way: int = 0 if i % 2 == 0 else 2
			var head: float = 1.0 if way == 0 else -1.0
			var spec: Array = [SimConst.K_PED, at.x, at.y, head, 0.0, i % 7, 0]
			@warning_ignore("return_value_discarded")
			(sys as CitySystem).spawner._spawn(spec + [0.7 + (i % 4) * 0.15, 0.0, way])


func _exit_tree() -> void:
	DriveStart.place_override = ""
