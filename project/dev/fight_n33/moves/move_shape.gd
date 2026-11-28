class_name MoveShape
extends RefCounted
## Record the visible sprite-cell transform and the exact render inputs of each overlay.
## Coordinates here are world pixels, before camera motion and the 32/64 px/m zoom.


static func layers(rig: CutRig, swipe: RivetSwipeView, held: RivetHeldView) -> Dictionary:
	var out: Dictionary = {}
	var card: Sprite2D = rig.head_card
	if card != null and card.is_visible_in_tree() and card.texture != null:
		var rect: Rect2 = card.get_rect()
		var at: Vector2 = rect.position
		if card.flip_h:
			at.x += rect.size.x
		out["cell"] = [
			card.texture.resource_path.get_file(), card.frame, card.hframes, card.vframes
		]
		out["origin"] = MoveReading.vec(card.to_global(at))
		out["x"] = MoveReading.vec(card.global_transform.x * (-1.0 if card.flip_h else 1.0))
		out["y"] = MoveReading.vec(card.global_transform.y)
	if _swiping(swipe):
		out["swipe"] = [
			MoveReading.vec(swipe.to_global(swipe._root)),
			swipe._r,
			swipe._angles[0] + swipe.global_rotation,
			swipe._angles[-1] + swipe.global_rotation,
			RivetSwipeView.PLASMA_THICK if swipe._plasma else RivetSwipeView.THICK,
		]
	var smear: MeleeSmearView = held._smear
	if _smearing(smear):
		out["smear"] = _smear_bands(smear)
	if held._sprite != null and held._sprite.is_visible_in_tree() and held.pilot.wielding():
		var p: Sprite2D = held._sprite
		var tip: Vector2 = p.to_global(held.art.muzzle_px(held._shown) + p.offset)
		out["held"] = [MoveReading.vec(p.global_position), MoveReading.vec(tip)]
	return out


static func trail_on(swipe: RivetSwipeView, held: RivetHeldView) -> bool:
	return _swiping(swipe) or _smearing(held._smear)


static func _swiping(v: RivetSwipeView) -> bool:
	return (
		v.is_visible_in_tree()
		and v._angles.size() >= 2
		and absf(v._angles[-1] - v._angles[0]) >= RivetSwipeView.MIN_SPAN
	)


static func _smearing(v: MeleeSmearView) -> bool:
	return v != null and v.is_visible_in_tree() and v.steps() >= 2 and v.fade() > 0.0


static func _smear_bands(v: MeleeSmearView) -> Array[Array]:
	var bands: Array[Array] = []
	var a: PackedFloat32Array = v.fan()
	for i: int in range(1, a.size()):
		var lo: float = MeleeSmearView.HILT_U
		var hi: float = MeleeSmearView.BOLD_OUT if v.bold else 1.0
		if v.plasma():
			var age: float = absf(a[-1] - a[i - 1]) / maxf(absf(a[-1] - a[0]), 0.0001)
			lo = lerpf(MeleeSmearView.PLASMA_IN.x, MeleeSmearView.PLASMA_IN.y, age)
			hi = 1.0  # MeleeSmearView._plasma_band: grip-centred, outer radius one blade length.
		var poly: Array[Array] = []
		for p: Vector2 in v._band(a[i - 1], a[i], lo, hi):
			poly.append(MoveReading.vec(v.to_global(p)))
		bands.append(poly)
	return bands
