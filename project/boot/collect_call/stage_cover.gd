class_name StageCover
extends RefCounted
## Quest 1's cover on the city (w07 VC-15, `--city-cover=on`): before the arena steps, every round
## whose next tick enters a solid city cell (StageCells.first_solid: building, prop, parked car)
## stops there, both Rivet's and the guards'; a rocket lands at the wall (FightAreas.land, as
## ArenaDodges does); with car combat on, the stage's cars stop rounds too (ArenaWalls' moving
## boxes) and record which car a round hit. A lobbed bottle flies over. Off = the before (rounds
## cross buildings). Also the hostiles' push-out from cells and ghost cars (moved out of
## CollectCallStage to keep it under its cap).

const FLAG: String = "--city-cover"

## Rounds stopped by city cells and by cars since the process started (scenarios read them).
static var by_cells: int = 0
static var by_cars: int = 0
## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


static func cull(stage: CollectCallStage) -> void:
	if stage.cells == null or not on():
		return
	var arena: CombatArena = stage.arena
	if arena.guard_map == null:  # wk 04 AI-16: guards see the line the rounds stop at
		var points: Array[Vector2] = [arena.rivet.pos]
		points.append_array(stage.layout.spawn_points.values())
		GuardCellSight.install(arena, stage.cells, points)
	for s: Shot in arena.shots.duplicate():
		var kind: int = s.spec.kind if s.spec != null else -1
		if kind == WeaponSpec.Kind.THROWN:
			continue
		var next: Vector2 = s.pos + s.vel * SimClock.TICK_DT
		var at: Vector2 = stage.cells.first_solid(s.pos, next)
		if at != Vector2.INF:
			by_cells += 1
		elif arena.walls != null and arena.walls.blocks(s.pos, next):
			arena.walls.note_strike(s, s.pos, next)
			by_cars += 1
			at = s.pos
		else:
			continue
		arena.shots.erase(s)
		if kind == WeaponSpec.Kind.ROCKET and arena.areas != null:
			arena.areas.land(arena, s, null, at)


## On the city the guards and Mertz keep out of buildings, props, parked cars and ghost cars too.
static func collide_hostiles(stage: CollectCallStage) -> void:
	if stage.cells == null:
		return
	for h: Fighter in stage.arena.hostiles:
		if h.alive():
			if stage.vehicles != null:
				h.pos = ArenaCars.push_out(stage.cars(), h.pos, h.radius_m)
			h.pos = stage.cells.push_out(h.pos, h.radius_m)
