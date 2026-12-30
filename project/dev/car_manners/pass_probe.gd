extends Node
## n45 car-manners (dev, headless): a sedan stands in the lane of each of ten streets
## (MannersStreets) with the game's own traffic round it: who waits, who gets past, who meets whom
## on the wrong side (PassTally).
## Usage: node tools/dev/run.mjs pass_probe --pass-out=<abs .json> [--pass-seeds=1,2,3]
##   [--pass-streets=0,1,..9] [--pass-seconds=90] [--pass-arms=0,1: the mode of set_swing_back]
##   [--pass-twin=ref: the GDScript twin]

const KNOWN_FLAGS: PackedStringArray = [
	"--pass-out", "--pass-seeds", "--pass-streets", "--pass-seconds", "--pass-arms", "--pass-twin"
]
const ALL: String = "0,1,2,3,4,5,6,7,8,9"
const REST_M: float = 9.0

var _args: ArenaArgs = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var ok: bool = false
	var rows: Array[Dictionary] = []
	for s: String in _args.text("--pass-seeds", "1").split(","):
		for k: String in _args.text("--pass-streets", ALL).split(","):
			for arm: String in _args.text("--pass-arms", "0").split(","):
				var row: Dictionary = _one(int(s), int(k), int(arm))
				row.merge({"seed": int(s), "street": int(k), "arm": int(arm)})
				rows.append(row)
				ok = _write(rows)  # after every street: a run cut off keeps what it has
	get_tree().quit(0 if ok else 1)


func _write(rows: Array[Dictionary]) -> bool:
	var f: FileAccess = FileAccess.open(_args.text("--pass-out"), FileAccess.WRITE)
	return f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")


func _one(seed_value: int, street: int, arm: int) -> Dictionary:
	var world: World = World.new()
	world.start(Events, Data, seed_value)
	var city: CitySystem = CitySystem.new(_args.text("--pass-twin") != "ref")
	world.add_system(city)
	city.sim.set_swing_back(arm)
	var svc: VehicleService = VehicleService.new()
	world.add_system(svc)
	var vw: CityVehicleWorld = CityVehicleWorld.new(city)
	svc.world = vw
	world.add_system(CityChase.heat(city, svc))  # nobody is wanted: police cars drive as traffic
	var at: Vector2 = MannersStreets.spot(city, street)
	vw.set_focus(at + Vector2(0.0, REST_M), false)
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", at, Vector2.RIGHT)
	var tally: PassTally = PassTally.new(at)
	for tick: int in roundi(_args.number("--pass-seconds", 90.0) * SimClock.TICK_RATE):
		world.loop().step()
		if tick % PassTally.EVERY == 0:
			tally.see(city.sim.snapshot(), tick)
	var out: Dictionary = tally.to_dict()
	out["at"] = [at.x, at.y]
	out["hash"] = world.loop().state_hash()
	world.free()
	return out
