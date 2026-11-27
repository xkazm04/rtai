class_name PrologueYard
extends ArenaPlan
## The floor art, Rivet's collision boxes and police navigation share one set of metre footprints
## (a cover row's `solid` rects trim its collision to the drawn machine, n32-g04).


class Wreck:
	extends RefCounted
	var id: String
	var footprint: Rect2
	## What blocks Rivet, shots and police (m): the footprint, or the row's `solid` rects (each
	## [x, y, w, h] from the footprint's north-west corner) where one box cannot follow the art.
	var solids: Array[Rect2] = []
	var art: String
	var crop: Rect2 = Rect2(0, 0, 1, 1)
	var shell: bool
	var rotation: float
	var tint: Color = Color.WHITE


var dressing: PrologueYardDressing
var yard: Rect2
var sidewalk: Rect2
var street: Rect2
var far_sidewalk: Rect2
var gate: Vector2
var exit_open: bool = false
var gate_width_m: float
var fences: Array[Rect2] = []
var wrecks: Array[Wreck] = []
var debris: Array[Wreck] = []
var scorch_marks: Array[Rect2] = []
var stations: ArenaStations = ArenaStations.new()


static func from_stage(data: DataTable, dressings: DataTable = null) -> PrologueYard:
	var plan: PrologueYard = PrologueYard.new()
	plan.rivet_start = data.vec(data.raw, "rivet_start")
	plan.yard = Rect2(Vector2.ZERO, data.vec(data.raw, "yard_size_m"))
	var layout: Dictionary = data.object(data.raw, "yard")
	var dressing_id: String = layout.get("dressing", "plain")
	plan.dressing = PrologueYardDressing.resolve(
		dressing_id, LaunchArgs.value("--yard-dressing"), dressings
	)
	plan._perimeter(data, layout)
	var pieces: Dictionary = plan.dressing.layout
	var kind: String = "cover_low"
	if pieces.is_empty():
		pieces = layout
		kind = "cover_high"
	var station: ArenaStation = ArenaStation.new()
	for fence: Rect2 in plan.fences:
		station.props.append(_prop(fence, "wall_high"))
	for row: Dictionary in data.array(pieces, "cover"):
		var wreck: Wreck = _piece(data, row)
		plan.wrecks.append(wreck)
		for solid: Rect2 in wreck.solids:
			station.props.append(_prop(solid, kind))
	for row: Dictionary in data.array(pieces, "debris"):
		var mark: Wreck = _piece(data, row)
		mark.rotation = (
			deg_to_rad(data.num(row, "rotation_deg")) if row.has("rotation_deg") else 0.0
		)
		mark.tint = Color(str(row.get("tint", "ffffff")))
		plan.debris.append(mark)
	for row: Dictionary in data.array(layout, "scorch_marks"):
		plan.scorch_marks.append(_rect(data, row))
	plan.stations.stations.append(station)
	return plan


func _perimeter(data: DataTable, layout: Dictionary) -> void:
	var width: float = yard.size.x
	var depth: float = data.num(layout, "fence_depth_m")
	sidewalk = Rect2(0.0, yard.end.y, width, data.num(layout, "sidewalk_depth_m"))
	street = Rect2(0.0, sidewalk.end.y, width, data.num(layout, "street_depth_m"))
	far_sidewalk = Rect2(0.0, street.end.y, width, sidewalk.size.y)
	gate = Vector2(data.num(layout, "gate_x_m"), yard.end.y)
	gate_width_m = data.num(layout, "gate_width_m")
	var left: float = gate.x - gate_width_m * 0.5
	var right: float = gate.x + gate_width_m * 0.5
	fences = [
		Rect2(-depth, -depth, width + depth * 2.0, depth),
		Rect2(-depth, 0.0, depth, far_sidewalk.end.y),
		Rect2(width, 0.0, depth, far_sidewalk.end.y),
		Rect2(-depth, far_sidewalk.end.y, width + depth * 2.0, depth),
		Rect2(0.0, gate.y - depth, left, depth),
		Rect2(right, gate.y - depth, width - right, depth),
	]
	# The double gate stands open into the yard, a leaf along each side of the entry.
	var leaf: float = gate_width_m * 0.5
	fences.append(Rect2(left - depth, gate.y - leaf, depth, leaf))
	fences.append(Rect2(right, gate.y - leaf, depth, leaf))
	var area_row: ArenaPlan.Area = ArenaPlan.Area.new()
	area_row.id = "yard"
	area_row.rect = yard.merge(far_sidewalk)
	areas.append(area_row)


## A spot inside a cover row's drawn footprint (a pocket a trimmed row's `solid` rects leave)
## moved `radius` clear of that row's solids, so a body that size can stand on it (n32-g06).
func clear_spot(at: Vector2, radius: float) -> Vector2:
	for wreck: Wreck in wrecks:
		if wreck.footprint.has_point(at):
			for _pass: int in 2:
				for solid: Rect2 in wreck.solids:
					at = _out_of(solid, at, radius)
	return at


static func _out_of(box: Rect2, at: Vector2, radius: float) -> Vector2:
	var near: Vector2 = at.clamp(box.position, box.end)
	var away: Vector2 = at - near
	if away.length() >= radius:
		return at
	if away.is_zero_approx():
		var exits: Array[Vector2] = [
			Vector2(box.position.x - radius, at.y),
			Vector2(box.end.x + radius, at.y),
			Vector2(at.x, box.position.y - radius),
			Vector2(at.x, box.end.y + radius),
		]
		var best: Vector2 = exits[0]
		for exit: Vector2 in exits:
			if at.distance_to(exit) < at.distance_to(best):
				best = exit
		return best
	return near + away.normalized() * radius


static func _piece(data: DataTable, row: Dictionary) -> Wreck:
	var piece: Wreck = Wreck.new()
	piece.id = data.text(row, "id")
	piece.footprint = _rect(data, row)
	piece.art = data.text(row, "art")
	piece.shell = row.get("shell", false)
	if row.has("crop"):
		var crop: Dictionary = data.object(row, "crop")
		piece.crop = Rect2(data.vec(crop, "origin"), data.vec(crop, "size"))
	var boxes: Array = row.get("solid", [])
	for box: Array in boxes:
		var v: PackedFloat64Array = PackedFloat64Array(box)
		var at: Vector2 = piece.footprint.position + Vector2(v[0], v[1])
		piece.solids.append(Rect2(at, Vector2(v[2], v[3])))
	if piece.solids.is_empty():
		piece.solids.append(piece.footprint)
	return piece


static func _rect(data: DataTable, row: Dictionary) -> Rect2:
	var size_m: Vector2 = data.vec(row, "size_m")
	return Rect2(data.vec(row, "at") - size_m * 0.5, size_m)


static func _prop(rect: Rect2, kind: String) -> ArenaStation.Prop:
	var prop: ArenaStation.Prop = ArenaStation.Prop.new()
	prop.at = rect.get_center()
	prop.size = rect.size
	prop.kind = kind
	return prop
