class_name RivetArmedBody
extends RefCounted
## n45 armed-body (`--armed-body-n45`): Rivet with a gun in his hand is the bare Rivet: his helmet,
## painted neck and build, standing and firing, for the guns held longest (tools/art/
## rivet_armed_body.py). Each strip of theirs has a twin with the gun and its muzzle in the same
## cells; only the texture drawn changes, so every table stays keyed by the strip's own path.
## Needs `--stand-n44`, whose bare stand he has. Off, his shipped strips. Render only.
## n45 armed-walk: walking and running too (tools/art/rivet_armed_walk.py): the bare stride with the
## gun arm of the armed grid, in the armed grid's cells, so his gun and its muzzle stay. A magazine
## is changed in his own helmet (tools/art/rivet_armed_reload.py). All of them come from the bare
## sheets named in tools/art/rivet_armed_bare.py.

const FLAG: String = "--armed-body-n45"
const ARTS: PackedStringArray = ["p70", "p55"]
const GUNS: PackedStringArray = ["gloria", "machine_pistol", "pistol"]
const RELOADS: PackedStringArray = ["machine_pistol", "pistol"]  ## Gloria has no reload sheet.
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
## Three of the machine pistol's diagonals, whose twin holds the barrel some 8 texels elsewhere.
const TIPS: Dictionary[String, Vector2] = {
	"p70/rivet_eq_gloria.png:3": Vector2(248.0, 89.0),
	"p70/rivet_eq_gloria.png:4": Vector2(256.0, 88.0),
	"p70/rivet_eq_gloria.png:5": Vector2(263.0, 117.0),
	"p70/rivet_eq_gloria.png:6": Vector2(127.0, 128.0),
	"p70/rivet_eq_gloria_diag.png:0": Vector2(257.0, 152.0),
	"p70/rivet_eq_gloria_diag.png:1": Vector2(214.0, 61.0),
	"p70/rivet_eq_gloria_diag.png:2": Vector2(30.0, 154.0),
	"p70/rivet_eq_gloria_diag.png:3": Vector2(71.0, 60.0),
	"p70/rivet_eq_machine_pistol_diag.png:0": Vector2(176.0, 153.0),
	"p70/rivet_eq_machine_pistol_diag.png:1": Vector2(180.0, 30.0),
	"p70/rivet_eq_machine_pistol_diag.png:3": Vector2(73.0, 31.0),
}
## Guns nobody painted walking or running at the boss pitch: they are carried on the pistol's grids,
## laid into the same arm (tools/art/rivet_armed_gun.py). By gun and grid row, how far the barrel's
## end lies from the pistol's muzzle (texels), and what their walk's cells are wider at each side.
const LENT_ART: String = "p55"
const LENDER: StringName = &"pistol"
const WIDER: float = 18.0
const LENT: Dictionary[String, Vector2] = {
	"gloria:0": Vector2(-13.0, 9.0),
	"gloria:1": Vector2(-12.0, 14.0),
	"gloria:2": Vector2(16.0, -5.0),
	"gloria:3": Vector2(8.0, -14.0),
	"gloria:4": Vector2(12.0, -16.0),
	"gloria:5": Vector2(-17.0, -5.0),
	"gloria:6": Vector2(-17.0, -4.0),
	"gloria:7": Vector2(-18.0, -5.0),
	"machine_pistol:0": Vector2(-16.0, 19.0),
	"machine_pistol:1": Vector2(-15.0, 23.0),
	"machine_pistol:2": Vector2(5.0, 0.0),
	"machine_pistol:3": Vector2(13.0, -2.0),
	"machine_pistol:4": Vector2(0.0, -3.0),
	"machine_pistol:5": Vector2(-8.0, -2.0),
	"machine_pistol:6": Vector2(-7.0, -2.0),
	"machine_pistol:7": Vector2(-5.0, -3.0),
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


## The sheet he has the size of on the strip `path`: under a twin the bare stand's or stride's.
static func stand(path: String) -> String:
	if twin(path) == "":
		return path
	if RivetWalk.cols_of(path) == 0:
		return RivetStand.base(path.get_base_dir().get_file())
	var stride: String = RivetWalk.RUN if RivetWalk.is_run(path) else RivetWalk.STRIP
	return path.get_base_dir().path_join(stride)


## The muzzle `at` of the strip `path`'s cell (px of the muzzle table) as its twin has it: the same
## place under the added rows, or the tip measured on the twin.
static func muzzle(path: String, cell: int, at: Vector2) -> Vector2:
	if at.x < 0.0 or twin(path) == "":
		return at
	var own: String = path.trim_prefix(RivetStrips.DIR)
	var rows: float = RISE.get(own, 0.0)
	var tip: Vector2 = TIPS.get("%s:%d" % [own, cell], at * RivetRes.of(path))
	return (tip + Vector2(0.0, rows)) / RivetRes.of(path)


## The gun on whose walk and run grid the gun `key` is carried under view art `art`: itself, or the
## pistol where nobody painted it in motion (LENT). Step, soles and size are the pistol's then.
static func carrier(art: String, key: StringName) -> StringName:
	return LENDER if art == LENT_ART and on() and LENT.has("%s:0" % key) else key


## The sheet drawn for `sheet` with the gun `rig` holds: a lent grid's own picture of it.
static func held(rig: CutRig, sheet: String) -> String:
	var gun: StringName = _lent(rig)
	if gun == &"" or not sheet.contains("/%s/stand/" % LENT_ART):
		return sheet
	return sheet.replace("_eq_%s_body" % LENDER, "_eq_%s_body" % gun)


## The muzzle `at` measured on grid `path`'s frame, on the barrel of the gun `rig` holds there.
static func barrel(rig: CutRig, path: String, frame: int, at: Vector2) -> Vector2:
	var gun: StringName = _lent(rig)
	if at.x < 0.0 or gun == &"" or not path.contains("/%s/" % LENT_ART):
		return at
	@warning_ignore("integer_division")
	var row: int = frame / RivetWalk.cols_of(path)
	var pad: float = 0.0 if RivetWalk.is_run(path) else WIDER
	return at + LENT["%s:%d" % [gun, row]] + Vector2(pad, 0.0)


static func _lent(rig: CutRig) -> StringName:
	var gun: StringName = WeaponArtKey.of(RivetFrames.weapon_of(rig))
	return gun if carrier(LENT_ART, gun) != gun else &""


static func _fill() -> void:
	for art: String in ARTS:
		for gun: String in GUNS:
			for end: String in ENDS:
				_pair(art, "rivet_eq_%s%s" % [gun, end])
		for gun: String in RELOADS:
			_pair(art, RivetReload.PREFIX + gun)
			_pair(art, RivetReload.PREFIX + gun + "_left")
		for gun: String in GUNS:
			_pair(art, RivetWalk.ARMED + gun)
			_pair(art, RivetWalk.ARMED_RUN + gun)


static func _pair(art: String, name: String) -> void:
	var body: String = "%s%s/stand/%s_body.png" % [RivetStrips.DIR, art, name]
	_twins["%s%s/%s.png" % [RivetStrips.DIR, art, name]] = body
