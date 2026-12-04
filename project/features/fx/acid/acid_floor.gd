class_name AcidFloor
extends ArenaFloorView
## The yard under --acid-look=on: a deck of patinated copper plates hung over a machine city that
## drifts far below, with pipe parapets and machines for cover. The boxes are the yard's own: only
## their drawing changes. Reads the sim, never writes it.

const PLATE_M: float = 5.5
const CELL_PX: float = 512.0
## Cut off each plate's rim (px of its cell): thinner seams, a calmer floor.
const TRIM_PX: float = 5.0
## The lighter ground a fighter stands on, so a dark figure reads in the shade too.
const FOOT_M: float = 1.5
const RIVET_FOOT_M: float = 2.3
const FOOT: Color = Color(0.86, 1.0, 0.72, 0.55)
const LAMP_W_M: float = 0.62
const TANK_W_M: float = 2.6
const LEDGE_TINT: Color = Color(0.34, 0.2, 0.38)
const SHADOW: Color = Color(0.11, 0.03, 0.14, 0.62)

const RIG_SHADOW: Color = Color(1.8, 1.4, 2.2, 0.55)

var rules: AcidRules = AcidRules.shipped()
var _foot: GradientTexture2D = _disc()
var _beam: Texture2D = preload("res://features/fx/acid/art/parapet.png")
var _plates: Texture2D = preload("res://features/fx/acid/art/deck_plates.png")
var _special: Texture2D = preload("res://features/fx/acid/art/deck_special.png")
var _cover: Dictionary[String, Texture2D] = {}


func _ready() -> void:
	super()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for row: Dictionary in rules.rows("cover"):
		_cover[rules.table.text(row, "kind")] = rules.art(row, "art")
	for card: String in ["lamp", "tank", "cast_b1", "cast_b2"]:  # held: a canvas keeps no texture
		_cover[card] = load("res://features/fx/acid/art/%s.png" % card)
	var depth: AcidDepth = AcidDepth.new()
	depth.rules = rules
	add_child(depth)


static func _disc() -> GradientTexture2D:
	var out: GradientTexture2D = GradientTexture2D.new()
	out.fill = GradientTexture2D.FILL_RADIAL
	out.fill_from = Vector2(0.5, 0.5)
	out.fill_to = Vector2(1.0, 0.5)
	out.gradient = Gradient.new()
	out.gradient.set_color(0, FOOT)
	out.gradient.set_color(1, Color(FOOT, 0.0))
	out.gradient.set_offset(0, 0.45)
	return out


func _draw() -> void:
	super()
	var yard: ArenaStage = stage as ArenaStage
	if yard == null:
		return
	_lit_ground(yard.arena.rivet, RIVET_FOOT_M)
	for foe: Fighter in yard.arena.hostiles:
		if foe.alive():
			_lit_ground(foe, FOOT_M)


func _lit_ground(who: Fighter, reach_m: float) -> void:
	var half: Vector2 = Vector2.ONE * reach_m * Ink.PX_PER_M
	var mid: Vector2 = Ink.px(who.pos + ShotLift.up_m())
	draw_texture_rect(_foot, Rect2(mid - half, half * 2.0), false)


func _ground(ci: CanvasItem, arena: ArenaStage) -> void:
	if arena == null:
		return
	for a: ArenaPlan.Area in arena.plan.areas:
		AcidRim.side(ci, _plates, a.rect.grow(1.0))
		_ledge(ci, a.rect)
		_deck(ci, a.rect)
	_rigging(ci)
	_props(ci, arena)
	for row: Dictionary in rules.rows("lamps"):  # the bulbs stand on the parapet
		_stand(ci, "lamp", rules.vec(row, "at"), LAMP_W_M)


func _deck(ci: CanvasItem, r: Rect2) -> void:
	var special: Dictionary[Vector2i, Vector2i] = {}
	for row: Dictionary in rules.rows("plates"):
		special[Vector2i(rules.vec(row, "at"))] = Vector2i(rules.vec(row, "cell_turn"))
	var n: Vector2i = Vector2i((r.size / PLATE_M).ceil())
	for x: int in n.x:
		for y: int in n.y:
			var at: Vector2i = Vector2i(x, y)
			var mix: int = absi(hash(at * 7 + Vector2i(3, 11)))
			var pick: Vector2i = special.get(at, Vector2i(mix % 6, (mix / 6) % 4))
			var mid: Vector2 = r.position + (Vector2(at) + Vector2.ONE * 0.5) * PLATE_M
			_plate(ci, _special if special.has(at) else _plates, pick, mid)
	ci.draw_set_transform(Vector2.ZERO)


