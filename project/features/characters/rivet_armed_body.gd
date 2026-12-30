class_name RivetArmedBody
extends RefCounted
## n45 armed-body (`--armed-body-n45`): Rivet with a gun in his hand is the bare Rivet: his helmet,
## painted neck and build, standing and firing, for the guns held longest (tools/art/
## rivet_armed_body.py). Each strip of theirs has a twin with the gun and its muzzle in the same
## cells; only the texture drawn changes, so every table stays keyed by the strip's own path.
## Needs `--stand-n44`, whose bare stand he has. Off, his shipped strips. Render only.
## HELD out of `--n45`: these sheets still show the steel hoop the owner refused on 30 December
## (his stripes are paint on the neck); armed-walk makes them again without it.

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
## Gloria's gun tips at the street pitch (texels of the shipped cell). The muzzle table has hers in
## another unit than every other gun's, so her flash and round began 20 to 135 texels off the gun.
const TIPS: Dictionary[String, Vector2] = {
	"p70/rivet_eq_gloria.png:3": Vector2(248.0, 89.0),
	"p70/rivet_eq_gloria.png:4": Vector2(256.0, 88.0),
	"p70/rivet_eq_gloria.png:5": Vector2(263.0, 117.0),
	"p70/rivet_eq_gloria.png:6": Vector2(127.0, 128.0),
	"p70/rivet_eq_gloria_diag.png:0": Vector2(257.0, 152.0),
	"p70/rivet_eq_gloria_diag.png:1": Vector2(214.0, 61.0),
	"p70/rivet_eq_gloria_diag.png:2": Vector2(30.0, 154.0),
	"p70/rivet_eq_gloria_diag.png:3": Vector2(71.0, 60.0),
}

static var _twins: Dictionary[String, String] = {}


static func on() -> bool:
	return LaunchArgs.on(FLAG) and RivetStand.on()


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


## The muzzle `at` of the strip `path`'s cell (px of the muzzle table) as its twin has it: the same
## place under the added rows, or the tip measured on the twin.
static func muzzle(path: String, cell: int, at: Vector2) -> Vector2:
	if at.x < 0.0 or twin(path) == "":
		return at
	var own: String = path.trim_prefix(RivetStrips.DIR)
	var rows: float = RISE.get(own, 0.0)
	var tip: Vector2 = TIPS.get("%s:%d" % [own, cell], at * RivetRes.of(path))
	return (tip + Vector2(0.0, rows)) / RivetRes.of(path)


static func _fill() -> void:
	for art: String in ["p70", "p55"]:
		for gun: String in GUNS:
			for end: String in ENDS:
				var name: String = "rivet_eq_%s%s" % [gun, end]
				var body: String = "%s%s/stand/%s_body.png" % [RivetStrips.DIR, art, name]
				_twins["%s%s/%s.png" % [RivetStrips.DIR, art, name]] = body
