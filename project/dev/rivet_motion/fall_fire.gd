extends Node
## n45 shoot-standing (dev): a real car knocks Rivet down in free roam as it launches (drawn as a
## window draws it, without one) while his finger is on the trigger, gun after gun: how many rounds
## leave while he lies, while he is drawn getting up, and how long after he is up the first one.
## `car`: he steps off the kerb before a city car that is too near to brake. `blast`: his own car
## blows and throws him out.
## `hold` keeps the trigger down from before the knock; `tap` presses it every other tick.
## One line a fall: gun, way, hand, lying / rising / up rounds, ticks drawn down after the lying,
## ticks from drawn up to the first round (-1: none came).
## Usage: node tools/dev/run.mjs project/dev/rivet_motion/fall_fire.tscn --ff-out=<file>
##   [--ff-guns=pistol,gatling] [--ff-ways=car,blast] [--ff-hands=hold,tap]

const KNOWN_FLAGS: PackedStringArray = ["--ff-out", "--ff-guns", "--ff-ways", "--ff-hands"]
const FIXED_FPS: int = 60
const MAIN: String = "res://boot/main.tscn"
const BENCH_WORLD: Script = preload("res://dev/bench/bench_world.gd")
const Drive: GDScript = preload("res://tests/scenarios/scenario_vehicle_drive.gd")
const BACK_M: float = 24.0
const CAR_MPS: float = 12.0
## He waits this far off the car's line, and runs out when its middle is this near.
const ASIDE_M: float = 2.5
const NEAR_M: float = 8.0
## Ticks he has the gun before anything happens; how long a car may take; the ticks watched after
## the lying has ended.
const READY: int = 60
const PATIENCE: int = 300
const AFTER: int = 100

var _args: ArenaArgs = null
var _world: World = null
var _city: CitySystem = null
var _stage: RoamStage = null
var _rigs: CharacterRigs = null
var _hand: Hand = Hand.new()
var _home: Vector2 = Vector2.ZERO
var _cases: Array[PackedStringArray] = []
var _lines: PackedStringArray = []
var _last: int = -1
var _t: int = -1
var _shots: int = 0
var _slot: int = -1
var _fall: Dictionary[String, int] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	get_window().size = Vector2i(1920, 1080)  # the city culls by it
	var main: Node = (load(MAIN) as PackedScene).instantiate()
	main.get_node("World").set_script(BENCH_WORLD)
	add_child(main)
	_world = main.get_node("World") as World
	for sys: WorldSystem in _world.loop()._systems:
		_city = sys as CitySystem if sys is CitySystem else _city
		_stage = sys as RoamStage if sys is RoamStage else _stage
	_city.spawner.targets = CityTargets.street(0, 0, 0)
	_rigs = _world._roam.cast.rigs
	_hand.acts = _stage.pilot.actions
	_world.loop().set_input(_hand)
	_city.residency.update(_city.focus)
	var lane: Vector2 = Drive.call(&"_east_lane", _city)
	_home = lane + Vector2.RIGHT * 32.0
	process_priority = 200
	var guns: PackedStringArray = _args.text("--ff-guns").split(",", false)
	if guns.is_empty():
		guns = PackedStringArray(WeaponTable.shipped().weapons.keys())
	for gun: String in guns:
		for way: String in _args.text("--ff-ways", "car,blast").split(","):
			for hand: String in _args.text("--ff-hands", "hold,tap").split(","):
				_cases.append(PackedStringArray([gun, way, hand]))


func _process(_delta: float) -> void:
	var tick: int = _stage.arena.tick
	if tick == _last or _world._prewarming:
		return
	_last = tick
	if _cases.is_empty():
		_finish()
		return
	_t += 1
	var now: PackedStringArray = _cases[0]
	var gun: StringName = StringName(now[0])
	_stage.arena.rivet.hp = _stage.arena.rivet.max_hp
	if _t == 0:
		_place(gun, now[2])
	elif _t == READY:
		_strike(now[1])
	elif _t > READY:
		_watch(now)
	_shots = _fired()


