extends Node
## n45 city-spell (dev, headless): the free-roam World as it is launched; Rivet walks through each
## street (SpellStreets, SpellWalk) or stands there (20 to 24), nobody is after him; SpellEyes names
## what a player would laugh at. Written after every street.
## Usage: node tools/dev/run.mjs spell_probe --spell-out=<abs .json> [--spell-streets=0,1,..24]
##   [--spell-seed=1] [--spell-seconds=180] [--spell-stand=60]

const KNOWN_FLAGS: PackedStringArray = [
	"--spell-out", "--spell-streets", "--spell-seed", "--spell-seconds", "--spell-stand"
]
const ALL: String = "0,1,2,3,4,5,6,7,8,9"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var rows: Array[Dictionary] = []
	var ok: bool = false
	for k: String in args.text("--spell-streets", ALL).split(","):
		var stands: bool = int(k) >= 20
		var secs: float = args.number("--spell-seconds", 180.0)
		if stands:
			secs = args.number("--spell-stand", 60.0)
		rows.append(_one(roundi(args.number("--spell-seed", 1.0)), int(k), secs))
		var f: FileAccess = FileAccess.open(args.text("--spell-out"), FileAccess.WRITE)
		ok = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int, street: int, secs: float) -> Dictionary:
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value + street * 100)
	add_child(world)
	world._register_features(false)
	var city: CitySystem = null
	var stage: RoamStage = null
	var heat: CityHeat = null
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		stage = sys as RoamStage if sys is RoamStage else stage
		heat = sys as CityHeat if sys is CityHeat else heat
	var at: Vector2 = SpellStreets.start(city, street)
	put(city, stage, at)
	var walk: SpellWalk = SpellWalk.new(stage, city, seed_value + street)
	walk.walks = street < 20
	world.loop().set_input(walk)
	var eyes: SpellEyes = SpellEyes.new(city, world)
	var wanted: float = 0.0
	var way: float = 0.0
	var was: Vector2 = at
	for tick: int in roundi(secs * SimClock.TICK_RATE):
		world.loop().step()
		if tick % SpellEyes.EVERY == 0:
			eyes.see(tick)
			way += was.distance_to(city.focus)
			was = city.focus
			wanted += SpellEyes.DT if heat.meter.level > 0 else 0.0
	var out: Dictionary = eyes.to_dict()
	out.merge({"street": street, "seed": seed_value, "start": [at.x, at.y], "secs": secs})
	out["walked_m"] = snappedf(way, 1.0)
	out["wanted_s"] = snappedf(wanted, 0.1)
	out["deaths"] = stage.deaths
	out["killed"] = city.sim.get_counters()[SimConst.CN_KILLED]  # in the whole bubble
	out["hash"] = world.loop().state_hash()
	remove_child(world)
	world.free()
	return out


## Rivet there, and where he wakes when he is beaten.
static func put(city: CitySystem, stage: RoamStage, at: Vector2) -> void:
	city.focus = at
	city.target = at
	city.body.pos = at
	stage.arena.rivet.pos = at
	stage.home = at
