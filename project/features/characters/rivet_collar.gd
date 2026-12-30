class_name RivetCollar
extends RefCounted
## n45 walk-collar (`--walk-collar-n45`): one hoop of sheet metal round Rivet's neck, standing,
## walking, running and striking with the bare claw (tools/art/rivet_plate.py, _claw.py).
## Each sheet has a twin with only the collar painted anew, in the same cells; only the texture
## drawn changes, so every table (size, metal, hips, soles) stays keyed by the strip's own path.
## Needs `--stand-n44`: the twins are made from its sheets. Off, his shipped collars. Render only.

const FLAG: String = "--walk-collar-n45"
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


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The twin drawn for the strip `path`; empty for a sheet without one or with the lane off.
static func twin(path: String) -> String:
	if not on():
		return ""
	var file: String = TWINS.get(path.trim_prefix(RivetStrips.DIR), "")
	return RivetStrips.DIR + file if file != "" else ""


## The strip the texture `path` is drawn for: a twin's own strip, any other path as it is.
static func strip(path: String) -> String:
	if not on():
		return path
	var own: Variant = TWINS.find_key(path.trim_prefix(RivetStrips.DIR))
	return RivetStrips.DIR + str(own) if own != null else path


## The claw's twins under view art `art`, for RivetStripWarm; none with the lane off.
static func claws(art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for file: String in [RivetStrike.STRIP, RivetBlow.FILE]:
		var path: String = twin(RivetStrips.DIR + art + "/" + file)
		if path != "":
			@warning_ignore("return_value_discarded")
			out.append(path)
	return out


## Puts the strip `path` on his card. The plasma sword's wide cut borrows the claw's grid
## (RivetWindup) between sheets that keep the shipped collar: with a weapon out it keeps it too.
static func put(rig: CutRig, card: Sprite2D, path: String) -> void:
	RivetFrames.set_strip(card, path)
	if on() and RivetFrames.weapon_of(rig) != &"" and RivetStrike.shows(card):
		card.texture = StreetStrips.get_tex(path)