func _place(gun: StringName, hand: String) -> void:
	var arena: CombatArena = _stage.arena
	_stage.service.cars.clear()
	var at: Vector2 = _home - Vector2(0.0, ASIDE_M)
	_city.focus = at
	_city.target = at
	_city.body.pos = at
	arena.rivet.pos = at
	_hand.runs = false
	_slot = -1
	arena.shots.clear()
	_stage.pilot.carry.take(gun, arena)
	_stage.pilot.carry.select(_stage.pilot.carry.slot_of(gun), arena, gun)
	_hand.taps = hand == "tap"
	_fall = {"lie": 0, "rise": 0, "up": 0, "low": 0, "first": -1, "down": -1, "end": -1}


func _strike(way: String) -> void:
	if way == "car":
		var from: Vector2 = _home - Vector2.RIGHT * BACK_M
		var spec: Array = [SimConst.K_CAR, from.x, from.y, 1.0, 0.0, 0, 0, CAR_MPS, from.y, 0]
		_slot = _city.sim.spawn(PackedFloat64Array(spec))
		return
	var svc: VehicleService = _stage.service
	var b: VehicleBody = svc.spawn_parked(&"sedan", _home, Vector2.RIGHT)
	svc.seat(b)
	svc.night.fuse.blast.fuses[b.id] = 5
	b.hp_lost = svc.rules.hp - 0.01


func _watch(now: PackedStringArray) -> void:
	var lies: bool = _city.body.on and _city.body.knocked()
	var rig: CutRig = _rigs.rig_for(_stage.arena.rivet.id)
	var fired: int = maxi(_fired() - _shots, 0)
	if lies and _fall["down"] < 0:
		_fall["down"] = _t
	if _fall["down"] < 0:
		_hand.runs = _hand.runs or _car_near()
		if _t > READY + PATIENCE:
			_line(now, "no knock")
		return
	_hand.runs = false
	if lies:
		_fall["lie"] += fired
		return
	if _fall["end"] < 0:
		_fall["end"] = _t
	if rig.dead:
		_fall["rise"] += fired
		_fall["low"] = _t - _fall["end"] + 1
	else:
		_fall["up"] += fired
		if fired > 0 and _fall["first"] < 0:
			_fall["first"] = _t - _fall["end"] - _fall["low"]
	if _t - _fall["end"] >= AFTER:
		_line(now, "%d/%d/%d low %d first %d" % _row())


func _car_near() -> bool:
	var near: PackedFloat64Array = _stage.service.world.cars_near(_home, 30.0)
	for r: int in range(0, near.size(), VehicleWorld.CAR_STRIDE):
		if int(near[r]) == _slot:
			return _home.x - near[r + 2] <= NEAR_M
	return false


func _row() -> Array:
	return [_fall["lie"], _fall["rise"], _fall["up"], _fall["low"], _fall["first"]]


func _line(now: PackedStringArray, what: String) -> void:
	@warning_ignore("return_value_discarded")
	_lines.append("%-16s %-5s %-4s %s" % [now[0], now[1], now[2], what])
	Log.info("fall_fire", _lines[-1])
	_cases.pop_front()
	_t = -1


## Rounds so far out of the gun in his hand.
func _fired() -> int:
	var gun: GunHand = _stage.arena.gun
	return gun.shots_fired if gun != null else _stage.shots_fired


func _finish() -> void:
	var file: FileAccess = FileAccess.open(_args.text("--ff-out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string("\n".join(_lines) + "\n")
	get_tree().quit(0 if ok else 1)


## The trigger, aimed east, and the run off the kerb.
class Hand:
	extends InputSource
	var acts: PlayerActions = null
	var taps: bool = false
	var runs: bool = false

	func sample(tick: int) -> TickInput:
		var buttons: int = PlayerCommand.pack_aim(Vector2.RIGHT, acts)
		if not taps or tick % 2 == 0:
			buttons |= 1 << acts.bit(&"fire")
		if runs:
			buttons |= 1 << acts.bit(&"sprint")
		return TickInput.new(buttons, 0, TickInput.AXIS_MAX if runs else 0)
