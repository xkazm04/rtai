class_name ArenaEdge
extends Node2D
## n45 (`--arena-edge-n45`): what lies beside a boss's floor. A kerb round every floor of the yard,
## the city's slabs from there to the yard's end, and houses all round it: fronts along the north,
## roofs on the other sides, so that the eye finds an end (data/tables/arena_edge.json,
## gtai.arena_edge/1). The gauntlet's art, no picture of its own. Paint only: the slabs lie under
## the arena's floor, the houses on it, and the cast's canvas is above both, so nobody is hidden.
## It stops nobody. Drawn once: nothing here moves.

const FLAG: String = "--arena-edge-n45"
const TABLE: String = "res://data/tables/arena_edge.json"
const SCHEMA: String = "gtai.arena_edge/1"
## One slab picture and one kerb picture are this wide (m); the kerb's own rim within its picture.
const SLAB_M: float = 4.0
const KERB_M: float = 0.45
const KERB_RIM: Vector2 = Vector2(0.712, 0.051)
## The dark gap between two houses, on each side (m).
const GAP_M: float = 0.12

## In metres of the world.
var yard: Rect2 = Rect2()
var floors: Array[Rect2] = []
## Houses inside the yard, on a solid box of the arena's.
var blocks: Array[Rect2] = []
var fronts: Array[String] = []
var lot_m: float = 12.0
var depth_m: float = 32.0
## Greys the art is drawn in: the slabs print a step under the paper, the stone and the roofs lower.
var slab_tone: Color = Color.WHITE
var kerb_tone: Color = Color.WHITE
var roof_tone: Color = Color.WHITE
var _houses: Node2D = Node2D.new()


## Beside `floor` (the arena's floor view) for the fight whose area is centred on `origin`; nothing
## with the flag off, under a flat view, or on a floor without a row (the gauntlet's street).
static func attach(floor: Node2D, origin: Vector2) -> void:
	var view: ArenaFloorView = floor as ArenaFloorView
	if view == null or ViewMode.shared().is_flat() or not LaunchArgs.on(FLAG):
		return
	var arena: ArenaStage = view.stage as ArenaStage
	var edge: ArenaEdge = ArenaEdge.of(arena.plan, origin) if arena != null else null
	if edge != null:
		view.add_child(edge)


static func of(plan: ArenaPlan, origin: Vector2) -> ArenaEdge:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	for row: Dictionary in t.array(t.raw, "yards"):
		var area: ArenaPlan.Area = plan.area(t.text(row, "id"))
		if area == null or not area.rect.get_center().is_equal_approx(origin):
			continue
		var e: ArenaEdge = ArenaEdge.new()
		e.yard = _rect(t.array(row, "rect"), plan.base)
		e.lot_m = t.num(t.raw, "lot_m")
		e.depth_m = t.num(t.raw, "depth_m")
		e.slab_tone = _grey(t.num(t.raw, "slab_tone"))
		e.kerb_tone = _grey(t.num(t.raw, "kerb_tone"))
		e.roof_tone = _grey(t.num(t.raw, "roof_tone"))
		e.fronts.assign(t.array(row, "fronts"))
		for b: Array in t.array(row, "blocks"):
			e.blocks.append(_rect(b, plan.base))
		for a: ArenaPlan.Area in plan.areas:
			if e.yard.encloses(a.rect):
				e.floors.append(a.rect)
		return e
	return null


static func _grey(k: float) -> Color:
	return Color(k, k, k)


static func _rect(r: Array, base: Vector2) -> Rect2:
	var x: float = r[0]
	var y: float = r[1]
	var w: float = r[2]
	var h: float = r[3]
	return Rect2(base + Vector2(x, y), Vector2(w, h))


func _init() -> void:
	show_behind_parent = true
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_houses.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED


func _ready() -> void:
	@warning_ignore("return_value_discarded")
	_houses.draw.connect(_draw_houses)
	get_parent().add_child.call_deferred(_houses)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_houses):
		_houses.queue_free()


