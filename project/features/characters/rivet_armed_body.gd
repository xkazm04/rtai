class_name RivetArmedBody
extends RefCounted
## n45 armed-body (`--armed-body-n45`): Rivet with a gun in his hand is the bare Rivet: his helmet,
## steel collar and build, standing and firing, for the guns held longest (tools/art/
## rivet_armed_body.py). Each strip of theirs has a twin with the gun and its muzzle in the same
## cells; only the texture drawn changes, so every table stays keyed by the strip's own path.
## Needs `--walk-collar-n45`, whose bare stand the twins are made from. Off, his shipped strips.
## Render only.

const FLAG: String = "--armed-body-n45"
const GUNS: PackedStringArray = ["gloria", "machine_pistol", "pistol"]
const ENDS: PackedStringArray = ["", "_noflash", "_left", "_diag", "_diag_noflash"]
## Rows a twin has more than its strip, on top, where the bare helmet stands higher (texels; the
## sheets are a multiple of 4 high, which BC7 keeps as it is).
const RISE: Dictionary[String, float] = {
	"p70/rivet_eq_gloria.png": 32.0,
	"p70/rivet_eq_gloria_left.png": 2.0,
	"p70/rivet_eq_machine_pistol.png": 13.0,
	"p70/rivet_eq_machine_pistol_left.png": 7.0,
	"p70/rivet_eq_pistol.png": 32.0,
	"p70/rivet_eq_pistol_left.png": 2.0,
}

static var _twins: Dictionary[String, String] = {}


static func on() -> bool:
	return LaunchArgs.on(FLAG) and RivetCollar.on()


## The twin drawn for the strip `path`; empty for a sheet without one or with the lane off.
static func twin(path: String) -> String:
	if not on():
		return ""
	if _twins.is_empty():
		_fill()
	return _twins.get(path, "")


## The strip whose metal and stand the game reads for `path`: its twin's when that is drawn.
static func drawn(path: String) -> String:
	var body: String = twin(path)
	return body if body != "" else path


## The strip the texture `path` is drawn for: a twin's own strip, any other path as it is.
static func strip(path: String) -> String:
	if not on() or not path.ends_with("_body.png"):
		return path
	return path.replace("/stand/", "/").replace("_body.png", ".png")


## The stand he has the size of on the strip `path`: the bare one's under a twin.
static func stand(path: String) -> String:
	var bare: bool = twin(path) != ""
	return RivetStand.base(path.get_base_dir().get_file()) if bare else path


## How much lower a point of the strip `path` lies in its twin (px of the muzzle table).
static func lift(path: String) -> Vector2:
	if twin(path) == "":
		return Vector2.ZERO
	var rows: float = RISE.get(path.trim_prefix(RivetStrips.DIR), 0.0)
	return Vector2(0.0, rows / RivetRes.of(path))


static func _fill() -> void:
	for art: String in ["p70", "p55"]:
		for gun: String in GUNS:
			for end: String in ENDS:
				var name: String = "rivet_eq_%s%s" % [gun, end]
				var body: String = "%s%s/stand/%s_body.png" % [RivetStrips.DIR, art, name]
				_twins["%s%s/%s.png" % [RivetStrips.DIR, art, name]] = body
