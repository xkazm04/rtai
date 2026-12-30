extends Node
## n40 roam (dev; headless for the numbers, windowed or through tools/film/take.mjs for a film):
## the free-roam fight on foot under --roam-fight (or --n40=on). `--roam-take=pin`: n39's pin take
## (wanted 2, the PIT, the pin, the crew out), key 1 a second after, then the fight with the crew;
## `--roam-take=chase`: on foot at wanted 2, he runs west with the police after him, then stands
## and fights. Whenever the pocket is open the gauntlet's test player has the stick
## (`--roam-bot=<bot_profiles id>`, default average; `--roam-souls=on` lets it use the souls;
## `--roam-parry=on` times its guard against every blow winding up at him: a scripted hand).
## Logs a `roam:` line every half second and one `roam-end:` line of totals at
## --roam-seconds. With the flag off it runs n39's pin / the chase as
## before (the before of a before | after).
## Usage: node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn -- --n40=on --roam-take=pin

const KNOWN_FLAGS: PackedStringArray = []
const WORLD: String = "res://boot/main.tscn"
const HEAT_TICK: int = 60
const LOG_TICKS: int = 30

var _world: World = null
var _city: CitySystem = null
var _stage: RoamStage = null
var _input: RoamTakeInput = null
var _pin: CarPinInput = null
var _args: ArenaArgs = null
var _end_tick: int = 0
var _tick: int = 0
var _min_hp: float = INF
var _parries: int = 0
## Rivet's hp lost by weapon (what hurts him: rounds or blows).
var _hurt_by: Dictionary[String, float] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	DriveStart.place_override = "toner_room"
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	_prepare(main)
	add_child(main)
	_world = main.get_node("World") as World
	for sys: WorldSystem in _world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_stage = sys as RoamStage if sys is RoamStage else _stage
	_city.spawner.targets = CityTargets.street(80, 0, 0)
	var take: String = _args.text("--roam-take", "pin")
	var svc: VehicleService = _world.vehicles
	if take == "pin":
		var car: VehicleBody = svc.cars.back()
		@warning_ignore("return_value_discarded")
		svc.try_enter(car.pos)
		_pin = CarPinInput.new(svc, _city.sim, "out", 800.0)
		_pin.reel.at_tick[HEAT_TICK] = _raise
	if _stage != null:
		var bot: StringName = StringName(_args.text("--roam-bot", "average"))
		var souls: bool = _args.text("--roam-souls", "off") == "on"
		_input = RoamTakeInput.new(_stage, _stage.pilot.actions, bot, souls)
		_input.take = take
		_input.parry = _args.text("--roam-parry", "off") == "on"
		_input.pin = _pin
		_world.loop().set_input(_input)
	elif _pin != null:
		_world.loop().set_input(_pin)
	_end_tick = roundi(_args.number("--roam-seconds", 40.0) * SimClock.TICK_RATE)
	Log.info("roam", "take %s, roam fight %s" % [take, RoamFight.on()])
	if take == "chase":
		_raise.call_deferred()
	_listen()


## A probe's last word on the world before it enters the tree.
func _prepare(_main: Node) -> void:
	pass


func _listen() -> void:
	if _args.has("--frames"):  # n45 dead-stay: the frame log of a chase
		FightFrames.attach(self, _args, _world)
	if _stage != null:
		@warning_ignore("return_value_discarded")
		_stage.arena.kill_landed.connect(_on_kill)
		@warning_ignore("return_value_discarded")
		_stage.arena.damaged.connect(_on_damaged)
		if _stage.arena.duel != null:  # the stance book's timed parry (n39 night)
			@warning_ignore("return_value_discarded")
			_stage.arena.duel.parried.connect(_on_parried)


func _on_parried(_at: Vector2, _back: Vector2) -> void:
	_parries += 1
	Log.info("roam", "parry %d at tick %d" % [_parries, _tick])


func _on_damaged(h: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	if h == _stage.arena.rivet:
		var had: float = _hurt_by.get(String(weapon), 0.0)
		_hurt_by[String(weapon)] = snappedf(had + amount, 0.1)


func _on_kill(h: Fighter, weapon: StringName, _dir: Vector2, at: Vector2, kind: StringName) -> void:
	var what: Array = [h.archetype, weapon, kind, at, _tick]
	Log.info("roam", "kill: %s killed by %s (%s) at %s, tick %d" % what)


func _process(_delta: float) -> void:
	var now: int = _world.context().clock.tick() if _world != null else -1
	if _tick < 0 or now == _tick:
		return
	_tick = now
	if _stage != null:
		_min_hp = minf(_min_hp, _stage.arena.rivet.hp)
	if _tick % LOG_TICKS == 0:
		Log.info("roam", "roam: %s" % JSON.stringify(_line()))
	if _tick >= _end_tick:
		Log.info("roam", "roam-end: %s" % JSON.stringify(_totals()))
		_tick = -1
		get_tree().quit(0)


## Wanted 2 where Rivet is (in the car for the pin, on foot for the chase).
func _raise() -> void:
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CityHeat:
			var heat: CityHeat = sys
			heat.last_seen = _world.vehicles.world.player_pos()
			heat.ever_seen = true
			heat.meter.set_level(2)


func _line() -> Dictionary:
	var out: Dictionary = {
		"s": snappedf(_tick * SimClock.TICK_DT, 0.1),
		"seated": _world.vehicles.driving != null,
		"heat": _heat_level(),
	}
	if _stage == null:
		return out
	var arena: CombatArena = _stage.arena
	var guard: PlayerGuard = _stage.pilot.guard
	out["hp"] = snappedf(arena.rivet.hp, 0.1)
	out["me"] = [snappedf(arena.rivet.pos.x, 0.1), snappedf(arena.rivet.pos.y, 0.1)]
	out["open"] = _stage.pocket.open
	out["standing"] = (
		_stage.pocket.members().filter(func(h: Fighter) -> bool: return h.alive()).size()
	)
	out["kills"] = arena.kills
	out["deflects"] = guard.deflects if guard != null else -1
	out["blocks"] = guard.melee_blocks if guard != null else -1
	out["perfect"] = guard.perfect.landed if guard != null else -1
	out["timed"] = guard.perfect.timed if guard != null else -1
	out["deaths"] = _stage.deaths
	out["street_rounds"] = _stage.rounds.handed
	out["map_ms"] = snappedf(_stage.pocket.map_us / 1000.0, 0.1)
	out["maps"] = _stage.pocket.maps
	return out


func _heat_level() -> int:
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CityHeat:
			return (sys as CityHeat).meter.level
	return -1


func _totals() -> Dictionary:
	var out: Dictionary = _line()
	if _stage != null:
		out["pocket"] = _stage.pocket.telemetry()
		out["bot_s"] = snappedf(_input.bot_ticks * SimClock.TICK_DT, 0.1)
		out["swings"] = _stage.pilot.melee_swings
		out["min_hp"] = snappedf(_min_hp, 0.1)
		out["parries"] = _parries
		out["parry_hand"] = [_input.parry_seen, _input.parry_raised]
		out["hurt_by"] = _hurt_by
	return out


func _exit_tree() -> void:
	DriveStart.place_override = ""
