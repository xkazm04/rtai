class_name FinaleFrame
extends RefCounted
## Record the card that reached the canvas independently of the resolved gameplay event.
## Shared between real fights and the matte. Sampling never changes animation time.


static func find(hook: BrutalityHook, fx: RobotDeathFx, id: int) -> FinaleBody:
	var root: Node2D = fx
	if hook != null and hook.view != null and hook.kills.consumed.has(id):
		root = hook.view._holders.get(hook.kills.consumed[id])
	if root == null:
		return null
	return root.get_node_or_null(^"StreetFall") as FinaleBody


static func note(body: FinaleBody, dest: Dictionary) -> void:
	if body == null:
		return
	var card: Sprite2D = body._live if body._live.visible else body._fall
	var pos: Vector2 = card.get_global_transform_with_canvas().origin
	var visible: int = int(body._live.is_visible_in_tree()) + int(body._fall.is_visible_in_tree())
	dest["variant"] = body.get_parent().get_meta(&"finale_variant", "")
	dest["finale"] = {
		"variant": dest["variant"],
		"visible": visible,
		"sheet": card.texture.resource_path.get_file(),
		"cell": card.frame,
		"mirror": card.flip_h,
		"x": pos.x,
		"y": pos.y,
		"slide": [body.landing.shift.x, body.landing.shift.y],
		"clipped": body.landing.blocked
	}
