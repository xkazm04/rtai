class_name RouteStreet
extends RefCounted
## n43 run: what the route map does to the rolling street.


static func places(street: GauntletStreet) -> Array[StringName]:
	var out: Array[StringName] = []
	for row: Dictionary in street._rows:
		out.append(StringName(str(row["id"])))
	return out


## The block ahead becomes `id` (the road the player chose). The seeded sequence has already
## drawn the block it replaces, so the blocks after it never move. With `sight`
## what of that block is in the picture stays before it (RouteTail).
static func lay_next(
	street: GauntletStreet, stage: ArenaStage, id: StringName, sight: SquadWalkIn = null
) -> void:
	var ahead: GauntletSegment = street.window[-1]
	if id == &"" or ahead.id == id:
		return
	for row: Dictionary in street._rows:
		if str(row["id"]) == String(id):
			var x: float = ahead.start_x
			if sight != null and stage.arena.rivet.pos.x + sight.reach().x > x:
				x = RouteTail.cut(street.current(), ahead, stage.arena.rivet.pos.x, sight)
			else:
				@warning_ignore("return_value_discarded")
				street.window.pop_back()
			street.window.append(GauntletSegment.new(street._table, row, x))
			street._install(stage)
			street.window_changed.emit()
			return


## A broken squad may run past the far seam; Rivet still may not.
static func open_seam(street: GauntletStreet, arena: CombatArena) -> void:
	var road: Rect2 = street.window[-1].road_bounds(arena.rivet.radius_m)
	arena.squad_ai.pit.bounds.end.x = road.end.x


## The template of block `id`, placed at x = 0 (the map's drawn plan of it).
static func plan(street: GauntletStreet, id: StringName) -> GauntletSegment:
	for row: Dictionary in street._rows:
		if str(row["id"]) == String(id):
			return GauntletSegment.new(street._table, row, 0.0)
	return null
