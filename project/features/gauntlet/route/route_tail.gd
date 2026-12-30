class_name RouteTail
extends RefCounted
## n45 (--road-ahead-n45): the street in the picture stays when a road is chosen. The block that lay
## ahead keeps the part the player can see, the chosen one starts just past the picture's edge. That
## rest belongs to the block Rivet stands in (`rest_m`): it is walked through, no wave starts on it.

const FLAG: String = "--road-ahead-n45"
## A thing drawn from its box reaches this much past it (an awning, a car's shadow).
const OVERHANG_M: float = 1.0
## The deck of a viaduct with its piers (GauntletLandmarks._viaduct).
const DECK_M: float = 12.4


static func is_rest(block: GauntletSegment) -> bool:
	return is_finite(block.cut_x)


## Drops the block farthest behind Rivet and the rest that led out of it.
static func retire(window: Array[GauntletSegment]) -> void:
	window.remove_at(0)
	if is_rest(window[0]):
		window.remove_at(0)


## A car parked `x` metres into `block` is still there.
static func keeps_car(block: GauntletSegment, x: float) -> bool:
	return not is_rest(block) or _fits(block, _span(block.start_x + x, GauntletCars.FOOT.x))


## Cuts `ahead`, the block past `here`, just past the picture round `rivet_x`, or past the last
## thing that is partly in it; returns where the next block starts. What begins outside the
## picture and does not fit before the cut goes.
static func cut(
	here: GauntletSegment, ahead: GauntletSegment, rivet_x: float, sight: SquadWalkIn
) -> float:
	var to: float = rivet_x + sight.reach().x
	for span: Vector2 in _spans(ahead):
		if span.x < rivet_x + sight.picture.x:
			to = maxf(to, span.y)
	ahead.cut_x = minf(ceilf(to * 4.0) * 0.25, ahead.start_x + ahead.length_m)
	here.rest_m = ahead.cut_x - ahead.start_x
	var props: Array[ArenaStation.Prop] = []
	for prop: ArenaStation.Prop in ahead.station.props:
		if prop.kind == "wall_high" and prop.size.x >= ahead.length_m:
			prop.size.x = here.rest_m
			prop.at.x = ahead.start_x + here.rest_m * 0.5
			props.append(prop)
		elif _fits(ahead, _span(prop.at.x, prop.size.x)):
			props.append(prop)
	ahead.station.props = props
	_undress(ahead)
	return ahead.cut_x


static func _undress(block: GauntletSegment) -> void:
	var deck: Dictionary = block.dressing.duplicate()
	var fixtures: Array = deck["fixtures"]
	deck["fixtures"] = fixtures.filter(
		func(row: Dictionary) -> bool: return _fits(block, _foot(block, row))
	)
	if block.crossing.has_area() and not _fits(block, _zebra(block)):
		block.crossing = Rect2()
		deck["landmark"] = ""
	if deck["landmark"] == "viaduct" and not _fits(block, _deck(block)):
		deck["landmark"] = ""
	block.dressing = deck


static func _fits(block: GauntletSegment, span: Vector2) -> bool:
	return span.y <= block.cut_x + 0.001


## The ground each thing of `block` takes along the street.
static func _spans(block: GauntletSegment) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for prop: ArenaStation.Prop in block.station.props:
		if prop.size.x < block.length_m:
			out.append(_span(prop.at.x, prop.size.x))
	for row: Dictionary in block.dressing["fixtures"]:
		out.append(_foot(block, row))
	if block.crossing.has_area():
		out.append(_zebra(block))
	if block.dressing["landmark"] == "viaduct":
		out.append(_deck(block))
	return out


static func _foot(block: GauntletSegment, row: Dictionary) -> Vector2:
	var at: Array = row["at"]
	var x: float = at[0]
	return _span(block.start_x + x, OVERHANG_M)


static func _zebra(block: GauntletSegment) -> Vector2:
	return _span(block.crossing.get_center().x, block.crossing.size.x + OVERHANG_M)


static func _deck(block: GauntletSegment) -> Vector2:
	return _span(block.start_x + block.length_m * 0.5, DECK_M)


static func _span(at: float, width: float) -> Vector2:
	var half: float = width * 0.5 + OVERHANG_M
	return Vector2(at - half, at + half)
