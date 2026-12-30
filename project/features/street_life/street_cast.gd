class_name StreetCast
extends Node2D
## Draws the bystanders (n43 street) from the crowd's own walk and reaction sheets: one node, one
## _draw, sorted by their feet, over the faces at the windows. No keyline and a greyed tint:
## the fighters' paper rim stays theirs. The awnings hang over them as items of their own (n45).

const DIR: String = "res://features/characters/art/view/p70/ped_%s_%s.png"
const WALK: String = "walk"
## pose -> the crowd's reaction sheet that reads as it when nobody is hurt.
const POSES: Dictionary[StringName, String] = {
	&"fling": "hit", &"hush": "jab_hit", &"brace": "heavy_hit"
}
## The figure's height on the ground plane (px) and the reaction sheets' taller cells against it.
const HEIGHT_PX: float = 1.7 * SimConst.PX_PER_M
const FOOT_Y: float = 0.985
const CARD: String = "res://features/characters/art/view/p55/ped_%s_card.png"
const CARDS: Dictionary[String, String] = {"suit": "hair", "elder": "bald"}
const FACE_PX: float = 31.0
const CONTACT_PX: float = 11.0
## Somebody behind glass, in a dark room.
const GLASS: Color = Color(0.62, 0.58, 0.58)
const TINT: Color = Color(0.80, 0.77, 0.74)
const INKED: Color = Color(0.16, 0.13, 0.15)

var places: Array[StreetPlace] = []
var env: StreetEnv
## World px drawn: people outside it cost nothing.
var view: Rect2 = Rect2()
## People drawn this frame (tests and the journal's count).
var drawn: int = 0
var _awnings: Dictionary[StreetPlace, StreetAwningArt] = {}
var _tex: Dictionary[String, Texture2D] = {}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## Every sheet this front's people use, asked of a worker thread before they are first drawn.
static func warm(place: StreetPlace) -> void:
	for f: StreetFace in place.faces:
		StreetStrips.prefetch(CARD % CARDS.get(f.who, f.who))
	for p: StreetPerson in place.people:
		_warm_body(p.who)


static func _warm_body(who: String) -> void:
	StreetStrips.prefetch(DIR % [who, WALK])
	for pose: StringName in POSES:
		StreetStrips.prefetch(DIR % [who, POSES[pose]])


func add_place(p: StreetPlace) -> void:
	var art: StreetAwningArt = StreetAwningArt.mount(self, p)
	if art != null:
		_awnings[p] = art


func drop_place(p: StreetPlace) -> void:
	if _awnings.has(p):
		_awnings[p].queue_free()
		@warning_ignore("return_value_discarded")
		_awnings.erase(p)


## Once a drawn tick, after `view` is set.
func refresh() -> void:
	for p: StreetPlace in _awnings:
		_awnings[p].refresh(view)
	queue_redraw()


func _draw() -> void:
	drawn = 0
	for place: StreetPlace in places:
		for f: StreetFace in place.faces:
			if f.up > 0.0 and view.has_point(f.rect.end):
				_face(f)
	draw_set_transform(Vector2.ZERO)
	var out: Array[StreetPerson] = []
	for place: StreetPlace in places:
		for p: StreetPerson in place.people:
			if not p.hidden() and view.has_point(p.pos):
				out.append(p)
	out.sort_custom(func(a: StreetPerson, b: StreetPerson) -> bool: return a.pos.y < b.pos.y)
	for p: StreetPerson in out:
		_person(p)
	drawn = out.size()
	draw_set_transform(Vector2.ZERO)


func _person(p: StreetPerson) -> void:
	var sheet: String = POSES.get(p.pose, WALK)
	var tex: Texture2D = _sheet(DIR % [p.who, sheet])
	if tex == null:
		return
	var f: Vector2i = RigHeadCard.frame_of(p.face * PI * 0.25)
	var grid: Vector2 = Vector2(RigHeadCard.FRAMES, 4.0 if sheet == WALK else 1.0)
	var cell: Vector2 = tex.get_size() / grid
	var h: float = HEIGHT_PX * p.size_k * _fill(p.who, sheet)
	var size: Vector2 = Vector2(cell.x / cell.y * h, h)
	var breath: float = 1.0 + 0.008 * sin((env.tick + p.salt * 400.0) * 0.045)
	draw_set_transform(p.pos)
	if p.seen > 0.3:
		_contact()
	var flip: float = -1.0 if f.y == 1 else 1.0
	draw_set_transform(p.pos, 0.0, Vector2(flip, breath))
	var row: int = p.frame if sheet == WALK else 0
	var src: Rect2 = Rect2(Vector2(f.x * cell.x, row * cell.y), cell)
	var tint: Color = INKED.lerp(TINT, p.seen)
	tint.a = minf(p.seen * 2.0, 1.0)
	var dst: Rect2 = Rect2(Vector2(-size.x * 0.5, -size.y * FOOT_Y), size)
	draw_texture_rect_region(tex, dst, src, tint)
	StreetPropArt.held(self, p, env.tick, flip)
	draw_set_transform(p.pos)
	if p.umbrella > 0.0:
		StreetPropArt.umbrella(self, Vector2(2.0 * flip, -h * 0.9), p.umbrella, p.salt)
	StreetPropArt.mark(self, p, h, flip)


## The head card, cut by the sill it stands behind.
func _face(f: StreetFace) -> void:
	var tex: Texture2D = _sheet(CARD % CARDS.get(f.who, f.who))
	if tex == null:
		return
	var cell: Vector2 = Vector2(tex.get_width() / float(RigHeadCard.FRAMES), tex.get_height())
	var h: float = minf(f.rect.size.y * 0.92, FACE_PX)
	var w: float = h * cell.x / cell.y
	var x: float = lerpf(f.rect.position.x + w * 0.5, f.rect.end.x - w * 0.5, f.salt)
	var at: Vector2 = Vector2(x, f.rect.end.y - f.up * h)
	draw_set_transform(at, 0.0, Vector2(-1.0 if f.flip else 1.0, 1.0))
	var src: Rect2 = Rect2(f.turn * cell.x, 0.0, cell.x, cell.y * f.up)
	draw_texture_rect_region(tex, Rect2(-w * 0.5, 0.0, w, f.up * h), src, GLASS)


func _contact() -> void:
	ContactPrint.draw(self, CONTACT_PX)


static func _fill(who: String, sheet: String) -> float:
	var file: String = "ped_%s_%s.png" % [who, sheet]
	if sheet == WALK:
		return StreetWalkerCards.WALK_FILL.get(file, 1.0)
	return StreetWalkerHit.FILL.get("ped_%s_hit.png" % who, 1.0)


func _sheet(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = StreetStrips.get_tex(path) if ResourceLoader.exists(path) else null
	return _tex[path]
