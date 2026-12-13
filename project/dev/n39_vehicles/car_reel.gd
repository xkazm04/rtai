class_name CarReel
extends Node
## n39 vehicles drive reel (dev, windowed films; before | after = --cars-n39=off | on with the
## same --car-reel=<take>): the free-roam World at the drive start (toner_room), Rivet seated in
## the parked sedan, a scripted stick (CarReelInput: the same stick on both arms, no autopilot
## braking)
## flat out west along the street, then the take's corner at the next junction:
##   corner     brake to 22 m/s, lift, full lock left until the nose points south, floor it
##   handbrake  handbrake and full lock until the nose has swung 70 degrees, floor it
##   power      brake to 19 m/s, then full lock with the throttle floored, wheel centred at the exit
##   crash      aim at the north-west block's wall at speed
##   bootleg    the handbrake held until the nose points back east, floor it
##   chase      the heat raised to 3 after a second, the autopilot round the block (no traffic);
##              chase_slow = the same at 8 / 10 m/s entries (the shipped car makes those)
##   pit        the heat raised to 2 (no roadblock), a steady 16 m/s west along the street
##              (the tail's PIT, the flank's box), then the handbrake (the pin, the crews)
## People walk; traffic only in the `traffic` take (a jam would stop a scripted corner).
## Film with Godot's --write-movie; the log ends with one `reel:` line of numbers.

const KNOWN_FLAGS: PackedStringArray = []
const FLAG: String = "--car-reel"
const WORLD: String = "res://boot/main.tscn"
const WEST: Vector2 = Vector2(800, 1034)
const SOUTH: Vector2 = Vector2(906, 1300)
const STOP: Dictionary = {"gas": 0.0, "hb": true, "until": ["never"]}
const TAKES: Dictionary[String, Array] = {
	"corner":
	[
		{"aim": WEST, "until": ["x_lt", 942.0]},
		{"aim": WEST, "gas": -1.0, "until": ["mps_lt", 22.0]},
		{"aim": WEST, "gas": 0.0, "until": ["x_lt", 927.0]},
		{"lock": -1.0, "gas": 0.0, "until": ["head", Vector2.DOWN, 0.97]},
		{"aim": SOUTH, "until": ["y_gt", 1088.0]},
		STOP,
	],
	"handbrake":
	[
		{"aim": WEST, "until": ["x_lt", 928.0]},
		{"lock": -1.0, "gas": 0.0, "hb": true, "until": ["head", Vector2.DOWN, 0.94]},
		{"aim": SOUTH, "until": ["y_gt", 1088.0]},
		STOP,
	],
	"power":
	[
		{"aim": WEST, "until": ["x_lt", 946.0]},
		{"aim": WEST, "gas": -1.0, "until": ["mps_lt", 19.0]},
		{"aim": WEST, "until": ["x_lt", 929.0]},
		{"lock": -1.0, "until": ["head", Vector2.DOWN, 0.9]},
		{"lock": 0.0, "until": ["ticks", 24.0]},
		{"aim": SOUTH, "until": ["y_gt", 1088.0]},
		STOP,
	],
	"crash":
	[
		{"aim": WEST, "until": ["x_lt", 950.0]},
		{"aim": Vector2(920, 1016), "until": ["never"]},
	],
	"traffic":
	[
		{"aim": WEST, "until": ["never"]},
	],
	"chase": [],
	"pit":
	[
		{"aim": Vector2(800, 1036), "mps": 16.0, "until": ["x_lt", 800.0]},
		STOP,
	],
	"chase_slow": [],
	"bootleg":
	[
		{"aim": WEST, "until": ["x_lt", 950.0]},
		{"lock": -1.0, "gas": 0.0, "hb": true, "until": ["head", Vector2.RIGHT, 0.9]},
		{"aim": Vector2(1200, 1038), "until": ["x_gt", 1000.0]},
		STOP,
	],
}

## The chase take: the block south of the start, left turns (drive_take's loop), entered faster,
## and the tick the heat is raised at (as a witnessed kill does).
const BLOCK: Array[Array] = [
	[Vector2(976, 1034), 12.0],
	[Vector2(970, 1044), 14.0],
	[Vector2(970, 1096), 12.0],
	[Vector2(978, 1102), 14.0],
	[Vector2(1032, 1102), 12.0],
	[Vector2(1038, 1094), 14.0],
	[Vector2(1038, 1040), 12.0],
	[Vector2(1030, 1034), 14.0],
]
const HEAT_TICK: int = 60
const HEAT_LEVEL: int = 3

var _input: CarReelInput = null


func _ready() -> void:
	var take: String = LaunchArgs.value(FLAG)
	if not TAKES.has(take):
		Log.warn("car-reel", "unknown take %s: corner" % take)
		take = "corner"
	DriveStart.place_override = "toner_room"
	if take == "chase" or take == "chase_slow":
		@warning_ignore("return_value_discarded")
		SkyN39.enter(&"city_chase")  # n39 gfx: the chase's own sky (sky_places.json), before the world
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	var world: World = main.get_node("World") as World
	var svc: VehicleService = world.vehicles
	if take != "traffic":
		for sys: WorldSystem in world.loop()._systems:
			if sys is CitySystem:
				(sys as CitySystem).spawner.targets = CityTargets.street(80, 0, 0)
	var car: VehicleBody = svc.cars.back()
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	_input = CarReelInput.new(svc, TAKES[take])
	if take == "chase" or take == "chase_slow":
		_input.loop_route(BLOCK if take == "chase" else slow_block())
	if take == "chase" or take == "chase_slow" or take == "pit":
		_input.at_tick[HEAT_TICK] = _raise_heat.bind(world, svc, 2 if take == "pit" else HEAT_LEVEL)
	world.loop().set_input(_input)
	Log.info("car-reel", "take %s, cars n39 %s" % [take, CarsN39.on()])


## The block at drive_take's entry speeds (8 and 10 m/s): slow enough for the shipped handling,
## so the before arm of a chase does not end at the first junction.
static func slow_block() -> Array[Array]:
	var rows: Array[Array] = []
	for row: Array in BLOCK:
		var entry: float = row[1]
		rows.append([row[0], entry - 4.0])
	return rows


func _raise_heat(world: World, svc: VehicleService, level: int) -> void:
	for sys: WorldSystem in world.loop()._systems:
		if sys is CityHeat and svc.driving != null:
			var heat: CityHeat = sys
			heat.last_seen = svc.driving.pos
			heat.ever_seen = true
			heat.meter.set_level(level)
			Log.info("car-reel", "heat raised to %d" % level)


func _exit_tree() -> void:
	DriveStart.place_override = ""
	if _input != null:
		Log.info("car-reel", "reel: %s" % JSON.stringify(_input.summary()))
