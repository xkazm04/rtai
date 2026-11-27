class_name FoeSigPeekSite
extends RefCounted
## The two places a cop can stand behind and beside the same box.

var cover_box: Rect2
var hide_spot: Vector2
var peek_spot: Vector2 = Vector2.INF


func _init(box: Rect2, hide: Vector2) -> void:
	cover_box = box
	hide_spot = hide


func sides(id: int, clearance: float) -> PackedVector2Array:
	var side: Vector2 = cover_box.get_center().direction_to(hide_spot).orthogonal()
	var offset: Vector2 = side * (cover_box.size.dot(side.abs()) * 0.5 + clearance)
	if id % 2 != 0:
		offset = -offset
	return PackedVector2Array([hide_spot + offset, hide_spot - offset])
