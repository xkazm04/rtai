extends Node
## n45 car-manners (dev, headless): Rivet on foot in the road of each of ten streets
## (MannersStreets), the free-roam World as it is launched, traffic braking for him or not
## (`--yield-arms=off,on`, both in one engine): YieldHands plays
## `--yield-takes=stand,cross,run,fight` (fight: wanted 2 from the first second), YieldTally
## counts.
## Usage: node tools/dev/run.mjs yield_probe --yield-out=<abs .json> [--yield-seeds=1]
##   [--yield-streets=0,..9] [--yield-seconds=40] [--yield-takes=stand] [--yield-arms=off,on]

const KNOWN_FLAGS: PackedStringArray = [
	"--yield-out",
	"--yield-seeds",
	"--yield-streets",
	"--yield-seconds",
	"--yield-takes",
	"--yield-arms",
]
const ALL: String = "0,1,2,3,4,5,6,7,8,9"
const RAISE_TICK: int = 60

var _args: ArenaArgs = null
var _city: CitySystem = null
var _heat: CityHeat = null
var _stage: RoamStage = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var rows: Array[Dictionary] = []
	for take: String in _args.text("--yield-takes", "stand").split(","):
		for s: String in _args.text("--yield-seeds", "1").split(","):
			for k: String in _args.text("--yield-streets", ALL).split(","):
				for arm: String in _args.text("--yield-arms", "off,on").split(","):
					var row: Dictionary = _one(int(s), int(k), take, arm == "on")
					row.merge({"take": take, "arm": arm, "seed": int(s), "street": int(k)})
					rows.append(row)
	var f: FileAccess = FileAccess.open(_args.text("--yield-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(seed_value: int, street: int, take: String, on: bool) -> Dictionary:
	var world: World = _world(seed_value)
	var cars: CityVehicleWorld = world.vehicles.world
	cars.yield_to_rivet = on
	var mark: Vector2 = MannersStreets.spot(_city, street)
	_put(mark)
	var hands: YieldHands = YieldHands.new(_stage, mark, take)
	world.loop().set_input(hands)
	var tally: YieldTally = YieldTally.new()
	var hurt: Callable = func(h: Fighter, n: float, w: StringName, _at: Vector2, _k: float) -> void:
		tally.on_damaged(h, n, w, _stage.arena.rivet)
	assert(Events.rivet_knocked.connect(tally.on_knock) == OK)
	assert(_stage.arena.damaged.connect(hurt) == OK)
	for tick: int in roundi(_args.number("--yield-seconds", 40.0) * SimClock.TICK_RATE):
		if take == "fight" and tick == RAISE_TICK:
			_heat.last_seen = _city.target
			_heat.ever_seen = true
			_heat.meter.set_level(2)
		world.loop().step()
		if tick % YieldTally.EVERY == 0:
			tally.see(_city.sim.snapshot(), _stage.arena.rivet.pos, mark)
	Events.rivet_knocked.disconnect(tally.on_knock)
	var out: Dictionary = tally.to_dict()
	out["at"] = [mark.x, mark.y]
	out["deaths"] = _stage.deaths
	out["kills"] = _stage.arena.kills
	out["police_cars"] = _heat.dispatch.sent
	out["bot_s"] = snappedf(hands._fight.bot_ticks * SimClock.TICK_DT, 0.1)
	remove_child(world)
	world.free()
	return out


func _world(seed_value: int) -> World:
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value)
	add_child(world)
	world._register_features(false)
	for sys: WorldSystem in world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_heat = sys as CityHeat if sys is CityHeat else _heat
		_stage = sys as RoamStage if sys is RoamStage else _stage
	return world


## Rivet on his mark, and where he wakes when he is beaten.
func _put(mark: Vector2) -> void:
	_city.focus = mark
	_city.target = mark
	_city.body.pos = mark
	_stage.arena.rivet.pos = mark
	_stage.home = mark
