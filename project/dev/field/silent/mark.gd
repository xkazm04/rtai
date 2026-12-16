class_name SilentMark06
extends RefCounted
## The interaction point is on the deck, just in front of the machinery.
enum Kind { LIFT, VENT, TALLY, STRIP, RELAY, BOAT }
var kind: Kind
var at: Vector2
var duration: int
var done: bool = false
var online: bool = true


func _init(type: Kind, point: Vector2, ticks: int) -> void:
	kind = type
	at = point
	duration = ticks
