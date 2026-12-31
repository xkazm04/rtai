class_name ArenaStage
extends CollectCallStage
## The dev arena on quest 1's stage machinery, so Rivet is the real player Rivet: the same
## StagePilot (bound input, TopDownMover, aim, fire, the electroshock jab), the same CombatArena
## (shots that travel, damage, blood Events) and features/bodies, with the quest's places, patrols,
## phones and crates cleared. Stations (ArenaStations) put their dummies on the floor; telemetry
## samples every tick. No QuestSystem runs here.

const WEAPON: StringName = &"gloria"
const ROUTE_GUARDS: bool = true

var plan: ArenaPlan
var stations: ArenaStations
var targets: ArenaTargets = ArenaTargets.new()
var telemetry: ArenaTelemetry = ArenaTelemetry.new()
var walls: ArenaWalls
var pit: ArenaPit
var dodges: ArenaDodges = ArenaDodges.new()
## Other lanes' code, from their stations' `script` (ArenaHook), in station-file order.
var hooks: Array[ArenaHook] = []
var yard: YardShut = null  # n45: the edge of a boss's floor
var _options: ArenaArgs
var _shots_before: int = 0


func _init(p_plan: ArenaPlan, p_stations: ArenaStations, options: ArenaArgs = null) -> void:
	super(cleared_layout(p_plan))
	_options = options if options != null else ArenaArgs.parse()
	plan = p_plan
	stations = YardShut.dress(p_stations, p_plan, _options.text("--boss"))
	walls = ArenaWalls.from_stations(p_stations, p_plan.base)
	pit = ArenaPit.from_plan(p_plan, p_stations)


## Quest 1's layout with everything quest-only removed and Rivet at the arena hub.
static func cleared_layout(p_plan: ArenaPlan) -> StageLayout:
	var l: StageLayout = StageLayout.shipped(false)
	l.rivet_start = p_plan.rivet_start
	l.hide_at.clear()
	l.hide_r.clear()
	l.patrols.clear()
	l.phones.clear()
	l.whisper_cues.clear()
	l.line_hooks.clear()
	l.crates_count = 0
	l.crates_at = Vector2(1.0e6, 1.0e6)
	l.metal = PackedVector2Array()
	l.start_heat = 0
	return l


func setup(ctx: WorldContext) -> void:
	super.setup(ctx)
	arena.walls = walls
	if cells != null:
		pit = ArenaPit.from_plan(plan, stations, cells)
	if ROUTE_GUARDS:
		var bounds: Rect2 = pit.zone
		for area: ArenaPlan.Area in plan.areas:
			bounds = bounds.merge(area.rect)
		arena.guard_map = GuardRouteMap.new(bounds, walls.boxes, cells, arena.tuning.human.radius_m)
		var brain: String = _options.text("--enemy-brain", SquadChoice.DEFAULT_BRAIN)
		if brain in ["squad", "mixed"]:
			arena.squad_ai = SquadInPicture.squad(arena.guard_map)
			var roster: EnemyRoster = arena.squad_ai.pit.roster
			pit.mixed = brain == "mixed"
			var rules: Dictionary = plan.pit
			if cells != null and not pit.mixed:
				rules = rules.merged(plan.city_squad, true)
				if rules.has("contractor_speed_mps"):
					roster.archetype(&"contractor").speed_mps = rules["contractor_speed_mps"]
			var mix: Array = rules.get("squad_mix_full" if pit.mixed else "squad_mix", [])
			pit.squad_mix.assign(FoeMix.configure(self, _options, mix))
			var slots: float = rules.get("max_shooters", roster.max_shooters)
			roster.max_shooters = roundi(slots)
	arena.rivet.weapon = WEAPON
	var id: int = 1000
	for s: ArenaStation in stations.stations:
		for sp: ArenaStation.Spawn in s.spawns:
			if _dummy(s, sp) and _clear(plan.base + sp.at):
				@warning_ignore("return_value_discarded")
				targets.add(arena, sp, plan.base, id)
				id += 1
	targets.step(0)
	arena.metal = targets.metal_points()
	for s: ArenaStation in stations.stations:
		var hook: ArenaHook = ArenaHook.make(s)
		if hook != null:
			hooks.append(hook)
			hook.setup(self, ctx)
	yard = YardShut.enrol(self)


