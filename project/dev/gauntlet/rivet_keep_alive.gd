class_name RivetKeepAlive
extends RefCounted
## wk03 CB-09: `--rivet-floor=<hp>` keeps Rivet alive in the gauntlet and survival dev entries
## (Fighter.hp_floor), so late waves give kinds tables and takes their samples. Never for a
## death-wave or HP bar: the result names the floor (`rivet_floor_hp`) so no table can mix them.

const FLAG: String = "--rivet-floor"


## Sets `rivet`'s hp floor from the flag (absent or unparsable = 0, the before).
static func attach(rivet: Fighter) -> void:
	var text: String = LaunchArgs.value(FLAG)
	rivet.hp_floor = clampf(text.to_float(), 0.0, rivet.max_hp) if text.is_valid_float() else 0.0


## `result` with `rivet_floor_hp` when a floor kept Rivet up (`rivet` may be null: no session).
static func mark(result: Dictionary, rivet: Fighter) -> Dictionary:
	if rivet != null and rivet.hp_floor > 0.0:
		result["rivet_floor_hp"] = rivet.hp_floor
	return result
