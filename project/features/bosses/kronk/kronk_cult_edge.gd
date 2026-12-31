class_name KronkCultEdge
extends RefCounted
## n45 (`--cult-apart-n45`, render only, with `--cult-walk-n45`): a cultist who walks in front of
## Kronk, or of the other cultist, is soot on soot. While he stands there he has a thin pale edge
## round his whole outline, the paper line Rivet and the street's foes have (CardKeyline); in the
## open street, where he reads, he has none. The edge is his own parts as a flat silhouette, drawn
## a little off to every side under him, so no line runs inside him.

const ROUND: int = 8
## How far the edge stands out (px at Ink.PX_PER_M), and how strong it is.
const WIDE: float = 1.4
const STRONG: float = 0.8
## How fast it comes and goes (a tick).
const STEP: float = 0.1
## Before Kronk's drawing: full inside, none outside (m to either side; m down the floor).
const SIDE_M: Vector2 = Vector2(2.5, 3.1)
const NEAR_M: Vector2 = Vector2(2.2, 3.0)

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
static var _flat: Texture2D = null

var lit: Dictionary[int, float] = {}


## Null and nothing drawn when off.
static func make() -> KronkCultEdge:
	var on: bool = forced == 1 if forced >= 0 else LaunchArgs.on(GuardApart.FLAG)
	return KronkCultEdge.new() if on else null


## `ticks` sim ticks on.
func step(boss: BossFight, men: Array[BossFight], ticks: int) -> void:
	for f: BossFight in men:
		var was: float = lit.get(f.body.id, 0.0)
		lit[f.body.id] = move_toward(was, want(boss, f, men), STEP * float(ticks))


## 0..1: how much of him is drawn over somebody as dark as he is.
static func want(boss: BossFight, f: BossFight, men: Array[BossFight]) -> float:
	if f.state == BossFight.State.DEFEATED:
		return 0.0
	var d: Vector2 = f.body.pos - boss.body.pos
	var most: float = 0.0
	if d.y >= 0.0:
		most = 1.0 - smoothstep(SIDE_M.x, SIDE_M.y, absf(d.x))
		most *= 1.0 - smoothstep(NEAR_M.x, NEAR_M.y, d.y)
	for o: BossFight in men:
		if o != f and o.state != BossFight.State.DEFEATED and o.body.pos.y < f.body.pos.y:
			most = maxf(most, float(GuardRules.shipped().apart(f, o) < 1.0))
	return most


## Under him, before his own parts are drawn.
func draw(ci: CanvasItem, man: KronkCultFigure, f: BossFight) -> void:
	var k: float = lit.get(f.body.id, 0.0)
	if k <= 0.0:
		return
	var paper: Color = Color(PaletteTokens.shared().color(&"paper"), STRONG * k)
	var upright: float = 1.0 / ViewMode.shared().ground_k()
	var parts: Array[KronkCultFigure.Part] = man.parts(f.body.pos)
	for i: int in ROUND:
		var off: Vector2 = Vector2.from_angle(TAU * i / ROUND) * WIDE
		off.y *= upright
		for p: KronkCultFigure.Part in parts:
			if p.piece != &"chain":
				KronkCult.piece(ci, flat(), p, off, paper)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## The cultist's sheet with every painted texel white.
static func flat() -> Texture2D:
	if _flat == null:
		var sheet: Image = KronkArt.tex(KronkCult.SHEET).get_image()
		if sheet.is_compressed():
			var err: Error = sheet.decompress()
			assert(err == OK)
		sheet.clear_mipmaps()
		sheet.convert(Image.FORMAT_RGBA8)
		var size: Vector2i = sheet.get_size()
		var white: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		white.fill(Color.WHITE)
		var out: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		out.fill(Color(1.0, 1.0, 1.0, 0.0))
		out.blit_rect_mask(white, sheet, Rect2i(Vector2i.ZERO, size), Vector2i.ZERO)
		_flat = ImageTexture.create_from_image(out)
	return _flat
