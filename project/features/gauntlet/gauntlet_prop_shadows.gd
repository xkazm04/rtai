class_name GauntletPropShadows
extends RefCounted
## n39 gfx (--look-n39): the gauntlet street's cover, its kerb rails and its north facades throw
## short hatched shadows down-right, like the poster's props and the city's parked cars and
## buildings (PropShadowInk). Drawn into the street's static floor item between the ground and
## the furniture, so a frame pays nothing. The street had no shadows at all: with the look off
## nothing is drawn.

## The shadow's reach on the ground per cover kind (m): the city's cast_shadows.json distances
## (a crate stack 0.45, a barrier 0.25) for a low and a high box.
const REACH_M: Dictionary[String, float] = {"cover_low": 0.36, "cover_high": 0.6}
## Round 2, light by day: the street's own height cues. A building shades the pavement at its
## foot (deeper under a shopfront's awning) and the kerb rail throws a thin line, all down-right
## like everything else: the frontage stands ON the pavement instead of lying beside it.
const FRONT_M: float = 0.7
const AWNING_M: float = 1.2
const AWNING_FRONTS: Array[String] = ["retail", "arcade"]
const RAIL_M: float = 0.2
## The facade's gap to its lot line on each side (GauntletFrontage._building).
const LOT_GAP_M: float = 0.12
const VIADUCT_M: float = 12.0


static func draw(ci: CanvasItem, block: GauntletSegment) -> void:
	var boxes: Array[PackedVector2Array] = []  # d40 gfx: all of a block's shadows in two draw calls
	var offs: PackedVector2Array = casts(boxes, block)
	@warning_ignore("return_value_discarded")
	PropShadowInk.sweep_all(ci, boxes, offs)


## Every box of `block` that throws a shadow, onto `boxes`; how far each throws it (canvas px).
static func casts(boxes: Array[PackedVector2Array], block: GauntletSegment) -> PackedVector2Array:
	var offs: PackedVector2Array = PackedVector2Array()
	if not LookN39.on():
		return offs
	var viaduct: bool = block.dressing["landmark"] == "viaduct"
	for face: Rect2 in fronts(
		block.dressing, block.start_x, block.length_m, block.road_bounds(0.0)
	):
		face.end.x = minf(face.end.x, block.cut_x)  # n45 road-ahead
		if face.size.x > 0.0:
			_throw(boxes, offs, face, front_m(block.dressing))
	for p: ArenaStation.Prop in block.station.props:
		if p is GauntletCars.CarFootprint:
			continue
		var rail: bool = block.side_wall(p)
		var reach: float = RAIL_M if rail else reach_m(p.kind, viaduct)
		if reach > 0.0:
			_throw(boxes, offs, Rect2(p.at - p.size * 0.5, p.size), reach)
	return offs


## The shadow of a box standing on `box` (m), thrown `reach` metres down-right, onto the lists.
static func _throw(
	boxes: Array[PackedVector2Array], offs: PackedVector2Array, box: Rect2, reach: float
) -> void:
	boxes.append(PropShadowInk.corners_of(GauntletFrontage.px(box)))
	@warning_ignore("return_value_discarded")
	offs.append(ViewMode.shared().cast_dir() * reach * SimConst.PX_PER_M)


## The foot of each north facade of a block (m): a sliver along the pavement's back edge, one
## per lot. `deck` is the block's dressing, `road` the inside faces of its side walls. A viaduct's
## deck (GauntletLandmarks._viaduct: VIADUCT_M wide over the block's middle) covers the fronts
## under it, so the slivers stop at its rails.
static func fronts(deck: Dictionary, start_x: float, length_m: float, road: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var width: float = deck.get("sidewalk_m", 2.0)
	var lot_count: float = deck.get("lots", 1.0)
	var lots: int = maxi(roundi(lot_count), 1)
	var span: float = length_m / lots
	var y: float = road.position.y - width - 0.05
	var cut: Vector2 = Vector2(INF, -INF)
	if deck.get("landmark", "") == "viaduct":
		cut = Vector2(road.get_center().x - VIADUCT_M * 0.5, road.get_center().x + VIADUCT_M * 0.5)
	for i: int in lots:
		var from: float = start_x + i * span + LOT_GAP_M
		var to: float = from + span - 2.0 * LOT_GAP_M
		if minf(to, cut.x) - from > 0.1:
			out.append(Rect2(from, y, minf(to, cut.x) - from, 0.05))
		if cut.x == INF:
			continue
		if to - maxf(from, cut.y) > 0.1:
			out.append(Rect2(maxf(from, cut.y), y, to - maxf(from, cut.y), 0.05))
	return out


## How deep a block's fronts shade their pavement (m): deeper under an awning.
static func front_m(deck: Dictionary) -> float:
	var front: String = deck.get("front", "")
	return AWNING_M if AWNING_FRONTS.has(front) else FRONT_M


## The reach for a prop kind (0 = none: walls are the street's edge, a viaduct pier is a deck).
static func reach_m(kind: String, viaduct: bool) -> float:
	if viaduct and kind == "cover_high":
		return 0.0
	return REACH_M.get(kind, 0.0)
