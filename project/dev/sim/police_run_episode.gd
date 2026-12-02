extends RefCounted
## wk 04 AI-07: one police episode for dev/sim/police_run.gd (and its smoke test). The real World
## + CitySystem + CityHeat, no view; at HEAT_AT the heat is forced at A as a witnessed kill does,
## then Rivet leaves A on police_run_route.gd's route: on foot at FOOT_MPS with his body on, or in
## a car at CAR_MPS with his body off and three hull points handed to traffic (set_obstacles), as
## CityVehicleWorld does. police_run_tally.gd reads the snapshot after every step.

const SCHEMA: String = "gtai.police-run/1"
const A: Vector2 = CitySystem.START
const HEAT_AT: int = 180
const FOOT_MPS: float = 6.75
const CAR_MPS: float = 12.0
const Route = preload("res://dev/sim/police_run_route.gd")
const Tally = preload("res://dev/sim/police_run_tally.gd")

var car: bool = false
var level: int = 1
var seed_value: int = 1
var world: World = null
var city: CitySystem = null
var heat: CityHeat = null
var route: Route = null
var tally: Tally = null


func _init(p_seed: int, p_car: bool, p_level: int, native: bool) -> void:
	seed_value = p_seed
	car = p_car
	level = p_level
	world = World.new()
	world.start(Events, Data, p_seed)
	city = CitySystem.new(native)
	world.add_system(city)
	city.steer_by_input = false
	city.focus = A
	city.target = A
	heat = CityHeat.new(city)
	world.add_system(heat)
	if car:
		city.body.on = false
	route = Route.new(city.sim, world.context().rng.stream(&"police_run"), car)
	tally = Tally.new(heat.tune.sim_tune[SimConst.PT_CAR_STOP_M])


## Steps `ticks` ticks (the heat is raised on HEAT_AT) and returns the episode's record.
func run(ticks: int) -> Dictionary:
	var loop: SimLoop = world.loop()
	for tick: int in ticks:
		if tick == HEAT_AT:
			_raise()
		var hot: bool = tick >= HEAT_AT
		if hot and route.ok:
			var p: Vector2 = route.advance((CAR_MPS if car else FOOT_MPS) * SimClock.TICK_DT)
			city.focus = p
			city.target = p
			if car:
				city.sim.set_obstacles(hull(p, route.head))
		loop.step()
		tally.sample(tick, hot, city.target, heat, city.sim.snapshot())
	var out: Dictionary = {
		"schema": SCHEMA,
		"mode": "car" if car else "foot",
		"heat": level,
		"seed": seed_value,
		"ticks": ticks,
		"backend": "native" if city.sim is CitySimNative else "ref",
		"route_ok": route.ok,
		"final_level": heat.meter.level,
	}
	out.merge(tally.to_dict())
	out["rounds_stopped"] = city.sim.get_counters()[SimConst.CN_BODY_STOPS]  # wk 04 AI-08
	world.free()
	return out


## What a witnessed kill at A does (CityHeat.step: level, last-seen); Rivet's route starts.
func _raise() -> void:
	heat.last_seen = A
	heat.ever_seen = true
	heat.meter.set_level(level)
	tally.last_seen_tick = HEAT_AT
	if not route.begin(A):
		Log.error("police_run", "no road tile near A")


## Nose, waist and tail circles of Rivet's car (VehicleContacts.hull_points).
static func hull(p: Vector2, head: Vector2) -> PackedFloat64Array:
	var xy: PackedFloat64Array = PackedFloat64Array()
	for i: int in 3:
		var c: Vector2 = p + head * VehicleContacts.CIRCLE_OFF * (1 - i)
		@warning_ignore("return_value_discarded")
		xy.append_array([c.x, c.y])
	return xy
