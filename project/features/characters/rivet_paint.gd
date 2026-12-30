class_name RivetPaint
extends RefCounted
## n45 neck-stand (`--painted-neck-n45`): the hazard stripes are paint on Rivet's bare neck
## (tools/art/rivet_paint.py). Any sheet of his with a twin `stand/<name>_paint.png` in its cells is
## drawn from it: a new sheet is only a new file. Tables stay keyed by the shipped sheet's path
## (`strip`). Off, or without a twin, the shipped sheet. Render only.

const FLAG: String = "--painted-neck-n45"
const END: String = "_paint.png"
const DIR: String = "stand/"


static func on() -> bool:
	return LaunchArgs.on(FLAG) and RivetStand.on()


## The painted twin of the sheet `path`, or `path` itself.
static func twin(path: String) -> String:
	if not on() or path.is_empty():
		return path
	var dir: String = path.get_base_dir().trim_suffix("/stand")
	var painted: String = dir.path_join(DIR + path.get_file().trim_suffix(".png") + END)
	return painted if RivetStrips.has_file(painted) else path


## The sheet whose tables count for the texture `path`: a twin's own sheet, else `path`.
static func strip(path: String) -> String:
	if not path.ends_with(END):
		return path
	var own: String = path.trim_suffix(END) + ".png"
	return own if RivetStrips.has_file(own) else own.replace("/" + DIR, "/")


## The sheet whose tables count for what `item` draws (it has a texture).
static func sheet_of(item: Sprite2D) -> String:
	return strip(item.texture.resource_path)
