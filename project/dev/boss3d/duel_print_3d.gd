class_name DuelPrint3D
extends Control
## Optional style layer for hand-drawn captions. HUD still owns text and combat cues.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func mark(_duel: DuelState3D) -> void:
	pass


func border(_canvas: Control, _corners: PackedVector2Array) -> void:
	pass
