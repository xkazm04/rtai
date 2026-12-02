class_name SurvivalYard
extends GauntletSession
## A stationary combat session. The walls, route grid and floor share an interior rectangle.

const TABLE: String = "res://data/tables/survival.json"
const SCHEMA: String = "gtai.survival/1"

var layout: DataTable
var rules: DataTable
var interior: Rect2
var ring: SurvivalRing


static func create(
	events: EventBus, data: DataStore, run: GauntletRun, input: InputSource
) -> SurvivalYard:
	var yard: SurvivalYard = SurvivalYard.new()
	yard.layout = DataTable.open(TABLE, SCHEMA)
	var source: String = yard.layout.text(yard.layout.raw, "composer_table")
	yard.rules = DataTable.open("res://data/tables/%s.json" % source, GauntletStreet.SCHEMA)
	yard._build_floor()
	var overrides: Dictionary = yard.layout.raw.get("composer_overrides", {})
	apply_overrides(yard.rules, overrides)
	if not yard.layout.ok() or not yard.rules.ok():
		Log.error("survival", "invalid yard or composer table")
		yard.world.free()
		return null
	yard.world.start(events, data, run.seed)
	yard._install_combat(run)
	yard.live = PadAimAssist.wired(LiveInput.new(yard.actions), yard.stage.get.bind(&"arena"))
	yard.tape = InputTape.new(yard.live)
	yard.world.loop().set_input(input if input != null else yard.tape)
	return yard


## wk 02 CL-08: survival.json `composer_overrides` (budget, boss_every, tier_unlock_wave) replace
## those keys of the street rules for the yard only; absent keeps today's street composer.
static func apply_overrides(table: DataTable, overrides: Dictionary) -> void:
	for key: String in ["budget", "boss_every", "tier_unlock_wave"]:
		if not overrides.has(key):
			continue
		var value: Variant = overrides[key]
		if value is Dictionary:
			var base: Dictionary = table.raw.get(key, {})
			var merged: Dictionary = base.duplicate(true)
			var extra: Dictionary = value
			merged.merge(extra, true)
			table.raw[key] = merged
		else:
			table.raw[key] = value


func _build_floor() -> void:
	plan = ArenaPlan.new()
	stations = ArenaStations.new()
	var size: Vector2 = layout.vec(layout.raw, "arena_size_m")
	interior = Rect2(-size * 0.5, size)
	var area: ArenaPlan.Area = ArenaPlan.Area.new()
	area.id = "yard"
	area.rect = interior
	area.stenciled = false
	plan.areas.append(area)
	var row: Dictionary = {
		"id": area.id, "area": area.id, "name": "", "props": layout.array(layout.raw, "cover")
	}
	var station: ArenaStation = ArenaStation.from_row(layout, row, "survival")
	var width: float = layout.num(layout.raw, "wall_width_m")
	for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		var along: Vector2 = axis.orthogonal().abs()
		for sign_value: float in [-1.0, 1.0]:
			var wall: ArenaStation.Prop = ArenaStation.Prop.new()
			wall.kind = "wall_high"
			wall.size = axis * width + along * (size + Vector2.ONE * (2.0 * width))
			wall.at = sign_value * axis * (size + Vector2.ONE * width) * 0.5
			station.props.append(wall)
	stations.stations.append(station)


func _install_combat(run: GauntletRun) -> void:
	var options: ArenaArgs = ArenaArgs.new()
	options.values["--enemy-brain"] = "guard"
	stage = ArenaStage.new(plan, stations, options)
	actions = PlayerActions.shipped(run.controls == &"wheel")
	actions.install()
	pilot = StagePilot.new(actions)
	stage.pilot = pilot
	world.add_system(stage)
	var ctx: WorldContext = world.context()
	GauntletCombat.install(stage, ctx, run)
	var combat: GauntletCombat = stage.arena as GauntletCombat
	var clearance: float = combat.tuning.human["radius_m"]
	combat.guard_map = GuardRouteMap.new(interior, stage.walls.boxes, null, clearance)
	var squad: GauntletStreet.StreetSquad = GauntletStreet.StreetSquad.new(combat.guard_map)
	squad.mods = run.mods
	squad.pit.bounds = interior.grow(-clearance)
	combat.squad_ai = squad
	ring = SurvivalRing.new(ctx.rng, squad.pit.bounds, layout.num(layout.raw, "ring_radius_m"))
	combat.configure_repair(rules)
	combat.enemy_damage_k = GauntletStreet.enemy_damage_multiplier(rules)
	if SignatureKills.feed_on():
		@warning_ignore("return_value_discarded")
		install_kills()
	bonuses = GauntletBonusApply.new(stage, ctx, run)
	combat.rivet.weapon = &""
	for form: GhostFormDef in pilot.ghosts.forms.table.forms.values():
		form.unlock = form.id
	pilot.ghosts.forms.locks.on = true
