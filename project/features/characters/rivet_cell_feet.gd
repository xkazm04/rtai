class_name RivetCellFeet
extends RefCounted
## n17 rivet-strike (owner 2026-11-11: "a hit cell must stand at the walk cell's height, same boot
## line"): a strip whose strike cell draws its swing below his boots is cut with the arc's lowest
## pixel on the cell's foot line, so on that cell the boots float above the walk cells' boot line
## (the katana's side strike: 29 strip px over the 2 px pad, about 15 screen px at 64 px/m; its
## camera strike, the blade reaching down the cell toward the viewer: 118 px, a body height).
## FEET names, per "<art key>/<file>:<cell>", the boots' bottom above the cell bottom in strip
## px (side cells: the lowest boot pixel per 16 px column band with the arc's cream masked; camera
## cells: read off a 10 px ruler, +-5 px, the boots sit beside the blade); a cell not listed
## keeps RivetStrips.foot_px (the p55 side cells: their boots already on the pad).
## `--rivet-cell-feet=off` (CastFlags) = before.

const FEET: Dictionary[String, float] = {
	"p70/rivet_eq_katana.png:5": 31.0,
	"p70/rivet_eq_katana.png:6": 120.0,
	"p70/rivet_eq_plasma_sword.png:5": 23.0,
	"p70/rivet_eq_plasma_sword.png:6": 78.0,
	# n34 reach: 43 more rows below the cells (cell 6's saw is longer): 29 -> 72, 75 -> 118
	"p70/rivet_eq_chainsaw.png:5": 72.0,
	"p70/rivet_eq_chainsaw.png:6": 118.0,
	"p70/rivet_eq_electro_baton.png:5": 18.0,
	"p70/rivet_eq_electro_baton.png:6": 57.0,
	"p55/rivet_eq_katana.png:6": 46.0,
	"p55/rivet_eq_plasma_sword.png:6": 34.0,
	"p55/rivet_eq_chainsaw.png:6": 18.0,
	"p55/rivet_eq_electro_baton.png:6": 30.0,
	# n17 DEFECTS #14: a gun's camera fire cell was cut with its painted flash (hanging down the cell
	# toward the viewer) on the foot line, so he stood up to a body height above it for the shot.
	# Boots read off the flashless cells (asset lane it454) at 2x with a 10 px ruler, +-3 px.
	"p70/rivet_eq_pistol.png:6": 38.0,
	"p70/rivet_eq_machine_pistol.png:6": 15.0,
	"p70/rivet_eq_gatling.png:6": 43.0,
	"p70/rivet_eq_plasma_rifle.png:6": 66.0,
	"p70/rivet_eq_hand_cannon.png:6": 29.0,
	"p70/rivet_eq_gloria.png:6": 38.0,
	"p70/rivet_eq_electro_gun.png:6": 32.0,
	"p55/rivet_eq_gatling.png:6": 24.0,
	"p55/rivet_eq_plasma_rifle.png:6": 10.0,
	# n17 item 3 (DEFECTS #20): the wind-up and left strike cells stood under their armed walk's
	# boot line at 64 px/m (the lowest rust pixel from his ground point, +-60 px: plasma walk -9,
	# wind-up -5): each such cell 0 is seated on the WALK's boot line, which the walk grids draw
	# higher than the cells' own drawn boots (about 1.33 screen px per strip px, 0.89 on x1.5 cells).
	"p70/rivet_eq_plasma_sword_windup.png:0": -1.0,
	"p70/rivet_eq_electro_baton_windup.png:0": -3.0,  # 7 px under the walk's line
	"p70/rivet_eq_chainsaw_windup.png:0": -2.5,  # 4 px (x1.5 cells)
	"p70/rivet_eq_plasma_sword_left_windup.png:0": -1.0,  # 4 px
	"p70/rivet_eq_plasma_sword_left_strike.png:0": 0.0,  # 3 px
	"p70/rivet_eq_electro_baton_left_windup.png:0": -2.0,  # 5 px
	"p70/rivet_eq_electro_baton_left_strike.png:0": -3.0,  # 7 px
}

static var enabled: bool = true


## Shows `cell` of `card`'s strip and seats it on its own foot line (the strip's pad elsewhere).
static func show(card: Sprite2D, cell: int) -> void:
	card.frame = cell
	RivetGunDiag.seat(card, cell)  # n17: a gun's diagonal cell on his helmet, not its canvas
	var path: String = str(card.get_meta(RivetFrames.ON, ""))
	if card.texture == null or not (_listed(path, 0) or _listed(path, 5) or _listed(path, 6)):
		return
	card.offset.y = foot_of(path, cell) - card.texture.get_height() / float(card.vframes)


## The boots' pad of `cell` in the strip at `path` (strip px): the listed value, else the strip's.
static func foot_of(path: String, cell: int) -> float:
	var key: String = _key(path, cell)
	return FEET[key] if enabled and FEET.has(key) else RivetStrips.foot_px(path)


static func _key(path: String, cell: int) -> String:
	return "%s/%s:%d" % [path.get_base_dir().get_file(), path.get_file(), cell]


static func _listed(path: String, cell: int) -> bool:
	return FEET.has(_key(path, cell))
