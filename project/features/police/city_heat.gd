class_name CityHeat
extends WorldSystem
## n18 police item 2: heat in the streamed city (the sandbox boot). A sim foot cop SEES Rivet when
## he is within the heat table's sight_m and the cell map gives a clear line (CitySimBackend.sight,
## the same sense the cop's straight steer uses). Violence this tick (a person killed by Rivet's car
## or by Rivet) while a cop sees him raises heat one level; out of every cop's sight it drains as
## HeatMeter does on quest 1. The level and the last-seen point go to the sim (set_heat) each tick.
## Register after CitySystem and VehicleService so their tick's events and positions are in.

## The city this heat watches (its sim and Rivet's position, `target`).
var city: CitySystem = null
var meter: HeatMeter = null
## The heat table's city block (drain, the ladder's counts and times, living_police).
var tune: CityHeatTune = null
## The foot patrol the ladder sends (the street targets keep none).
var patrol: CityPatrol = null
## Heat 2-3: police cars sent to the last-seen point.
var dispatch: CityDispatch = null
## Heat 3: cruisers parked across the road ahead of Rivet.
var roadblock: CityRoadblock = null
## n45 (--block-men-n45): what a roadblock's officers do when he comes; null = off, and on quest 1.
var block_men: BlockMen = null
## n45 (--foot-hunt-n45): the officers after him on foot; null = off, and on quest 1.
var foot_hunt: FootHunt = null
var picture: CityPicture = null  ## n45 (--in-picture-n45): what the camera shows; null = off.
var seen: bool = false  ## A sim cop sees Rivet this tick.
var held: bool = false  ## Seen, or foot_hunt's officers keep him in sight: the level does not cool.
## Where a cop last saw Rivet (the investigate point); valid once `ever_seen`.
var last_seen: Vector2 = Vector2.ZERO
var ever_seen: bool = false
## Quest 1 (item 6): the stage's own HeatMeter (stepped and raised by the stage) sets the level and
## this only forwards it to the sim; null = the city's own meter (the sandbox).
var quest_meter: HeatMeter = null
## Quest 1: the stage saw Rivet this tick (its patrols and fighters), set by the stage.
var stage_seen: bool = false
## Quest 1: Rivet is in a hide spot (the stage's hidden_in): the sim hears heat 0 (its cops walk on
## and hold fire; the sim's sight knows no hides), the stage's meter keeps its level.
var stage_hidden: bool = false
## n39 --cars-n39: true when a hunting police car has Rivet in sight (boot wires it; unset = no).
var also_seen: Callable = Callable()
var hold_fire: HoldFire = HoldFire.new()  # n45 (--chase-bites-n45), at his stopped car
## Wall time this system's steps took, us (item 7's cost probe, dev/sim/heat_cost.gd).
var cost_us: int = 0
## wk 02 CL-15/CL-16 (sandbox only): crime points and the search zone; null when their flag is off.
var ladder: HeatLadder = null
var search: HeatZone = null
var _violence: int = 0
var _crimes: Array[StringName] = []


func _init(p_city: CitySystem) -> void:
	city = p_city


## Quest 1's mount (the slice boot): sim police answer the stage's heat. Null when heat.json
## city.quest1 is false (the quest's sim keeps its pre-n18 police). Register after the city.
static func mount_quest(world: World, p_city: CitySystem, stage_meter: HeatMeter) -> CityHeat:
	if not CityHeatTune.load_table().quest1:
		return null
	var h: CityHeat = CityHeat.new(p_city)
	h.quest_meter = stage_meter
	world.add_system(h)
	return h


func setup(ctx: WorldContext) -> void:
	tune = CityHeatTune.load_table()
	meter = quest_meter if quest_meter != null else HeatMeter.new(ctx.events)
	city.sim.set_police(tune.sim_tune)
	var cops: int = tune.patrol_cops
	if quest_meter != null:
		cops = tune.quest1_patrol_cops
		last_seen = city.target  # the quest opens on an alarm where Rivet stands
		ever_seen = true
	else:
		meter.drain_ticks = tune.drain_ticks
		ladder = HeatLadder.shipped() if HeatLadder.on() else null
		search = HeatZone.new() if ladder != null and HeatZone.on() else null
	patrol = CityPatrol.new(ctx.rng.stream(CityPatrol.STREAM), cops)
	dispatch = CityDispatch.new(ctx.rng.stream(CityDispatch.STREAM))
	dispatch.cars = tune.quest1_cars if quest_meter != null else tune.cars
	dispatch.delay_ticks = tune.car_delay_ticks
	dispatch.ring_m = tune.car_ring_m
	roadblock = CityRoadblock.new()
	roadblock.cars = tune.roadblock_cars
	roadblock.delay_ticks = tune.roadblock_delay_ticks
	roadblock.ahead_m = tune.roadblock_ahead_m
	roadblock.past_m = tune.roadblock_past_m
	roadblock.follow = CityCordon.shipped()  # n39 --squad-tactics (null = off)
	dispatch.cordon = roadblock.follow
	if quest_meter == null and CruiserRoom.on():  # n45; quest 1's blocks stay as they are
		roadblock.apart_m = CityRoadblock.APART_M
		dispatch.clear_m = CityDispatch.CLEAR_M
	if quest_meter == null and roadblock.follow != null and BlockMen.on():
		block_men = BlockMen.new(tune.sim_tune, tune.aim_s)
		roadblock.follow.men = block_men
	picture = CityPicture.shipped() if quest_meter == null else null
	if quest_meter == null and FootHunt.on():
		foot_hunt = FootHunt.new()
	@warning_ignore("return_value_discarded")
	ctx.events.pedestrian_struck.connect(_on_struck)
	@warning_ignore("return_value_discarded")
	ctx.events.actor_killed.connect(_on_killed)
	@warning_ignore("return_value_discarded")
	ctx.events.vehicle_hijacked.connect(func(_k: StringName) -> void: _crime(&"hijack_seen"))


