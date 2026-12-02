class_name HintCarState
extends RefCounted
## UX-09 x 07: the car fields of a hint snapshot, from 07's hooks. `car_near`: a car Rivet could
## get into now (ArenaCarSeat.near_car, "1: drive"); `car_burning`: the car he sits in is on its
## fuse (ArenaCarSeat.in_car + ArenaCarCombat.burning, "get out"); `driveby_refused`: seated with
## --drive-by on he pressed fire holding a gun the window refuses (held_classes.json: only
## `one_hand` guns fire from a car).

const HELD: String = "res://data/tables/held_classes.json"

static var _one_hand: Dictionary[StringName, bool] = {}


static func fill(
	snap: Dictionary, service: VehicleService, arena: CombatArena, presses: Dictionary
) -> void:
	if service == null or arena == null or arena.rivet == null:
		return
	var seat: VehicleBody = ArenaCarSeat.in_car(service)
	snap["car_near"] = seat == null and ArenaCarSeat.near_car(service, arena.rivet.pos) != null
	var combat: ArenaCarCombat = ArenaCarCombat.of(arena)
	snap["car_burning"] = seat != null and combat != null and combat.burning(seat.id)
	var fired: bool = presses.has(&"fire")
	var drive_by: bool = LaunchArgs.value("--drive-by") == "on"
	snap["driveby_refused"] = (
		seat != null and drive_by and fired and not one_hand(arena.rivet.weapon)
	)


static func one_hand(weapon: StringName) -> bool:
	if _one_hand.is_empty():
		var t: DataTable = DataTable.open(HELD, "gtai.held-classes/1")
		var classes: Dictionary = t.object(t.raw, "classes")
		for id: String in classes:
			var row: Dictionary = classes[id]
			if str(row.get("kind", "")) == "one_hand":
				for w: Variant in row.get("weapons", []):
					_one_hand[StringName(str(w))] = true
	return _one_hand.has(weapon)
