class_name GauntletStreet
extends ArenaHook
## Keep the leading block and its neighbours. Only first entry draws from the street RNG.

signal window_changed

const TABLE: String = "res://data/tables/gauntlet.json"
const SCHEMA: String = "gtai.gauntlet/1"

var window: Array[GauntletSegment] = []
var index: int = 0
var max_alive: int
var timeout_ticks: int
var late_timeout_ticks: int
var late_timeout_from: int
## A wave holds Rivet and its living squad at the far seam without adding a solid prop.
var forward_limit: float = INF
var rest: GauntletRest
var _table: DataTable
var _rows: Array[Dictionary] = []
var _rng: RandomNumberGenerator


## Keep the squad and its enrolled fighters when its bounded route grid moves.
class StreetSquad:
	extends ArenaSquad

	var mods: StatMods
	var rifle_lead: float = GuardBrain.street_rifle_lead()
	var orders: RouteOrders = null  # n43 run: a caller holds his post, a broken wave runs off

	func _init(map: GuardRouteMap) -> void:
		super(map)
		in_picture = SquadInPicture.shipped()

	func _ranged(
		mind: SquadMind, h: Fighter, arena: CombatArena, rng: RandomNumberGenerator
	) -> Shot:
		if h.weapon == &"assault-rifle" and mind.agent.token and mind.agent.sees:
			h.facing = GuardBrain.street_aim(
				h, arena.tuning.weapon(h.weapon), mind, pit, rifle_lead
			)
		return super._ranged(mind, h, arena, rng)

	func step(h: Fighter, arena: CombatArena, rng: RandomNumberGenerator) -> Shot:
		if orders != null and orders.step(h, arena, self, _map):
			return null
		return super.step(h, arena, rng)

	func follow_map(map: GuardRouteMap) -> void:
		_map = map

	func spawn_member(arena: CombatArena, at: Vector2, id: StringName = &"") -> Fighter:
		var foe: Fighter = super.spawn_member(arena, at, id)
		# Snapshot the run bonus here. FoeArmor applies the directional plate at impact.
		foe.damage_k *= mods.value(&"damage")
		return foe


func _init(registry: RngRegistry) -> void:
	_rng = registry.stream(&"gauntlet")
	_table = DataTable.open(TABLE, SCHEMA)
	max_alive = _table.integer(_table.raw, "max_alive")
	timeout_ticks = _table.integer(_table.raw, "wave_timeout_s") * SimClock.TICK_RATE
	late_timeout_ticks = _table.integer(_table.raw, "wave_timeout_late_s") * SimClock.TICK_RATE
	late_timeout_from = _table.integer(_table.raw, "wave_timeout_late_from")
	for row: Dictionary in _table.array(_table.raw, "segments"):
		if _table.num(row, "length_m") > 0.0:
			_rows.append(row)
	if not _table.ok() or _rows.is_empty():
		Log.error("gauntlet", "invalid street templates: %s" % [_table.errors()])
		return
	_append(0.0)
	_append(window[-1].end_x())


func override_timeout(seconds: int) -> void:
	timeout_ticks = seconds * SimClock.TICK_RATE
	late_timeout_ticks = timeout_ticks


func wave_timeout_ticks(wave: int) -> int:
	if late_timeout_ticks > 0 and wave >= late_timeout_from:
		return late_timeout_ticks
	return timeout_ticks


func current() -> GauntletSegment:
	return window[0 if index == 0 else 1 + int(RouteTail.is_rest(window[1]))]


func _append(x: float) -> void:
	var row: Dictionary = _rows[_rng.randi_range(0, _rows.size() - 1)]
	window.append(GauntletSegment.new(_table, row, x))


## Also handles a teleport across multiple blocks without changing the seeded sequence.
func advance_to(x: float) -> bool:
	var before: int = index
	while x >= current().end_x():
		if index > 0:
			RouteTail.retire(window)
		index += 1
		_append(window[-1].end_x())
	return index != before


func setup(stage: ArenaStage, _ctx: WorldContext) -> void:
	var combat: GauntletCombat = stage.arena as GauntletCombat
	combat.enemy_damage_k = enemy_damage_multiplier(_table)
	combat.configure_repair(_table)
	_install(stage)
	@warning_ignore("return_value_discarded")
	stage.arena.kill_landed.connect(_death)


static func enemy_damage_multiplier(rules: DataTable) -> float:
	if rules.raw.has("enemy_damage_k"):
		return rules.num(rules.raw, "enemy_damage_k")
	return 1.0


