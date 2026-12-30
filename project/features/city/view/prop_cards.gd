class_name PropCards
extends RefCounted
## The city's street props standing up under an angled view (night n8, lane city): a `props` row
## draws as a card from its five-facing strip (p55 / p70, tools/art/city_prop_cut.py) by the
## command's turn (other side mirrored), foot on the footprint's south edge. Render only.

const FACINGS: int = 5
const TABLE: String = "res://data/tables/city_facades.json"
## The arenas' cover (ArenaFloorView) and quest 1's stage props (StageView) as street cards.
const ARENA_KIND: Dictionary[String, String] = {
	"cover_low": "crate_stack",
	"cover_high": "dumpster",
	"cone": "traffic_cone",
	"payphone": "payphone",
	"dumpster": "dumpster",
}
## The ground under an arena card: its footprint in the print's ink, see-through.
const ARENA_SHADOW: Color = Color(0.090, 0.075, 0.106, 0.35)

## The by-name set for drawers outside the streamed city (the arena's cover, quest 1's stage).
static var _named: Dictionary[String, PropCards] = {}
static var _table: Dictionary = {}

var _strip: Dictionary[int, Texture2D] = {}
## optional (`print_art`): the strip pre-printed the world's way (tools/art/print_twin.py) for a
## canvas under the item print (PropOcclusion's redraw: it snaps orange crates to vermilion)
var _print: Dictionary[int, Texture2D] = {}
var _use_print: bool = false
var _cell_w_px: Dictionary[int, float] = {}
var _turn: Dictionary[int, float] = {}
## optional per row: `foot_m` (a lamp's post base, px from the flat art's centre), `mirror`
var _foot: Dictionary[int, Vector2] = {}
var _mirror: Dictionary[int, bool] = {}
var _names: Array[String] = []


## props: the table's `props` rows by city_textures name; names: the texture names by id.
static func make(
	props: Dictionary, names: Array[String], art: String, fallback: Dictionary
) -> PropCards:
	var out: PropCards = PropCards.new()
	out._names = names
	for t: int in names.size():
		if not props.has(names[t]):
			continue
		var row: Dictionary = props[names[t]]
		var tex: Texture2D = art_texture(str(row["art"]), art, fallback)
		if tex == null:
			continue
		var w_m: float = row.get("cell_w_m_" + art, row["cell_w_m"])  # a pitch's own strip width
		var turns: float = row.get("turn", 0.0)
		out._strip[t] = tex
		if row.has("print_art"):
			out._print[t] = art_texture(str(row["print_art"]), art, fallback)  # null: none
		out._cell_w_px[t] = w_m * SimConst.PX_PER_M
		out._turn[t] = turns * PI * 0.5
		if row.has("foot_m"):
			var f: Array = row["foot_m"]
			var fx: float = f[0]
			var fy: float = f[1]
			out._foot[t] = Vector2(fx, fy) * SimConst.PX_PER_M
		if row.get("mirror", false):
			out._mirror[t] = true
	return out


## The table's props by name for this run's view; null under a flat view or a perspective top_lift.
static func named() -> PropCards:
	var view: ViewMode = ViewMode.shared()
	return null if view.is_flat() or view.eye_h_m > 0.0 else of_art(view.art)


## The by-name set of `art`, built once and kept (n45: the swap to the boss pitch built it anew).
static func of_art(art: String) -> PropCards:
	if not _named.has(art) and not table().is_empty():
		var props: Dictionary = table().get("props", {})
		var fb: Dictionary = table().get("art_fallback", {})
		_named[art] = make(props, Array(props.keys(), TYPE_STRING, &"", null), art, fb)
	return _named.get(art)


static func table() -> Dictionary:
	var parser: JSON = JSON.new()
	if _table.is_empty() and parser.parse(FileAccess.get_file_as_string(TABLE)) == OK:
		_table = parser.data
	return _table


## Draws the card of the prop called `name` facing the camera on `ci` (from its _draw), its foot at
## `foot` px, at `px_per_m`; false when the table has no such card. Transform left at identity.
func draw_named(ci: CanvasItem, name: String, foot: Vector2, px_per_m: float) -> bool:
	var t: int = _names.find(name)
	if t < 0 or not _strip.has(t):
		return false
	_draw_ci(ci, t, 0.0, foot, _cell_w_px[t] * px_per_m / SimConst.PX_PER_M)
	return true


## named().draw_on(ci, kind, r) under this run's view; false under a flat or perspective view.
static func stand(ci: CanvasItem, kind: String, r: Rect2) -> bool:
	var cards: PropCards = named()
	return cards != null and cards.draw_on(ci, kind, r)


