class_name RoomHull
extends RefCounted
## n43 light: the lamp shadow of a boss who is drawn by hand (Kronk, Krump's suit, Servo's rack):
## no single cell to lay on the ground, so LampShadows throws his hull (boss_rooms.json `hull_m`,
## his half-width and height). Render only.

var shadows: LampShadows = null
var body: LampShadowBody = null


func _init(p_shadows: LampShadows) -> void:
	shadows = p_shadows


## `size_m` = [half-width, height], or [] when his drawing throws its own shadow.
func size_to(size_m: Array) -> void:
	drop()
	if shadows == null or size_m.is_empty():
		return
	var half: float = size_m[0]
	var tall: float = size_m[1]
	body = LampShadowBody.new()
	body.hull = Vector2(half, tall) * SimConst.PX_PER_M
	body.id = body.get_instance_id()
	shadows.extra.append(body)


func move_to(at_m: Vector2) -> void:
	if body != null:
		body.hull_at = at_m * SimConst.PX_PER_M


func drop() -> void:
	if is_instance_valid(shadows):
		shadows.extra.erase(body)
	body = null
