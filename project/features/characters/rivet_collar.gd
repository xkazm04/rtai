class_name RivetCollar
extends RefCounted
## n45 walk-collar (`--walk-collar-n45`): one hoop of sheet metal round Rivet's neck, standing,
## walking, running and striking with the bare claw (tools/art/rivet_plate.py, _claw.py).
## Each sheet has a twin with only the collar painted anew, in the same cells; only the texture
## drawn changes, so every table (size, metal, hips, soles) stays keyed by the strip's own path.
## Needs `--stand-n44`: the twins are made from its sheets. Off, his shipped collars. Render only.
## n45 collar-rest (`--collar-rest-n45`, with the first): his guard, hits, roll, hold and knock-down
## too (tools/art/rivet_plate_rest.py), unless he comes to them from an armed sheet, which keeps the
## shipped collar.

const FLAG: String = "--walk-collar-n45"
const REST_FLAG: String = "--collar-rest-n45"
const OWN: StringName = &"collar_own"  ## The guard pose's shipped sheet, while it wears a twin.
const TWINS: Dictionary[String, String] = {
	"p70/stand/rivet_frames.png": "p70/stand/rivet_frames_plate.png",
	"p70/rivet_walk8.png": "p70/stand/rivet_walk8_plate.png",
	"p70/rivet_run8.png": "p70/stand/rivet_run8_plate.png",
	"p55/stand/rivet_frames.png": "p55/stand/rivet_frames_plate.png",
	"p55/rivet_walk8.png": "p55/stand/rivet_walk8_plate.png",
	"p55/rivet_run8.png": "p55/stand/rivet_run8_plate.png",
	"p70/rivet_strike.png": "p70/stand/rivet_strike_plate.png",
	"p70/rivet_blows.png": "p70/stand/rivet_blows_plate.png",
	"p55/rivet_strike.png": "p55/stand/rivet_strike_plate.png",
	"p55/rivet_blows.png": "p55/stand/rivet_blows_plate.png",
}
const REST: Dictionary[String, String] = {
	"p70/rivet_guard.png": "p70/stand/rivet_guard_plate.png",
	"p70/rivet_beat.png": "p70/stand/rivet_beat_plate.png",
	"p70/rivet_roll.png": "p70/stand/rivet_roll_plate.png",
	"p70/rivet_grab.png": "p70/stand/rivet_grab_plate.png",
	"p70/rivet_knock.png": "p70/stand/rivet_knock_plate.png",
	"p55/rivet_guard.png": "p55/stand/rivet_guard_plate.png",
	"p55/rivet_beat.png": "p55/stand/rivet_beat_plate.png",
	"p55/rivet_roll.png": "p55/stand/rivet_roll_plate.png",
	"p55/rivet_knock.png": "p55/stand/rivet_knock_plate.png",
}


static func on() -> bool:
	return LaunchArgs.on(FLAG)


static func rest_on() -> bool:
	return on() and LaunchArgs.on(REST_FLAG)


## The twin drawn for the strip `path`; empty for a sheet without one or with the lane off.
static func twin(path: String) -> String:
	if not on():
		return ""
	var own: String = path.trim_prefix(RivetStrips.DIR)
	var file: String = TWINS.get(own, REST.get(own, "") if rest_on() else "")
	return RivetStrips.DIR + file if file != "" else RivetArmedBody.twin(path)


## The strip the texture `path` is drawn for: a twin's own strip, any other path as it is.
static func strip(path: String) -> String:
	if not on():
		return path
	var file: String = path.trim_prefix(RivetStrips.DIR)
	var own: Variant = TWINS.find_key(file)
	own = REST.find_key(file) if own == null else own
	return RivetStrips.DIR + str(own) if own != null else RivetArmedBody.strip(path)


## The twins of his bare actions under view art `art`, for RivetStripWarm; none with the lane off.
static func claws(art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var files: Array[String] = [art + "/" + RivetStrike.STRIP, art + "/" + RivetBlow.FILE]
	for own: String in REST:
		if own.begins_with(art) and rest_on():
			files.append(own)
	for file: String in files:
		var path: String = twin(RivetStrips.DIR + file)
		if path != "":
			@warning_ignore("return_value_discarded")
			out.append(path)
	return out


## Puts the strip `path` on his card. The plasma sword's wide cut borrows the claw's grid
## (RivetWindup) between sheets that keep the shipped collar: with a weapon out it keeps it too.
static func put(rig: CutRig, card: Sprite2D, path: String) -> void:
	var armed: bool = str(card.get_meta(RivetFrames.ON, "")) != path and _armed(card)
	RivetFrames.set_strip(card, path)
	if on() and RivetFrames.weapon_of(rig) != &"" and RivetStrike.shows(card):
		card.texture = StreetStrips.get_tex(path)
	if armed and rest_on() and REST.has(path.trim_prefix(RivetStrips.DIR)):
		card.texture = StreetStrips.get_tex(path)


## True while the card shows a sheet with a weapon, or an action he began from one.
static func _armed(card: Sprite2D) -> bool:
	var own: String = str(card.get_meta(RivetFrames.ON, ""))
	if own.contains("_eq_") or own.contains("_reload_"):
		return RivetArmedBody.twin(own) == ""  # a gun's twin has the steel collar already
	var kept: bool = REST.has(own.trim_prefix(RivetStrips.DIR)) and card.texture != null
	return kept and card.texture.resource_path == own


## The guard pose over `card` in his steel collar, last in its step: the halves and the levels ask
## for its shipped sheet by the texture's path (undress() gives it back before the next).
static func dress(card: Sprite2D) -> void:
	var pose: Sprite2D = card.get_node_or_null(PlayerGuardPose.CHILD) as Sprite2D
	if not rest_on() or pose == null or not pose.visible or _armed(card):
		return
	var path: String = twin(pose.texture.resource_path)
	if path == "":
		return
	pose.set_meta(OWN, pose.texture)
	pose.texture = StreetStrips.get_tex(path)
	var glow: Sprite2D = pose.get_node_or_null(RivetBeatsDraw.GLOW) as Sprite2D
	if glow != null:
		glow.texture = pose.texture


static func undress(pose: Sprite2D) -> void:
	if pose.has_meta(OWN):
		pose.texture = pose.get_meta(OWN)
		pose.remove_meta(OWN)
