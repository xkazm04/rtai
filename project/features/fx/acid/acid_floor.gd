class_name AcidFloor
extends ArenaFloorView
## The yard under --acid-look=on: a deck of patinated copper plates hung over a machine city that
## drifts far below, with pipe parapets and machines for cover. The boxes are the yard's own: only
## their drawing changes. Reads the sim, never writes it.

const PLATE_M: float = 5.5
const CELL_PX: float = 512.0
## Cut off each plate's rim (px of its cell): thinner seams, a calmer floor.
const TRIM_PX: float = 5.0
## The lighter ground a hostile stands on, so a dark figure reads in the shade too.
const FOOT_M: float = 1.25
const FOOT: Color = Color(0.86, 1.0, 0.72, 0.055)
const FOOT_STEPS: int = 6
const BEAM_TINT: Color = Color(0.62, 0.56, 0.7)
const KERB: Color = Color(0.16, 0.05, 0.19)
const LAMP_W_M: float = 0.62
const TANK_W_M: float = 2.6
const WALL_H_M: float = 1.6
## The deck's side, down into the dark: bands of (ground metres drawn, tint).
const SIDE: Array[Vector2] = [Vector2(1.6, 0.85), Vector2(1.5, 0.55), Vector2(1.7, 0.3)]
const SIDE_TINT: Color = Color(0.82, 0.36, 0.86)
const SHADOW: Color = Color(0.11, 0.03, 0.14, 0.62)

const RIG_SHADOW: Color = Color(1.8, 1.4, 2.2, 0.55)

var rules: AcidRules = AcidRules.shipped()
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


func _draw() -> void:
	super()
	var yard: ArenaStage = stage as ArenaStage
	if yard == null:
		return
	for foe: Fighter in yard.arena.hostiles:
		if foe.alive():
			for k: int in FOOT_STEPS:
				var r: float = FOOT_M * (k + 1.0) / FOOT_STEPS
				draw_circle(Ink.px(foe.pos), r * Ink.PX_PER_M, FOOT)


func _ground(ci: CanvasItem, arena: ArenaStage) -> void:
	if arena == null:
		return
	for a: ArenaPlan.Area in arena.plan.areas:
		_side(ci, a.rect.grow(1.0))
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


func _plate(ci: CanvasItem, sheet: Texture2D, pick: Vector2i, mid: Vector2) -> void:
	var src: Vector2 = Vector2(pick.x % 3, floorf(pick.x / 3.0)) * CELL_PX
	var side: Vector2 = Vector2.ONE * PLATE_M * Ink.PX_PER_M
	ci.draw_set_transform(Ink.px(mid), pick.y * PI * 0.5)
	var cut: Rect2 = Rect2(src, Vector2.ONE * CELL_PX).grow(-TRIM_PX)
	ci.draw_texture_rect_region(sheet, Rect2(-side * 0.5, side), cut)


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
		_plate(ci, _plates, Vector2i(int(x * 3.0) & 3, 0), Vector2(x, r.position.y - 3.0))
		x += PLATE_M
	ci.draw_set_transform(Vector2.ZERO)
	for row: Dictionary in rules.rows("tanks"):
		_stand(ci, "tank", rules.vec(row, "at"), TANK_W_M)


## A card standing with its foot at `at` (m).
func _stand(ci: CanvasItem, card: String, at: Vector2, w_m: float) -> void:
	var art: Texture2D = _cover[card]
	var size: Vector2 = Vector2(w_m, w_m * art.get_height() / art.get_width()) * Ink.PX_PER_M
	ci.draw_texture_rect(art, Rect2(Ink.px(at) - Vector2(size.x * 0.5, size.y), size), false)


## The deck's south side under its edge, in hard steps down to the dark.
func _side(ci: CanvasItem, r: Rect2) -> void:
	var y: float = r.end.y
	for band: Vector2 in SIDE:
		var x: float = r.position.x
		while x < r.end.x:
			var w: float = minf(PLATE_M, r.end.x - x)
			var src: Rect2 = Rect2(0.0, 0.0, CELL_PX * w / PLATE_M, CELL_PX * 0.8)
			var dst: Rect2 = Rect2(Ink.px(Vector2(x, y)), Vector2(w, band.x) * Ink.PX_PER_M)
			ci.draw_texture_rect_region(_plates, dst, src, (SIDE_TINT * band.y).clamp())
			x += PLATE_M
		y += band.x


func _cast(ci: CanvasItem, at: Vector2, p: ArenaStation.Prop) -> void:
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
		_parapet(ci, r)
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


## The coping beam on a plum kerb, lifted by its height.
func _parapet(ci: CanvasItem, r: Rect2) -> void:
	var mid: Vector2 = ci.get_global_transform() * r.get_center()
	var up: float = -ViewMode.shared().lift_at(mid, WALL_H_M).y
	ci.draw_rect(Rect2(r.position.x, r.end.y - up, r.size.x, up), KERB)
	var top: Rect2 = Rect2(r.position - Vector2(0.0, up), r.size)
	var along: bool = r.size.x >= r.size.y
	var length: float = maxf(r.size.x, r.size.y)
	var wide: float = minf(r.size.x, r.size.y)
	var run: float = wide * _beam.get_width() / _beam.get_height()
	ci.draw_set_transform(
		top.position if along else Vector2(top.end.x, top.position.y), 0.0 if along else PI * 0.5
	)
	var x: float = 0.0
	while x < length:
		var w: float = minf(run, length - x)
		var src: Vector2 = Vector2(_beam.get_width() * w / run, _beam.get_height())
		ci.draw_texture_rect_region(
			_beam, Rect2(x, 0.0, w, wide), Rect2(Vector2.ZERO, src), BEAM_TINT
		)
		x += run
	ci.draw_rect(Rect2(0.0, 0.0, length, wide), Ink.INK, false, Ink.LINE_PX * 1.5)
	ci.draw_set_transform(Vector2.ZERO)
