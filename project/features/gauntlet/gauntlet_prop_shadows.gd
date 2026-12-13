class_name GauntletPropShadows
extends RefCounted
## n39 gfx (--look-n39): the gauntlet street's cover throws a short hatched shadow down-right,
## like the poster's props and the city's parked cars (PropShadowInk). Drawn into the street's
## static floor item between the ground and the furniture, so a frame pays nothing. The street
## had no prop shadows at all: with the look off nothing is drawn.

## The shadow's reach on the ground per cover kind (m): the city's cast_shadows.json distances
## (a crate stack 0.45, a barrier 0.25) for a low and a high box.
const REACH_M: Dictionary[String, float] = {"cover_low": 0.36, "cover_high": 0.6}


static func draw(ci: CanvasItem, block: GauntletSegment) -> void:
	if not LookN39.on():
		return
	var viaduct: bool = block.dressing["landmark"] == "viaduct"
	var dir: Vector2 = ViewMode.shared().cast_dir()
	for p: ArenaStation.Prop in block.station.props:
		var reach: float = reach_m(p.kind, viaduct)
		if reach <= 0.0:
			continue
		var r: Rect2 = GauntletFrontage.px(Rect2(p.at - p.size * 0.5, p.size))
		var corners: PackedVector2Array = PackedVector2Array(
			[r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		)
		@warning_ignore("return_value_discarded")
		PropShadowInk.sweep(ci, corners, dir * reach * SimConst.PX_PER_M)


## The reach for a prop kind (0 = none: walls are the street's edge, a viaduct pier is a deck).
static func reach_m(kind: String, viaduct: bool) -> float:
	if viaduct and kind == "cover_high":
		return 0.0
	return REACH_M.get(kind, 0.0)