## The slabs in one piece, then each floor's four kerbs, the road's side of the stone to the road.
func _draw() -> void:
	var slabs: Texture2D = GauntletFrontage.SLABS
	var reps: Vector2 = yard.size / SLAB_M * slabs.get_size()
	draw_texture_rect_region(slabs, GauntletFrontage.px(yard), Rect2(Vector2.ZERO, reps), slab_tone)
	for r: Rect2 in floors:
		_kerb(r.position, r.size.x, 0.0)
		_kerb(Vector2(r.end.x, r.position.y), r.size.y, PI * 0.5)
		_kerb(r.end, r.size.x, PI)
		_kerb(Vector2(r.position.x, r.end.y), r.size.y, -PI * 0.5)
	draw_set_transform(Vector2.ZERO)


## A kerb `long` metres from `at`, along the direction `turn`; the pavement is on its left.
func _kerb(at: Vector2, long: float, turn: float) -> void:
	var size: Vector2 = GauntletFrontage.KERB.get_size()
	var rim: Rect2 = Rect2(0.0, KERB_RIM.x * size.y, long / SLAB_M * size.x, KERB_RIM.y * size.y)
	draw_set_transform(GauntletFrontage.px(Rect2(at, Vector2.ZERO)).position, turn)
	draw_texture_rect_region(
		GauntletFrontage.KERB,
		GauntletFrontage.px(Rect2(0.0, -KERB_M, long, KERB_M)),
		rim,
		kerb_tone
	)


func _draw_houses() -> void:
	var out: Rect2 = yard.grow(depth_m)
	var north: Rect2 = Rect2(out.position, Vector2(out.size.x, depth_m))
	var south: Rect2 = Rect2(out.position.x, yard.end.y, out.size.x, depth_m)
	var west: Rect2 = Rect2(out.position.x, yard.position.y, depth_m, yard.size.y)
	var east: Rect2 = Rect2(yard.end.x, yard.position.y, depth_m, yard.size.y)
	for band: Rect2 in [north, south, west, east]:
		_houses.draw_rect(GauntletFrontage.px(band), BossView.INK_INK)
	_row(north, true)
	_row(south, false)
	_row(west, false)
	_row(east, false)
	for b: Rect2 in blocks:
		_houses.draw_rect(GauntletFrontage.px(b), BossView.INK_INK)
		_row(b, true)


## Houses side by side in `band`, their feet on its south edge; `faced` shows their fronts.
func _row(band: Rect2, faced: bool) -> void:
	var n: int = maxi(roundi(band.size.x / lot_m), 1)
	var wide: float = band.size.x / n
	for i: int in n:
		var kind: String = fronts[i % fronts.size()]
		var lot: Rect2 = Rect2(band.position.x + i * wide, band.position.y, wide, band.size.y)
		var foot: float = lot.end.y
		if faced:
			foot = _front(lot, kind)
		_roofs(lot, foot, kind)


## A house's front on the lot's south edge; the y of its upper edge.
func _front(lot: Rect2, kind: String) -> float:
	var art: Texture2D = GauntletFrontage.FRONTS[kind]
	var high: float = lot.size.x * art.get_height() / art.get_width()
	var face: Rect2 = Rect2(lot.position.x, lot.end.y - high, lot.size.x, high)
	_houses.draw_texture_rect(
		art,
		GauntletFrontage.px(face.grow_individual(-GAP_M, 0, -GAP_M, 0)),
		false,
		RoofLift.front_tone()
	)
	return face.position.y


## The roof plates of one lot from `foot` north to the lot's end, the last one cut there.
func _roofs(lot: Rect2, foot: float, kind: String) -> void:
	var art: Texture2D = GauntletFrontage.ROOFS[kind]
	var wide: float = lot.size.x - 2.0 * GAP_M
	var deep: float = wide * art.get_height() / art.get_width()
	while foot > lot.position.y:
		var part: float = minf(deep, foot - lot.position.y)
		var cut: float = art.get_height() * (1.0 - part / deep)
		_houses.draw_texture_rect_region(
			art,
			GauntletFrontage.px(Rect2(lot.position.x + GAP_M, foot - part, wide, part)),
			Rect2(0.0, cut, art.get_width(), art.get_height() - cut),
			roof_tone
		)
		foot -= deep
