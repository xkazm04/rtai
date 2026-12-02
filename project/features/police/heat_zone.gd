class_name HeatZone
extends RefCounted
## wk 02 CL-16: the search zone (`--heat-zone=on`): a circle round where a cop last saw Rivet,
## re-centred on every sighting, its radius the ladder's search_r_m at the current level. Heat
## drains at full rate only outside it (HeatLadder.step). CityHeat.zone() hands it to area 04
## (search) and 06 (a HUD cue). Read only.

const FLAG: String = "--heat-zone"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag

var centre: Vector2 = Vector2.ZERO
var radius_m: float = 0.0
var level: int = 0


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


func update(at: Vector2, lv: int, ladder: HeatLadder) -> void:
	centre = at
	level = lv
	radius_m = ladder.radius(lv) if ladder != null else 0.0


func contains(p: Vector2) -> bool:
	return level > 0 and p.distance_to(centre) <= radius_m


func to_dict() -> Dictionary:
	return {"centre": centre, "radius_m": radius_m, "level": level}
