class_name DentCurbGap
extends RefCounted
## n40 souls: a car Dent throws leaves a gap at the curb. The street parks each car with a
## cover_low box at its spot (GauntletCars), built into the stage's walls once per segment; a
## thrown car would leave that box behind, and rounds would stop on nothing and the squad would
## crouch behind air. On the throw the box whose centre is the car's parked spot leaves its
## station and the static walls are rebuilt from the stations (the same rule the street uses).
## The squad's route map keeps its old box until the street's window next moves: they may walk
## round the gap for a while, never hide behind it from a round. Nothing on a stage without
## stations (quest 1's ghost cars have no box).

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


## The thrown car's stage, if it is a street (an ArenaStage with stations).
static func on_stage(stage: Object, at: Vector2) -> bool:
	var street: ArenaStage = stage as ArenaStage
	if street == null or street.plan == null:
		return false
	return lift(street.stations, street.walls, street.plan.base, at)
