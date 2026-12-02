extends Node
## wk 02 CL-16: the escape probe. The real World + CitySystem (native when built) + CityHeat, no
## view, headless. At HEAT_AT a witnessed kill at A is forced (heat_cost's plan: last seen A,
## the level set; with --heat-ladder=on the points at that level's threshold), then Rivet goes
## one of three ways: `hide` stands 20 m from A (inside the zone), `walk` leaves at 4 m/s,
## `drive` at 15 m/s along the road graph (heat_escape_route.gd: the farthest reachable road from
## A, leg by leg); `dash` is the first probe's straight 15 m/s line through the city.
## Per script x level (1-3) x seed: seconds to heat 0 (capped at CAP_S),
## re-sightings (unseen -> seen) and the most cops engaged. --heat-ladder / --heat-zone are
## registry flags (off = n18's flat drain, the before). Writes <out>.json (gtai.heat-escape/1).
## Usage: node tools/dev/run.mjs heat_escape --out=<abs, no ext> [--seeds=5] [--peds=150]
##   [--heat-ladder=on --heat-zone=on]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seeds", "--peds"]
const RUN_TICKS: int = 10
const A: Vector2 = CitySystem.START
const HEAT_AT: int = 120
const CAP_S: float = 180.0
const SCRIPTS: Dictionary[String, float] = {"hide": 0.0, "walk": 4.0, "drive": 15.0, "dash": 15.0}
const Route = preload("res://dev/sim/heat_escape_route.gd")
const HIDE_OFFSET: Vector2 = Vector2(14.0, 14.0)  # 19.8 m from A
const HEADING: Vector2 = Vector2(0.0, 1.0)

var _out: String = ""
var _seeds: int = 5
var _peds: int = 150
var _route: Route = null


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse(OS.get_cmdline_user_args())  # dev/: own flags
	_out = args.text("--out")
	_seeds = maxi(1, args.text("--seeds", "5").to_int())
	_peds = maxi(0, args.text("--peds", "150").to_int())
	if _out.is_empty():
		Log.error("heat_escape", "needs --out=<abs path, no ext>")
		get_tree().quit(2)
		return
	var rows: Array = []
	for script: String in SCRIPTS:
		for level: int in [1, 2, 3]:
			for seed_value: int in range(1, _seeds + 1):
				rows.append(run_one(script, level, seed_value))
	var doc: Dictionary = {
		"schema": "gtai.heat-escape/1",
		"ladder": HeatLadder.on(),
		"zone": HeatZone.on(),
		"peds": _peds,
		"cap_s": CAP_S,
		"rows": rows,
	}
	var f: FileAccess = FileAccess.open(_out + ".json", FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(doc, " ", true))
	Log.info("heat_escape", "%d rows -> %s.json" % [rows.size(), _out])
	get_tree().quit(0 if ok else 1)


func run_one(script: String, level: int, seed_value: int) -> Dictionary:
	var world: World = World.new()
	world.start(Events, Data, seed_value)
	var city: CitySystem = CitySystem.new(true)
	world.add_system(city)
	city.steer_by_input = false
	city.focus = A
	city.target = A
	city.spawner.targets = CityTargets.street(_peds, 120, 10)
	var heat: CityHeat = CityHeat.new(city)
	world.add_system(heat)
	var row: Dictionary = {"script": script, "level": level, "seed": seed_value}
	row.merge(_measure(world, city, heat, script, level))
	world.free()
	return row


func _measure(
	world: World, city: CitySystem, heat: CityHeat, script: String, level: int
) -> Dictionary:
	var cap: int = HEAT_AT + roundi(CAP_S * SimClock.TICK_RATE)
	var was_seen: bool = true
	var resights: int = 0
	var engaged: int = 0
	var cooled: int = -1
	for tick: int in cap:
		if tick == HEAT_AT:
			_force(heat, level)
			_route = Route.new(city.sim, A, A, SCRIPTS["drive"]) if script == "drive" else null
		if tick > HEAT_AT:
			city.target = _where(script, tick - HEAT_AT)
			city.focus = city.target
		world.loop().frame(SimClock.TICK_DT)
		if tick <= HEAT_AT:
			continue
		if heat.seen and not was_seen:
			resights += 1
		was_seen = heat.seen
		engaged = maxi(engaged, city.sim.flow_stats()[SimConst.FS_ENGAGED])
		if heat.meter.level == 0:
			cooled = tick - HEAT_AT
			break
	return {
		"seconds_to_zero": cooled * SimClock.TICK_DT if cooled >= 0 else null,
		"resights": resights,
		"cops_engaged_max": engaged,
	}


func _force(heat: CityHeat, level: int) -> void:
	heat.last_seen = A
	heat.ever_seen = true
	heat.meter.set_level(level)
	if heat.ladder != null:
		heat.ladder.points = heat.ladder.level_at[level - 1]
	if heat.search != null:
		heat.search.update(A, level, heat.ladder)


func _where(script: String, ticks: int) -> Vector2:
	if script == "hide":
		return A + HIDE_OFFSET
	if _route != null:
		return _route.step(SimClock.TICK_DT)
	return A + HEADING * SCRIPTS[script] * ticks * SimClock.TICK_DT