func _plate(
	ci: CanvasItem, sheet: Texture2D, pick: Vector2i, mid: Vector2, tint: Color = Color.WHITE
) -> void:
	var src: Vector2 = Vector2(pick.x % 3, floorf(pick.x / 3.0)) * CELL_PX
	var side: Vector2 = Vector2.ONE * PLATE_M * Ink.PX_PER_M
	ci.draw_set_transform(Ink.px(mid), pick.y * PI * 0.5)
	var cut: Rect2 = Rect2(src, Vector2.ONE * CELL_PX).grow(-TRIM_PX)
	ci.draw_texture_rect_region(sheet, Rect2(-side * 0.5, side), cut, tint)


## The overhead rigging's own shadow across the deck, in the abyss's plum.
func _rigging(ci: CanvasItem) -> void:
	for row: Dictionary in rules.rows("shadows"):
		var art: Texture2D = _cover[rules.table.text(row, "art")]
		var w: float = rules.num(row, "w_m") * Ink.PX_PER_M
		var size: Vector2 = Vector2(w, w * art.get_height() / art.get_width())
		ci.draw_set_transform(Ink.px(rules.vec(row, "at")), rules.num(row, "turn"))
		ci.draw_texture_rect(art, Rect2(-size * 0.5, size), false, RIG_SHADOW)
	ci.draw_set_transform(Vector2.ZERO)


## Behind the north parapet: a service ledge with the tanks that feed the yard.
func _ledge(ci: CanvasItem, r: Rect2) -> void:
	var x: float = r.position.x + PLATE_M * 0.5
	while x < r.end.x:
		var pick: Vector2i = Vector2i(int(x * 3.0) & 3, 0)
		_plate(ci, _plates, pick, Vector2(x, r.position.y - 3.0), LEDGE_TINT)
		x += PLATE_M
	ci.draw_set_transform(Vector2.ZERO)
	for row: Dictionary in rules.rows("tanks"):
		_stand(ci, "tank", rules.vec(row, "at"), TANK_W_M)


## A card standing with its foot at `at` (m).
func _stand(ci: CanvasItem, card: String, at: Vector2, w_m: float) -> void:
	var art: Texture2D = _cover[card]
	var size: Vector2 = Vector2(w_m, w_m * art.get_height() / art.get_width()) * Ink.PX_PER_M
	ci.draw_texture_rect(art, Rect2(Ink.px(at) - Vector2(size.x * 0.5, size.y), size), false)


func _cast(ci: CanvasItem, at: Vector2, p: ArenaStation.Prop) -> void:
	if p.kind == "wall_high" and (at.x > p.size.x or at.y > p.size.y):
		return  # the south and east walls would throw theirs off the deck
	var r: Rect2 = Rect2(Ink.px(at - p.size * 0.5), p.size * Ink.PX_PER_M)
	var off: Vector2 = Vector2(0.9, 0.7) * PROP_H_M.get(p.kind, 0.0) * 0.7 * Ink.PX_PER_M
	var hull: PackedVector2Array = PackedVector2Array(
		[
			Vector2(r.end.x, r.position.y),
			Vector2(r.end.x, r.position.y) + off,
			r.end + off,
			Vector2(r.position.x, r.end.y) + off,
			Vector2(r.position.x, r.end.y),
			r.end
		]
	)
	ci.draw_colored_polygon(hull, SHADOW)


func _prop(ci: CanvasItem, at: Vector2, p: ArenaStation.Prop) -> void:
	var r: Rect2 = Rect2(Ink.px(at - p.size * 0.5), p.size * Ink.PX_PER_M)
	if p.kind == "wall_high":
		AcidRim.parapet(ci, _beam, r)
		return
	var key: String = p.kind + ("_tall" if p.size.y > p.size.x else "")
	if not _cover.has(key):
		super(ci, at, p)
		return
	var art: Texture2D = _cover[key]
	var wide: float = r.size.x * 1.08
	var tall: float = wide * art.get_height() / art.get_width()
	ci.draw_rect(r, SHADOW)
	ci.draw_texture_rect(
		art, Rect2(r.get_center().x - wide * 0.5, r.end.y - tall, wide, tall), false
	)
