class_name TorqueWardrobe
extends RefCounted
## Torque's own sprite sheets, when they exist: <ART_DIR><view art>/<the thug sheet's file name>.
## The names stay the thug's on purpose: the cast finds a sheet's foot anchors by its file name
## (CastCardKinds), so a sheet restyled cell for cell plants its soles with no new anchor table.
## With no file of his own he wears the thug's (the placeholder).

const ART_DIR: String = "res://features/bosses/torque/art/"

static var _dressed: Dictionary[CastCards.Sheets, CastCards.Sheets] = {}


## `base` (the thug's sheets for this view) with every sheet of Torque's own that exists in
## ART_DIR in its place; `base` itself when he has none.
static func dressed(base: CastCards.Sheets) -> CastCards.Sheets:
	if not _dressed.has(base):
		var dir: String = ART_DIR + ViewMode.shared().art + "/"
		var own: CastCards.Sheets = CastCards.Sheets.new()
		own.archetype = base.archetype
		own.body_scale = base.body_scale
		own.build_jitter = base.build_jitter
		own.walk = own_or(dir, base.walk)
		own.run = base.run
		own.attack = own_or(dir, base.attack)
		own.stomp = base.stomp
		own.strike = base.strike
		own.hit = own_or(dir, base.hit)
		own.fall = own_or(dir, base.fall)
		var same: bool = own.walk == base.walk and own.attack == base.attack
		_dressed[base] = base if same and own.hit == base.hit and own.fall == base.fall else own
	return _dressed[base]


## `dir` + the file name of `path` when that file exists, else `path`.
static func own_or(dir: String, path: String) -> String:
	var mine: String = dir + path.get_file()
	return mine if not path.is_empty() and ResourceLoader.exists(mine) else path