func step(tick: int, _input: TickInput) -> void:
	var t0: int = Time.get_ticks_usec()
	_step(tick)
	cost_us += Time.get_ticks_usec() - t0


func _step(tick: int) -> void:
	if quest_meter != null:
		seen = stage_seen  # the stage's sight (hides; --sim-police adds the sim cops' there)
	else:
		seen = cop_sees(city.sim, city.target, meter.sight_m)
		seen = seen or (also_seen.is_valid() and also_seen.call() == true)
	held = seen
	if foot_hunt != null and foot_hunt.step(city, meter.level, tick):
		held = true  # n45: a man they fire at is not out of sight
	if held:
		last_seen = city.target
		ever_seen = true
	if quest_meter == null and ladder != null:
		_ladder_step()
	elif quest_meter == null:
		if _violence > 0 and seen:
			meter.raise_by(1)
		meter.step(held)
	_violence = 0
	_crimes.clear()
	var heard: int = 0 if stage_hidden else meter.level
	city.sim.set_heat(heard if tune.living else -1, last_seen.x, last_seen.y)
	@warning_ignore("return_value_discarded")
	patrol.tick(city.sim, city.focus)
	var lv: int = heard if tune.living else 0
	if roadblock.follow != null:
		roadblock.follow.note(lv, roadblock.heading(), seen)
	@warning_ignore("return_value_discarded")
	dispatch.step(city.sim, tick, lv, last_seen, city.focus)
	if block_men != null:
		roadblock.follow.seated = city.body != null and not city.body.on
		block_men.step(city.sim, lv, city.target)
	hold_fire.step(city.sim, tune, block_men, city.target)
	if picture != null:
		picture.step(city.sim, city.target, city.body != null and not city.body.on)
	@warning_ignore("return_value_discarded")
	roadblock.step(city.sim, tick, lv, city.target)


## Violence from outside the sim's own events (a shot Rivet fired, later sources).
func witness_violence() -> void:
	_violence += 1
	_crime(&"shot_seen")


## wk 02 CL-16: the search zone for area 04 (search) and 06 (a HUD cue): {centre, radius_m,
## level}; {} when the zone is off.
func zone() -> Dictionary:
	return search.to_dict() if search != null else {}


func _ladder_step() -> void:
	if seen:
		for crime: StringName in _crimes:
			ladder.report(meter, crime)
	if search != null and (seen or search.level != meter.level):
		search.update(last_seen, meter.level, ladder)
	ladder.step(meter, held, search != null and search.contains(city.target))
	if search != null:
		search.update(search.centre, meter.level, ladder)


func _crime(crime: StringName) -> void:
	if ladder != null:
		_crimes.append(crime)


## The sim kind of slot `slot` (SimConst.K_*), or -1 when it is not live.
func _kind_of(slot: int) -> int:
	var snap: PackedFloat64Array = city.sim.snapshot()
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		if int(snap[r]) == slot:
			return int(snap[r + 1])
		r += SimConst.SNAP_STRIDE
	return -1


## True when a live sim foot cop stands within r of `at` with a clear line on the cell map (the
## sim answers it: no snapshot copy, n18 item 7).
static func cop_sees(sim: CitySimBackend, at: Vector2, r: float) -> bool:
	return sim.cop_sees(at.x, at.y, r)


func write_state(out: StreamPeerBuffer) -> void:
	meter.write_state(out)
	dispatch.write_state(out)
	roadblock.write_state(out)
	if picture != null:
		picture.write_state(out)
	out.put_8(1 if ever_seen else 0)
	out.put_double(last_seen.x)
	out.put_double(last_seen.y)
	if ladder != null:
		ladder.write_state(out)
	if block_men != null:
		block_men.write_state(out)
	if foot_hunt != null:
		foot_hunt.write_state(out)


func _on_struck(victim_id: int, killed: bool) -> void:
	if killed:
		_violence += 1
	if ladder != null:
		var cop: bool = killed and _kind_of(victim_id) == SimConst.K_COP
		_crime(&"cop_killed" if cop else (&"ped_killed" if killed else &"ped_struck"))


func _on_killed(killer_id: int, victim_id: int, _kind: StringName) -> void:
	if killer_id == RivetBody.RIVET_ACTOR_ID:
		_violence += 1
		if ladder != null:
			var cop: bool = _kind_of(victim_id) == SimConst.K_COP
			_crime(&"cop_killed" if cop else &"ped_killed")
