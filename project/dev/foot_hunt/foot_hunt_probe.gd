extends Node
## n45 foot-hunt (dev, headless): Rivet wanted 1 to 3 and on foot in the free-roam World as it is
## launched, one hunt a street (SpellStreets 0 to 14 and 20 to 24, ten new ones 30 to 39), and what
## the officers who see him do (FootHuntTally). Written after every hunt.
## Street 101 to 199: roam_probe's chase from the toner room at wanted 2, seed 1 to 99 (look-whole's
## heap is 102).
## Usage: node tools/dev/run.mjs foot_hunt_probe --hunt-out=<abs .json> [--hunt-streets=0,1,..39]
##   [--hunt-seconds=60] [--hunt-seed=1] [--hunt-arms=off,on] [--hunt-watch=on]

const KNOWN_FLAGS: PackedStringArray = [
	"--hunt-out", "--hunt-streets", "--hunt-seconds", "--hunt-seed", "--hunt-arms", "--hunt-watch"
]
const ALL: String = "0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,20,21,22,23,24"
const SWITCH: String = "--foot-hunt-n45"
const DOOR: int = 100
const NEW: Array[Vector2] = [
	Vector2(480, 480),
	Vector2(900, 620),
	Vector2(1400, 700),
	Vector2(1900, 300),
	Vector2(700, 1050),
	Vector2(1300, 1100),
	Vector2(1850, 1300),
	Vector2(560, 1750),
	Vector2(1250, 1750),
	Vector2(1850, 1750),
]

var _args: ArenaArgs = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var now: String = "on" if LaunchArgs.on(SWITCH) else "off"
	var rows: Array[Dictionary] = []
	var ok: bool = false
	for k: String in _args.text("--hunt-streets", ALL).split(","):
		for arm: String in _args.text("--hunt-arms", now).split(","):
			LaunchArgs.parse(given + PackedStringArray([SWITCH + "=" + arm]))
			rows.append(_one(int(k)))
			rows[-1]["arm"] = arm
			var f: FileAccess = FileAccess.open(_args.text("--hunt-out"), FileAccess.WRITE)
			ok = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _one(street: int) -> Dictionary:
	var door: bool = street > DOOR
	var seed_value: int = roundi(_args.number("--hunt-seed", 1.0)) + street * 100
	seed_value = street - DOOR if door else seed_value
	DriveStart.place_override = "toner_room" if door else ""
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value)
	add_child(world)
	world._register_features(false)
	var tally: FootHuntTally = FootHuntTally.new()
	tally.find(world)
	tally.watch = _args.text("--hunt-watch", "off") == "on"
	var at: Vector2 = tally.city.target if door else _start(tally.city, street)
	if door:
		tally.city.spawner.targets = CityTargets.street(80, 0, 0)
	else:
		_put(tally.city, tally.stage, at)
	var hand: FootHuntHand = FootHuntHand.new(
		tally.stage, tally.stage.pilot.actions, &"average", false
	)
	hand.take = "chase"
	hand.way = 1 if street % 2 == 0 else -1
	hand.door = door
	var wanted: int = 2 if door else 1 + street % 3
	world.loop().set_input(hand)
	var out: Dictionary = _play(world, tally, Vector2i(0 if door else hand.START_TICK, wanted))
	out.merge(tally.to_dict())
	out.merge({"street": street, "wanted": wanted, "start": [at.x, at.y]})
	world.loop().set_input(InputSource.new())
	remove_child(world)
	world.free()
	DriveStart.place_override = ""
	return out


## The hunt itself, wanted `raise`.y from tick `raise`.x on.
func _play(world: World, tally: FootHuntTally, raise: Vector2i) -> Dictionary:
	var hashes: PackedStringArray = []
	var took: int = 0
	var ticks: int = roundi(_args.number("--hunt-seconds", 60.0) * SimClock.TICK_RATE)
	for tick: int in ticks:
		if tick == raise.x:
			_raise(tally.heat, tally.city, raise.y)
		var t0: int = Time.get_ticks_usec()
		world.loop().step()
		took += Time.get_ticks_usec() - t0
		tally.see(tick)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			hashes.append(world.loop().state_hash())
	return {
		"step_us": roundi(took / float(ticks)),
		"course": " ".join(hashes).sha256_text(),
	}


static func _start(city: CitySystem, street: int) -> Vector2:
	if street < 30:
		return SpellStreets.start(city, street)
	var want: Vector2 = NEW[street - 30]
	city.focus = want
	city.target = want
	city.residency.update(want)
	return SpellStreets._pavement(city, want, false)


static func _put(city: CitySystem, stage: RoamStage, at: Vector2) -> void:
	city.focus = at
	city.target = at
	city.body.pos = at
	stage.arena.rivet.pos = at
	stage.home = at


static func _raise(heat: CityHeat, city: CitySystem, level: int) -> void:
	heat.last_seen = city.target
	heat.ever_seen = true
	heat.meter.set_level(level)
