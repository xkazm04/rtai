class_name DentCurbGap
extends RefCounted
## n40 souls: a car Dent throws leaves a gap at the curb. The street parks each car with a
## cover_low box at its spot (GauntletCars), built into the stage's walls once per segment; a
## thrown car would leave that box behind, and rounds would stop on nothing and the squad would
## crouch behind air. On the throw the box whose centre is the car's parked spot leaves its
## station and the static walls are rebuilt from the stations (the same rule the street uses).
## In the gauntlet the street then rebuilds its route map too (GauntletStreet.rebuild). Nothing
## on a stage without stations (quest 1's ghost cars have no box).

## How close (m) a box's centre must be to the car's parked spot to be its own.
const SAME_M: float = 0.05


## Takes the car's box at `at` (world m) out of `stations` and rebuilds `walls` from what is
## left. True when a box was taken.
static func lift(stations: ArenaStations, walls: ArenaWalls, base: Vector2, at: Vector2) -> bool:
	if stations == null or walls == null:
		return false
	for station: ArenaStation in stations.stations:
		for i: int in station.props.size():
			var prop: ArenaStation.Prop = station.props[i]
			if prop.kind == "cover_low" and (base + prop.at).distance_to(at) <= SAME_M:
				station.props.remove_at(i)
				var solids: ArenaWalls = ArenaWalls.from_stations(stations, base)
				walls.boxes.assign(solids.boxes)
				walls.kinds.assign(solids.kinds)
				return true
	return false


## The thrown car's stage, if it is a street (an ArenaStage with stations). The gauntlet's
## street then builds its walls, rest spots and the squad's route map again (so a cop does not
## keep crouching at the gap); another stage keeps the rebuilt walls alone.
static func on_stage(stage: Object, at: Vector2) -> bool:
	var arena_stage: ArenaStage = stage as ArenaStage
	if arena_stage == null or arena_stage.plan == null:
		return false
	if not lift(arena_stage.stations, arena_stage.walls, arena_stage.plan.base, at):
		return false
	for hook: ArenaHook in arena_stage.hooks:
		if hook is GauntletStreet:
			(hook as GauntletStreet).rebuild(arena_stage)
	return true


## The full form seized the car parked at `at` (DentStage): its box goes too, with the flag on.
static func seized(stage: Object, at: Vector2) -> void:
	if SoulsN40.on():
		@warning_ignore("return_value_discarded")
		on_stage(stage, at)
