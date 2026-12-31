class_name SurvivalPropFront
extends GauntletPropFront
## n45 survival-roof (`--stall-roof-n45`, the street's switch): who stands behind the yard's crates,
## a dumpster or the near wall is behind it, covered the street's way (GauntletPropFront). And a
## dead man lies before a wall: a lying body is drawn back from what StreetDeadPlan calls solid,
## which the street and the city tell it and the yard never did. A signature kill's body copy asks
## nobody: SurvivalFallen holds it. Drawing only.

var _rest: GauntletRest
var _yard: Rect2
var _fallen: SurvivalFallen = SurvivalFallen.new()
var _solid_before: Callable


## On the yard's actor layer; nothing with the switch off, under a flat view or on the weekend lab's
## deck (its machines are drawn otherwise).
static func mount_yard(layer: Node, ground: ArenaFloorView, yard: SurvivalYard) -> void:
	if not on() or not ViewMode.shared().occlude or ground is AcidFloor:
		return
	var front: SurvivalPropFront = SurvivalPropFront.new()
	front._rest = GauntletRest.new(yard.interior, yard.stage.walls.boxes)
	front._yard = Rect2(
		yard.interior.position * SimConst.PX_PER_M, yard.interior.size * SimConst.PX_PER_M
	)
	put(front, layer, ground)


func _enter_tree() -> void:
	_solid_before = StreetDeadPlan.solid
	StreetDeadPlan.solid = _rest.pose_solid_px


func _exit_tree() -> void:
	super._exit_tree()
	if StreetDeadPlan.solid == _rest.pose_solid_px:
		StreetDeadPlan.solid = _solid_before


## The kills' body copies are no rigs: they are asked here, after they have been held in the yard.
func hits() -> Array[Hit]:
	var out: Array[Hit] = super.hits()
	var near: Array[Rect2] = []
	for area: Rect2 in _areas.values():
		near.append(global_transform * area)
	_fallen.step(_layer, _yard, near)
	for i: int in _fallen.inks.size():
		var foot: float = to_local(_fallen.feet[i]).y
		var at: int = 0
		for p: ArenaStation.Prop in _areas:
			if near[at].intersects(_fallen.inks[i]) and foot < _ground(p).position.y:
				var h: Hit = Hit.new()
				h.prop = p
				h.area = _areas[p]
				out.append(h)
			at += 1
	return out


## The yard's crates and dumpsters reach no higher than a man's shins, so they cover in full and his
## aim stays in sight; the near wall would take half of him.
func strength(p: ArenaStation.Prop) -> float:
	return COVER if p.kind.begins_with("wall") else 1.0


func _stale() -> bool:
	return _view != ViewMode.revision


## Where the yard's pieces are drawn (px): the city's card, a wall its lifted box.
func _lay() -> void:
	_view = ViewMode.revision
	_areas.clear()
	for s: ArenaStation in (_floor.stage as ArenaStage).stations.stations:
		for p: ArenaStation.Prop in s.props:
			_areas[p] = _drawn(p)


func _drawn(p: ArenaStation.Prop) -> Rect2:
	var r: Rect2 = _ground(p)
	var card: Rect2 = ArenaPropCards.stand_rect(p.kind, r)
	if card.has_area():
		return card
	var tall: float = ArenaFloorView.PROP_H_M.get(p.kind, 0.0)
	var up: float = ViewMode.shared().lift_px(tall).y
	return Rect2(r.position + Vector2(0.0, up), r.size - Vector2(0.0, up))


func _ground(p: ArenaStation.Prop) -> Rect2:
	var at: Vector2 = (_floor.stage as ArenaStage).plan.base + p.at - p.size * 0.5
	return GauntletFrontage.px(Rect2(at, p.size))


func cut_of(_r: Rect2, p: ArenaStation.Prop, area: Rect2) -> Array[PackedVector2Array]:
	return ArenaPropCards.cut_polys(p.kind, _ground(p), area)