## Draws the card for an arena cover `kind` (ARENA_KIND) on ground rect `r` (px, ci's _draw) over a
## footprint shadow, r's long side wide, side-on when r runs north-south; false for any other kind.
func draw_on(ci: CanvasItem, kind: String, r: Rect2) -> bool:
	var t: int = _names.find(ARENA_KIND.get(kind, ""))
	if t < 0 or not _strip.has(t):
		return false
	RenderingServer.canvas_item_add_rect(ci.get_canvas_item(), r, ARENA_SHADOW)
	var rot: float = 0.0 if r.size.x >= r.size.y else PI * 0.5
	_draw_ci(ci, t, rot, Vector2(r.get_center().x, r.end.y), maxf(r.size.x, r.size.y))
	return true


## Draws prop t on `ci` (from its _draw), the print twin under the item print, transform reset.
func _draw_ci(ci: CanvasItem, t: int, rot: float, foot: Vector2, w: float) -> void:
	var item: RID = ci.get_canvas_item()
	_use_print = _print.get(t) != null and item_printed(ci)
	draw(item, t, rot, foot, w)
	_use_print = false
	RenderingServer.canvas_item_add_set_transform(item, Transform2D.IDENTITY)


## The screen rect (ci's local px) draw_on's card for cover `kind` on ground rect `r` covers (the
## cell over the footprint's south edge); empty under a flat or perspective view or with no card.
static func stand_rect(kind: String, r: Rect2) -> Rect2:
	return PropCardPolys.card_rect(named(), str(ARENA_KIND.get(kind, "")), r)


## stand_rect's card as its opaque outline(s), same space (PropOcclusion's cut; PropCardPolys).
static func stand_polys(kind: String, r: Rect2) -> Array[PackedVector2Array]:
	return PropCardPolys.of(named(), str(ARENA_KIND.get(kind, "")), r, stand_rect(kind, r))


## True when `ci` draws through the actor layer's item print (look_d4_item), not the world print.
static func item_printed(ci: CanvasItem) -> bool:
	var m: ShaderMaterial = ci.material as ShaderMaterial
	return m != null and m.shader != null and m.shader.resource_path == PrintStage.ITEM_SHADER


## The art at `path` with `<art>` set to the view's art key, else its fallback key's; null if none.
static func art_texture(path: String, art: String, fallback: Dictionary) -> Texture2D:
	var want: String = art if art != "" else str(fallback.get("", "p55"))
	for key: String in [want, str(fallback.get(want, want))]:
		var p: String = path.replace("<art>", key)
		if ResourceLoader.exists(p):
			return load(p)
	Log.warn("city", "no art for %s at %s" % [path, art])
	return null


func has(t: int) -> bool:
	return _strip.has(t)


func size() -> int:
	return _strip.size()


## The draw bands by texture with the standing props moved to the roofs band (4).
func bands(band_of: PackedByteArray) -> PackedByteArray:
	var out: PackedByteArray = band_of.duplicate()
	for t: int in _strip:
		out[t] = 4
	return out


## The strip cell for a command's turn and whether it is mirrored (the art's front faces south at
## turn 0, plus the row's `turn` quarter turns).
func facing(t: int, rot: float) -> Vector2i:
	var ang: float = wrapf(rot + _turn[t], -PI, PI)
	var idx: int = clampi(roundi(absf(ang) / (PI * 0.25)), 0, FACINGS - 1)
	var flip: bool = ang < -0.01 and idx > 0 and idx < FACINGS - 1
	return Vector2i(idx, 1 if flip != (idx > 0 and idx < FACINGS - 1 and _mirror.has(t)) else 0)


## The card's foot in world px for a command at ground centre `at` with footprint `ext` px: the
## row's `foot_m` turned with the command, else the footprint's south-edge centre.
func foot_at(t: int, rot: float, at: Vector2, ext: Vector2) -> Vector2:
	if _foot.has(t):
		return at + _foot[t].rotated(rot)
	return at + Vector2(0.0, ext.y * 0.5)


## Draws prop t's card into `item`; `foot` is the footprint's south-edge centre in world px; `w`
## the cell's width in px (default: the table's, at the city's scale).
func draw(item: RID, t: int, rot: float, foot: Vector2, w: float = -1.0) -> void:
	var strip: Texture2D = _print[t] if _use_print else _strip[t]
	var cell: Vector2 = Vector2(strip.get_width() / float(FACINGS), strip.get_height())
	w = _cell_w_px[t] if w < 0.0 else w
	var h: float = w * cell.y / cell.x / ViewMode.shared().ground_k()
	var f: Vector2i = facing(t, rot)
	var src: Rect2 = Rect2(Vector2(cell.x * f.x, 0.0), cell)
	var dst: Rect2 = Rect2(-w * 0.5, -h, w, h)
	# a mirrored facing flips the basis (a negative rect size shifts the card instead of flipping)
	var xf: Transform2D = Transform2D(Vector2(-1.0 if f.y == 1 else 1.0, 0.0), Vector2.DOWN, foot)
	RenderingServer.canvas_item_add_set_transform(item, xf)
	RenderingServer.canvas_item_add_texture_rect_region(item, dst, strip.get_rid(), src)
