extends Node
## n45 shield-true (dev, headless): who is drawn with a shield, over chases and street fights.
## Case 1 to 99: a chase, wanted 2 (odd) or 3 (even); 1 to 50 on foot from the toner room (roam_
## probe's own), 51 to 99 at the wheel (CarChase). Case 101 on: a street fight of the gauntlet from
## wave 3. Every arm plays the same case; `course` is the state hash of every second.
## Usage: node tools/dev/run.mjs shield_probe --shield-out=<abs .json> [--shield-cases=1,2,51]
##   [--shield-arms=off,on] [--shield-seconds=40]

const KNOWN_FLAGS: PackedStringArray = [
	"--shield-out", "--shield-cases", "--shield-arms", "--shield-seconds"
]
const AT_WHEEL: int = 50
const FIGHT: int = 100

var _args: ArenaArgs = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var rows: Array[Dictionary] = []
	for part: String in _args.text("--shield-cases", "1").split(","):
		for arm: String in _args.text("--shield-arms", "off,on").split(","):
			LaunchArgs.parse(given + PackedStringArray([ShieldTrue.FLAG + "=" + arm]))
			var k: int = int(part)
			var row: Dictionary = {"case": k, "arm": arm}
			row.merge(_fight(k - FIGHT) if k > FIGHT else _chase(k))
			rows.append(row)
			Log.info("shield", JSON.stringify(row))
	var f: FileAccess = FileAccess.open(_args.text("--shield-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(rows, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _ticks() -> int:
	return roundi(_args.number("--shield-seconds", 40.0) * SimClock.TICK_RATE)


func _chase(k: int) -> Dictionary:
	var wanted: int = 2 if k % 2 == 1 else 3
	var car: CarChase = null
	var world: World = null
	if k > AT_WHEEL:
		car = CarChase.open(self, k - AT_WHEEL)
		world = car.world
	else:
		world = _on_foot(k)
	var tally: ShieldTally = ShieldTally.new()
	var stage: RoamStage = null
	var heat: CityHeat = null
	for sys: WorldSystem in world.loop()._systems:
		tally.city = sys as CitySystem if sys is CitySystem else tally.city
		stage = sys as RoamStage if sys is RoamStage else stage
		heat = sys as CityHeat if sys is CityHeat else heat
	tally.pocket = stage.pocket
	var raise: Callable = FootHuntRaise.up.bind(heat, tally.city, wanted)
	if car != null:
		car.hands.driver.at_tick[CarChase.RAISE_TICK] = raise
	else:
		_steer(world, stage)
		raise.call()
	var out: Dictionary = {"wanted": wanted, "by": "car" if car != null else "foot"}
	out["course"] = _play(world, tally, stage)
	out.merge(tally.to_dict())
	out["pockets"] = stage.pocket.opened
	tally.people.rigs.get_parent().remove_child(tally.people.rigs)
	tally.people.rigs.queue_free()
	if car != null:
		car.close()
	else:
		world.loop().set_input(InputSource.new())
		remove_child(world)
		world.free()
		DriveStart.place_override = ""
	return out


func _on_foot(seed_value: int) -> World:
	DriveStart.place_override = "toner_room"
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, seed_value)
	add_child(world)
	world._register_features(false)
	return world


func _steer(world: World, stage: RoamStage) -> void:
	stage.pocket.city.spawner.targets = CityTargets.street(80, 0, 0)
	var hand: RoamTakeInput = RoamTakeInput.new(stage, stage.pilot.actions, &"average", false)
	hand.take = "chase"
	world.loop().set_input(hand)


## The city's people as the game draws them, without a window: CityCharacters over a view that is
## never drawn, bound as RoamWorld binds them.
func _play(world: World, tally: ShieldTally, stage: RoamStage) -> String:
	var view: CityView = CityView.new()
	world.add_child(view)
	view.set_process(false)
	view.setup(tally.city)
	tally.people = CityCharacters.new(tally.city, view, world.context())
	tally.people.shields = ShieldTrue.make()
	tally.people.rivet_on_foot = false
	var hashes: PackedStringArray = []
	for tick: int in _ticks():
		world.loop().step()
		var seated: bool = stage.arena.rivet.get_meta(ArenaCarSeat.SEATED, false)
		tally.ppm = 48.0 if seated else 32.0
		view.zoom = tally.ppm / SimConst.PX_PER_M
		tally.people._before_render(tally.city.focus)
		tally.see(tick, tally.city.focus)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			hashes.append(world.loop().state_hash())
	return " ".join(hashes).sha256_text().left(16)


func _fight(seed_value: int) -> Dictionary:
	var case: WaveCase = WaveCase.new()
	case.seed = seed_value
	case.start_wave = 3
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pilot: FuzzMutant = FuzzMutant.new()
	pilot.configure(&"average", &"random", seed_value)
	var run: WavePlay = case.open(bus, data, pilot)
	run.owned = [bus, data]
	var tally: ShieldTally = ShieldTally.new()
	while run.session.tick() < _ticks() and not run.over():
		run.step()
		tally.see_fight(run.session.stage.arena)
	var out: Dictionary = {"by": "fight"}
	out.merge(tally.to_dict())
	run.close()
	return out


class FootHuntRaise:
	static func up(heat: CityHeat, city: CitySystem, level: int) -> void:
		heat.last_seen = city.target
		heat.ever_seen = true
		heat.meter.set_level(level)