func _death(
	foe: Fighter, _weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	rest.place(foe)


func hold_block(arena: CombatArena) -> void:
	(arena as GauntletCombat).retire_wave()
	for i: int in range(arena.hostiles.size() - 1, -1, -1):
		if arena.squad_ai.owns(arena.hostiles[i]) and not arena.hostiles[i].alive():
			arena.hostiles.remove_at(i)
	arena.squad_ai.clear_wave()
	forward_limit = current().end_x() - arena.rivet.radius_m
	arena.squad_ai.pit.bounds.end.x = forward_limit


func solid_px(px: Vector2) -> bool:
	return rest.solid_px(px)


func pose_solid_px(px: Vector2) -> bool:
	return rest.pose_solid_px(px)


func step(stage: ArenaStage, _tick: int) -> void:
	var arena: CombatArena = stage.arena
	arena.rivet.pos.x = minf(arena.rivet.pos.x, forward_limit)
	var limits: Rect2 = arena.squad_ai.pit.bounds
	# Dent's gap can reopen routes past a live wave's seam. Keep both sides inside.
	if limits.end.x > forward_limit and SquadCarBreak.enabled() and SquadN40.enabled():
		limits.end.x = forward_limit
	for foe: Fighter in arena.hostiles:
		if not foe.alive():
			# Melee shoves keep stepping after the lethal hit and after the clear.
			rest.place(foe)
		elif RouteOrders.leaving(arena, foe) or SquadEntry.past_seam(arena, foe):
			continue
		elif is_finite(forward_limit) and arena.squad_ai.owns(foe):
			foe.pos = foe.pos.clamp(limits.position, limits.end)
			var held: bool = arena.settle != null and not foe.brain_owned  # n43 hunt
			if held and not rest.open_at(foe.pos, foe.radius_m):
				foe.pos = rest.nearest(foe.pos, foe.radius_m)  # the clamp put him in a prop
	if advance_to(stage.arena.rivet.pos.x):
		_install(stage)
		window_changed.emit()


func rebuild(stage: ArenaStage) -> void:
	_install(stage)
	SquadPosts.rebuilt(stage.arena, forward_limit)


## Stations supply shot and body collision. A back wall closes only the retired edge.
func _install(stage: ArenaStage) -> void:
	var stations: ArenaStations = stage.stations
	stations.stations.clear()
	var bounds: Rect2 = window[0].bounds
	for segment: GauntletSegment in window:
		stations.stations.append(segment.station)
		bounds = bounds.merge(segment.bounds)
	var gate: ArenaStation = ArenaStation.new()
	var wall: ArenaStation.Prop = ArenaStation.Prop.new()
	wall.kind = "wall_high"
	wall.size = Vector2(1.0, window[0].bounds.size.y)
	wall.at = Vector2(window[0].start_x - 0.5, window[0].bounds.get_center().y)
	gate.props.append(wall)
	stations.stations.append(gate)
	var solids: ArenaWalls = ArenaWalls.from_stations(stations, stage.plan.base)
	stage.walls.boxes.assign(solids.boxes)
	stage.walls.kinds.assign(solids.kinds)
	var road: Rect2 = window[0].road_bounds(0.0).merge(window[-1].road_bounds(0.0))
	rest = GauntletRest.new(road, stage.walls.boxes)
	if stage.arena.settle != null:  # n43 hunt
		rest.ease_m = BodySettle.LAY_M
		stage.arena.settle.ground = rest
	var arena: CombatArena = stage.arena
	var map: GuardRouteMap = GuardRouteMap.new(
		bounds, stage.walls.boxes, null, arena.tuning.human["radius_m"]
	)
	arena.guard_map = map
	if arena.squad_ai is StreetSquad:
		(arena.squad_ai as StreetSquad).follow_map(map)
	else:
		arena.squad_ai = StreetSquad.new(map)
	var radius: float = arena.tuning.human["radius_m"]
	arena.squad_ai.pit.bounds = window[0].road_bounds(radius).merge(window[-1].road_bounds(radius))
	for fighter: Fighter in arena.hostiles:
		if fighter.alive() and fighter.pursuit != null:
			fighter.pursuit = GuardPursuit.new(map)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_64(index)
	for segment: GauntletSegment in window:
		out.put_utf8_string(String(segment.id))
		out.put_double(segment.start_x)
