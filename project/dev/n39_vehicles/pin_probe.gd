extends Node
## n39 vehicles round 4 (dev; headless for the numbers, windowed with --write-movie for a film):
## a pinned car with a crew at the door is a fight on foot, not a "busted" state. The car reel's
## `pit` take (wanted level 2, no traffic) until a cruiser has pinned the sedan and let its crew
## out, then the player's answer, --chase-pin=stay|out|reverse (CarPinInput). Logs a `pin:` line
## every half second (seated or on foot, the car's hp, the officers within 25 m standing / aiming
## / down) and one `pin-end:` line of totals (knockdowns, rounds near him) at --chase-seconds.
## Usage: node tools/dev/run.mjs project/dev/n39_vehicles/pin_probe.tscn -- --n39=on
##   --chase-pin=out [--chase-seconds=30] [--chase-stop=<x m: where he stops; 800>]

const KNOWN_FLAGS: PackedStringArray = []
const WORLD: String = "res://boot/main.tscn"
const HEAT_TICK: int = 60
const LOG_TICKS: int = 30
const NEAR_M: float = 25.0

var _input: CarPinInput = null
var _world: World = null
var _city: CitySystem = null
var _args: ArenaArgs = null
var _end_tick: int = 0
var _tick: int = 0
var _down: Dictionary[int, bool] = {}
var _knocks: int = 0
var _rounds_near: int = 0
var _aim_ticks: int = 0
var _sedan: VehicleBody = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	DriveStart.place_override = "toner_room"
	var main: Node = (load(WORLD) as PackedScene).instantiate()
	add_child(main)
	_world = main.get_node("World") as World
	var svc: VehicleService = _world.vehicles
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CitySystem:
			_city = sys
	_city.spawner.targets = CityTargets.street(80, 0, 0)
	var car: VehicleBody = svc.cars.back()
	_sedan = car
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var stop_x: float = _args.number("--chase-stop", 800.0)
	_input = CarPinInput.new(svc, _city.sim, _args.text("--chase-pin", "stay"), stop_x)
	_input.reel.at_tick[HEAT_TICK] = _raise
	_world.loop().set_input(_input)
	_end_tick = roundi(_args.number("--chase-seconds", 30.0) * SimClock.TICK_RATE)
	Log.info("pin", "then %s, cars n39 %s" % [_input.then, CarsN39.on()])


func _process(_delta: float) -> void:
	if _world == null or _tick < 0 or _input.last_tick == _tick:
		return
	_tick = _input.last_tick
	_observe()
	if _tick % LOG_TICKS == 0:
		Log.info("pin", "pin: %s" % JSON.stringify(_line()))
	if _tick >= _end_tick:
		Log.info("pin", "pin-end: %s" % JSON.stringify(_totals()))
		_tick = -1
		get_tree().quit(0)


func _raise() -> void:
	var svc: VehicleService = _world.vehicles
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CityHeat and svc.driving != null:
			var heat: CityHeat = sys
			heat.last_seen = svc.driving.pos
			heat.ever_seen = true
			heat.meter.set_level(2)


## Counts the knockdowns (a cop entering M_DOWN), the ticks officers spend in a told aim and the
## rounds in the air within NEAR_M of Rivet.
func _observe() -> void:
	var snap: PackedFloat64Array = _city.sim.snapshot()
	var me: Vector2 = _world.vehicles.world.player_pos()
	var r: int = 0
	while r < snap.size():
		if snap[r] >= SimConst.SNAP_PROJ_BASE:  # a round: id, x, y
			_rounds_near += 1 if Vector2(snap[r + 1], snap[r + 2]).distance_to(me) <= NEAR_M else 0
			r += 3
			continue
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		var id: int = int(snap[r])
		var m: int = int(snap[r + 2])
		r += SimConst.SNAP_STRIDE
		if int(snap[r - SimConst.SNAP_STRIDE + 1]) != SimConst.K_COP or p.distance_to(me) > NEAR_M:
			continue
		if m == SimConst.M_DOWN and not _down.get(id, false):
			_knocks += 1
		_down[id] = m == SimConst.M_DOWN
		_aim_ticks += 1 if m == SimConst.M_AIM else 0


func _line() -> Dictionary:
	var svc: VehicleService = _world.vehicles
	var snap: PackedFloat64Array = _city.sim.snapshot()
	var me: Vector2 = svc.world.player_pos()
	var modes: Dictionary[String, int] = {"stand": 0, "aim": 0, "down": 0}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var m: int = int(snap[r + 2])
		if int(snap[r + 1]) != SimConst.K_COP or m == SimConst.M_DEAD:
			continue
		if Vector2(snap[r + 4], snap[r + 5]).distance_to(me) <= NEAR_M:
			var down: String = "down" if m == SimConst.M_DOWN else "stand"
			modes["aim" if m == SimConst.M_AIM else down] += 1
	var car: VehicleBody = _sedan
	return {
		"s": snappedf(_tick * SimClock.TICK_DT, 0.1),
		"seated": svc.driving != null,
		"me": [snappedf(me.x, 0.1), snappedf(me.y, 0.1)],
		"car_hp_lost": snappedf(car.hp_lost, 0.1),
		"car_mps": snappedf(car.speed(), 0.1),
		"cops_near": modes,
		"crew_out": svc.night.pursuit.crew.out if svc.night != null else 0,
		"heat": _heat_level(),
	}


func _heat_level() -> int:
	for sys: WorldSystem in _world.loop()._systems:
		if sys is CityHeat:
			return (sys as CityHeat).meter.level
	return -1


func _totals() -> Dictionary:
	var out: Dictionary = _line()
	out["then"] = _input.then
	out["acted_s"] = snappedf(_input.acted_at * SimClock.TICK_DT, 0.1)
	out["out_s"] = snappedf(_input.out_at * SimClock.TICK_DT, 0.1)
	out["knockdowns"] = _knocks
	out["aim_s"] = snappedf(_aim_ticks * SimClock.TICK_DT, 0.1)
	out["round_ticks_near"] = _rounds_near
	return out


func _exit_tree() -> void:
	DriveStart.place_override = ""
