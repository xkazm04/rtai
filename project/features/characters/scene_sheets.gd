class_name SceneSheets
extends RefCounted
## n45 first-poses: what SheetsAhead asks for in each kind of scene. The lists are worked out with
## the same calls and tables the poses pick their sheets by, so a sheet that is swapped there is
## swapped here.

## A speed (m/s) no gait stays a walk at.
const RUN_MPS: float = 99.0


## A street with a crowd under view art `art`: every officer kind's walk, run and blow, and the
## heads officers and passers-by are drawn with. Hits and falls: StreetStrips.prefetch_fall.
static func street(art: String) -> PackedStringArray:
	var out: Dictionary[String, bool] = {}
	if art.is_empty():
		return PackedStringArray()
	var dir: String = StreetWalkerCards.DIR + art + "/"
	var walks: Dictionary = StreetCopWalk.WALKS.get(art, {})
	for row: String in walks:
		var file: String = walks[row]
		for mps: float in [0.0, RUN_MPS]:
			var foe: String = CastCardKinds.eight_for(file, mps)
			out[dir + (foe if not foe.is_empty() else StreetCopWalk.strip_for(mps))] = true
		if RiotAttackCard.strikes or (row == RiotAttackCard.ROW_KEY and RiotAttackCard.on):
			out[dir + RiotAttackCard.SHEETS[row]] = true
	var heads: Dictionary[String, Array] = RigHeadCard.rows_of(art)
	for key: String in heads:
		if key.begins_with("cop/") or key.begins_with("ped/"):
			out[str(heads[key][0])] = true
	return PackedStringArray(out.keys())


## An arena robots can come to: the cut parts every robot rig is built from, and its head.
static func robots(art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var folder: String = ThugPlan.ART_DIR
	for part: String in PartLibrary.of(folder).sizes:
		@warning_ignore("return_value_discarded")
		out.append(PartLibrary.ART_ROOT + folder + "/" + part + ".png")
	var heads: Dictionary[String, Array] = RigHeadCard.rows_of(art)
	if heads.has(folder):
		@warning_ignore("return_value_discarded")
		out.append(str(heads[folder][0]))
	return out
