class_name RivetCollar
extends RefCounted
## n45 walk-collar (`--walk-collar-n45`): one hoop of sheet metal round Rivet's neck, standing,
## walking and running (tools/art/rivet_plate.py). Each bare sheet has a twin with only the collar
## painted anew, in the same cells; only the texture drawn changes, so every table (size, metal,
## hips, soles) stays keyed by the strip's own path. Needs `--stand-n44`: the twins are made from
## its sheets. Off, his shipped collars. Render only.

const FLAG: String = "--walk-collar-n45"
const TWINS: Dictionary[String, String] = {
	"p70/stand/rivet_frames.png": "p70/stand/rivet_frames_plate.png",
	"p70/rivet_walk8.png": "p70/stand/rivet_walk8_plate.png",
	"p70/rivet_run8.png": "p70/stand/rivet_run8_plate.png",
	"p55/stand/rivet_frames.png": "p55/stand/rivet_frames_plate.png",
	"p55/rivet_walk8.png": "p55/stand/rivet_walk8_plate.png",
	"p55/rivet_run8.png": "p55/stand/rivet_run8_plate.png",
}


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The twin drawn for the strip `path`; empty for a sheet without one or with the lane off.
static func twin(path: String) -> String:
	if not on():
		return ""
	var file: String = TWINS.get(path.trim_prefix(RivetStrips.DIR), "")
	return RivetStrips.DIR + file if file != "" else ""
