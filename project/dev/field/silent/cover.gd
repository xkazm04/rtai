class_name SilentCover06
extends RefCounted
## A single footprint feeds the mesher, navigation grid and occlusion queries.
enum Kind { CASES, COOLER, BUILDING, DUCT, CONVEYOR, MAST, DESK }
var kind: Kind
var rect: Rect2
var layers: int


func _init(type: Kind, centre: Vector2, size: Vector2, count: int) -> void:
	kind = type
	rect = Rect2(centre - size * .5, size)
	layers = count