func step(p_tick: int, tick_input: TickInput) -> void:
	var from: Vector2 = arena.rivet.pos
	var hp: float = arena.rivet.hp
	if arena.settle != null:  # n43 hunt
		arena.settle.begin(arena.hostiles)
	RivetBlast.cull_at_tick(dodges, arena, walls, p_tick)
	super.step(p_tick, tick_input)
	if shots_fired > _shots_before:
		targets.engage(from, arena.rivet.facing, p_tick)
	targets.step(p_tick)
	if not arena.metal.is_empty():
		arena.metal = targets.metal_points()
	pit.step(arena, p_tick)
	dodges.watch(arena)
	telemetry.shots = shots_fired
	telemetry.hits = targets.total_hits() + pit.kills
	telemetry.pit_kills = pit.kills
	telemetry.pit_waves = pit.wave
	telemetry.dodges = dodges.dodges
	telemetry.deaths = deaths
	var stick: Vector2 = Vector2(tick_input.move_x, tick_input.move_y)
	var facing: Vector2 = pilot.facing() if pilot != null else arena.rivet.facing
	var lost: float = hp - arena.rivet.hp if arena.rivet.alive() else hp
	telemetry.sample(p_tick, stick, arena.rivet.pos.distance_to(from), facing, lost)
	_shots_before = shots_fired
	for hook: ArenaHook in hooks:
		hook.step(self, p_tick)
	YardShut.close(self)


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(targets.total_hits())
	out.put_32(pit.kills)
	out.put_32(pit.wave)
	for hook: ArenaHook in hooks:
		hook.write_state(out)


## Rivet and every standing hostile keep out of the arena's walls and cover.
## On the city proving block the city's buildings, props and parked cars collide too (cells).
func _collide(p: Vector2) -> Vector2:
	var r: float = arena.tuning.rivet["radius_m"]
	p = yard.inside(p, r) if yard != null else p
	var out: Vector2 = walls.push_out(p, r)
	if arena.settle != null and out != p:  # n43 hunt: a dash never ends behind the wall
		out = BodySettle.step_of(arena.rivet.pos, p, r, walls)
	return cells.push_out(out, r) if cells != null else out


func _collide_hostiles() -> void:
	var settle: BodySettle = arena.settle  # n43 hunt
	for h: Fighter in arena.hostiles:
		if settle != null and not h.alive():
			settle.fall(h, walls)
		if h.alive():
			h.pos = settle.place(h, walls) if settle else walls.push_out(h.pos, h.radius_m)
			h.pos = cells.push_out(h.pos, h.radius_m) if cells != null else h.pos


## A range dummy: kinds "target" and "metal", and an "enemy" outside the pit (the powers pad's
## robot line, a melee line): a dummy with its motion until that lane's hook brings a real brain.
## Enemies in the pit are ArenaPit's waves (or the lane's own pit spawner).
func _dummy(s: ArenaStation, sp: ArenaStation.Spawn) -> bool:
	if sp.kind in ["target", "metal"]:
		return true
	return sp.kind == "enemy" and s.area != str(plan.pit.get("area", "pit"))


## A spawn is allowed where a body fits: anywhere in the dev arena, off buildings on the city.
func _clear(at: Vector2) -> bool:
	if cells == null or cells.clear(at, arena.tuning.human["radius_m"]):
		return true
	Log.info("arena", "city block: spawn at %s is in a building, dropped" % at)
	return false


## Rivet destroyed in the arena: he is back at the hub at full hp and the pit starts over.
func _respawn() -> void:
	if death_beat.holding(arena.rivet.alive()) or arena.rivet.alive():
		return
	deaths += 1
	arena.rivet.hp = arena.rivet.max_hp
	arena.rivet.pos = plan.rivet_start
	pit.reset(arena)
	Log.info("arena", "Rivet destroyed: back at the hub (deaths %d, tick %d)" % [deaths, tick])


func telemetry_dict() -> Dictionary:
	var out: Dictionary = telemetry.to_dict(targets.ttk_s)
	if vehicles != null:
		out["cars"] = car_counts()
	for hook: ArenaHook in hooks:
		var extra: Dictionary = hook.telemetry()
		if not extra.is_empty():
			out[_telemetry_key(hook)] = extra
	return out


## A hook's telemetry key: its station id, or `hook_<n>` for a hook added in code without a
## station (the showcase's ReelDirector: `--telemetry` with `--reel=director` crashed at quit).
func _telemetry_key(hook: ArenaHook) -> String:
	return String(hook.station.id) if hook.station != null else "hook_%d" % hooks.find(hook)


## The cars by state for the telemetry: total, soul-hijacked, damaged, wrecked.
func car_counts() -> Dictionary:
	var n: Dictionary = {"total": 0, "hijacked": 0, "damaged": 0, "wrecked": 0}
	for b: VehicleBody in cars():
		n["total"] += 1
		if b.soul_hijacked:
			n["hijacked"] += 1
		if b.state == VehicleBody.State.WRECK:
			n["wrecked"] += 1
		elif b.hp_lost > 0.0:
			n["damaged"] += 1
	return n
