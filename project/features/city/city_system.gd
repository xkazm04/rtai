class_name CitySystem
extends WorldSystem
## The streamed city as one sim system (ARC-04): the bubble sim backend (native when the library
## loaded, else the GDScript reference: parity makes them interchangeable), deterministic chunk
## residency and the spawner, all stepped on the fixed tick with RNG streams from the world's
## registry, so `--replay` re-runs a city bit-identically (SIM-05). Until the player lands, the
## focus is a free camera steered by the tick's move axes.

const SIM_STREAM: StringName = &"city_sim"
const SPAWN_STREAM: StringName = &"city_spawn"
const BIKE_STREAM: StringName = &"city_bikes"
const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"
const START: Vector2 = Vector2(64.0 * 4 + 12.0, 64.0 * 4 + 14.0)
const FOCUS_SPEED: float = 25.0
const RA: float = 80.0
const RB: float = 160.0
const RIOT_R: float = 14.0

var sim: CitySimBackend = null
var residency: CityResidency = null
var spawner: CitySpawner = null
var source: ChunkSource = null
var gen: CityGen = null
## w07 VC-16 (--props-break, enable_edits): knocked street props; null = off.
var edits: CityEdits = null
## d9: the sim bike's traffic share; < 0 = the table's traffic.bike_share (boot: --bikes).
var bike_share: float = -1.0
## Where the bubble is centred, and what police pursue (the player, once it exists).
var focus: Vector2 = START
var target: Vector2 = START
## Set focus from outside (a bench or a cutscene) instead of the input axes.
var steer_by_input: bool = true
## Rivet's body at `target` (features/bodies): people part around him and are tackled; the step
## writes the resolved position back to target (and focus, when steered by input). body.on =
## false while he drives.
var body: RivetBody = null
## Microseconds spent since the last take_stats(): [residency, spawner, sim step, ticks].
var stats_us: PackedInt64Array = PackedInt64Array([0, 0, 0, 0])
var _filled: bool = false
var _prefer_native: bool = true


func _init(prefer_native: bool = true) -> void:
	_prefer_native = prefer_native


func setup(ctx: WorldContext) -> void:
	gen = CityGen.from_tables(DISTRICT, TEXTURES)
	source = ChunkSource.new(gen)
	sim = CitySimNative.best() if _prefer_native else CitySimRef.new()
	sim.init(ctx.rng.stream(SIM_STREAM).randi())
	sim.set_radii(RA, RB, RIOT_R)
	var tidy: bool = LaunchArgs.on("--traffic-n45")
	var free: bool = LaunchArgs.on("--free-spot-n45")
	sim.set_traffic(1 if tidy else 0)
	sim.set_free_spot(1 if free else 0)
	sim.set_swing_back(1 if tidy and LaunchArgs.on("--swing-back-n45") else 0)
	sim.set_city_spell(1 if LaunchArgs.on("--city-spell-n45") else 0)
	residency = CityResidency.new(source, sim, SimConst.CITY_CHUNKS)
	spawner = CitySpawner.new(sim, residency, ctx.rng.stream(SPAWN_STREAM), gen.zones)
	spawner.rb = RB
	spawner.spots = CitySpawnSpots.new(sim) if tidy or free else null
	if spawner.spots != null:
		spawner.spots.queues = tidy
	var share: float = bike_share if bike_share >= 0.0 else CitySpawner.table_bike_share()
	spawner.set_bikes(share, ctx.rng.stream(BIKE_STREAM))  # d9: its own stream, cars never move
	spawner.targets = CityTargets.street(270, 120, 10)
	body = RivetBody.new(BodyTable.load_default(), target)
	body.bind(ctx.events)


## w07 VC-16: turns knockable props on (after setup; boot's CityVehicleWorld under --props-break).
func enable_edits() -> CityEdits:
	if edits == null:
		edits = CityEdits.new(gen)
		residency.edits = edits
	return edits


func step(_tick: int, input: TickInput) -> void:
	if steer_by_input:
		var axis: Vector2 = Vector2(input.move_x, input.move_y) / TickInput.AXIS_MAX
		focus += axis * FOCUS_SPEED * SimClock.TICK_DT
		target = focus
	var t0: int = Time.get_ticks_usec()
	residency.update(focus)
	var t1: int = Time.get_ticks_usec()
	@warning_ignore("return_value_discarded")
	spawner.tick(focus, not _filled)
	_filled = true
	var t2: int = Time.get_ticks_usec()
	sim.set_body(body.spec(target))
	sim.step(SimClock.TICK_DT, focus.x, focus.y, target.x, target.y)
	body.take(sim.body_result())
	if body.on:
		target = body.pos
		if steer_by_input:
			focus = target
	stats_us[0] += t1 - t0
	stats_us[1] += t2 - t1
	stats_us[2] += Time.get_ticks_usec() - t2
	stats_us[3] += 1


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(focus.x)
	out.put_float(focus.y)
	var err: int = out.put_data(sim.snapshot().to_byte_array())
	err |= out.put_data(sim.get_counters().to_byte_array())
	assert(err == OK)
	for key: Vector2i in residency.resident_keys():
		out.put_32(key.x * 1000 + key.y)


## The timing accumulated since the last call, then zeroed (bench and dev overlay).
func take_stats() -> PackedInt64Array:
	var out: PackedInt64Array = stats_us.duplicate()
	stats_us.fill(0)
	return out
