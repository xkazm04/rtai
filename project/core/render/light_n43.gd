class_name LightN43
extends RefCounted
## Night n43 light: the one switch of the lane (`--light-n43`, default off; the umbrella `--n43=on`
## turns it on through NightUmbrella). Render only: nothing behind it reads or changes sim state.

const FLAG: String = "--light-n43"

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
static var _read: int = -1


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if _read < 0:
		_read = int(LaunchArgs.on(FLAG))
	return _read == 1


## The rows of lights.json that stand in for another kind under the flag (`n43_of`): lamps, fans and
## beams whose light carries past the printed pool, so a shadow has lit ground to be cut out of.
static func swap_kinds(kinds: Dictionary[StringName, Dictionary]) -> void:
	if not on():
		return
	for id: StringName in kinds.keys():
		var of: String = kinds[id].get("n43_of", "")
		if of != "" and kinds.has(StringName(of)):
			kinds[StringName(of)] = kinds[id]
	if kinds.has(&"lamp_disc"):
		kinds[&"lamp_pool"] = kinds[&"lamp_disc"]
		kinds[&"street_lamp"] = kinds[&"lamp_disc"]


## The arena's muzzle kinds copy the base flash row and set their own size (ArenaCombatLights,
## RivetMuzzlePool); under the flag they light the ground as far as the base one does.
static func swap_muzzles(kinds: Dictionary[StringName, Dictionary]) -> void:
	if not on() or not kinds.has(&"muzzle_far"):
		return
	for id: StringName in [&"enemy_muzzle_flash", &"rivet_muzzle_pool"]:
		if not kinds.has(id):
			continue
		for key: String in ["radius_m", "life_ticks", "steps", "cone_deg", "intensity"]:
			kinds[id][key] = kinds[&"muzzle_far"][key]
