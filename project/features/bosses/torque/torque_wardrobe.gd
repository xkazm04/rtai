class_name TorqueWardrobe
extends RefCounted
## Torque's own sprite sheets, when they exist: <ART_DIR><p70|p55>/<the thug sheet's file name>.
## The names stay the thug's on purpose: the cast finds a sheet's foot anchors by its file name
## (CastCardKinds), so a sheet restyled cell for cell plants its soles with no new anchor table.
## With no file of his own he wears the thug's (the placeholder).

const ART_DIR: String = "res://features/bosses/torque/art/"
## The pitch folder whose sheets stand in for a pitch that has none of its own yet.
const FALLBACK: String = "p70"
## His own sheets draw a leaner body in the thug's cells: drawn this much larger he stands near
## Rivet's height again (the thug's bulk filled the cell, his wiry frame does not).
const OWN_K: float = 1.25

static var _dressed: Dictionary[CastCards.Sheets, CastCards.Sheets] = {}


## `base` (the thug's sheets for this view) with every sheet of Torque's own that exists in
## ART_DIR in its place; `base` itself when he has none.
static func dressed(base: CastCards.Sheets) -> CastCards.Sheets:
	if not _dressed.has(base):
		var dir: String = ART_DIR + base.walk.get_base_dir().get_file() + "/"  # p70, p55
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


## His own sheet for `path`: in `dir` (this pitch), else the one drawn for FALLBACK (a sheet
## drawn at 70 degrees stands in under the 55-degree boss camera until its own is drawn: it keeps
## its own folder, so its own foot anchors apply), else `path` itself (the thug's).
static func own_or(dir: String, path: String) -> String:
	if path.is_empty():
		return path
	for d: String in [dir, ART_DIR + FALLBACK + "/"]:
		if ResourceLoader.exists(d + path.get_file()):
			return d + path.get_file()
	return path
