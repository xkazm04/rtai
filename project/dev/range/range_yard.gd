class_name RangeYard
extends SurvivalYard
## n36 shooting range (dev only): the survival yard (its walls, floor and combat install) with no
## cover in the lanes and a squad that never moves or fires (RangeSquad). No waves.


static func open_range(events: EventBus, data: DataStore, run: GauntletRun) -> RangeYard:
	var yard: RangeYard = RangeYard.new()
	yard.layout = DataTable.open(TABLE, SCHEMA)
	var source: String = yard.layout.text(yard.layout.raw, "composer_table")
	yard.rules = DataTable.open("res://data/tables/%s.json" % source, GauntletStreet.SCHEMA)
	yard._build_floor()
	if not yard.layout.ok() or not yard.rules.ok():
		Log.error("range", "invalid yard or composer table")
		yard.world.free()
		return null
	yard.world.start(events, data, run.seed)
	yard._install_combat(run)
	yard._stand_squad(run)
	yard.live = PadAimAssist.wired(LiveInput.new(yard.actions), yard.stage.get.bind(&"arena"))
	yard.tape = InputTape.new(yard.live)
	yard.world.loop().set_input(yard.tape)
	return yard


## The yard's walls only: the survival cover would stand in the lanes.
func _build_floor() -> void:
	super._build_floor()
	var station: ArenaStation = stations.stations[0]
	var walls: Array[ArenaStation.Prop] = []
	for prop: ArenaStation.Prop in station.props:
		if prop.kind == "wall_high":
			walls.append(prop)
	station.props = walls


func _stand_squad(run: GauntletRun) -> void:
	var combat: CombatArena = stage.arena
	var squad: RangeSquad = RangeSquad.new(combat.guard_map)
	squad.mods = run.mods
	squad.pit.bounds = combat.squad_ai.pit.bounds
	squad.mounts.host = combat.squad_ai.mounts.host
	combat.squad_ai = squad
