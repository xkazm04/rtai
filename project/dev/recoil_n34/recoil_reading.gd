class_name RecoilReading
extends RefCounted
## n34 recoil R1 (dev only): RivetRecoilDraw's push on the posed card, in screen px.


## The drawn muzzle's push (screen px) this frame; ZERO at rest.
static func muzzle_px(rig: CutRig) -> Vector2:
	var card: Sprite2D = rig.head_card
	return _screen(rig, card, RivetRecoilDraw.muzzle_push(card))


## The largest push (screen px) the warp gives the boot line's two ends (FOOT_K h either side).
static func feet_px(rig: CutRig) -> float:
	var card: Sprite2D = rig.head_card
	if not card.has_meta(RivetRecoilDraw.NOW):
		return 0.0
	var w: RivetRecoilDraw.Warp = card.get_meta(RivetRecoilDraw.NOW)
	var res: float = RivetWalk.res_of(card)
	var boot: Vector2 = Vector2(w.cell_px.z * 0.5, -card.offset.y)
	var most: float = 0.0
	for side: float in [-RivetRecoilDraw.FOOT_K, RivetRecoilDraw.FOOT_K]:
		var foot: Vector2 = boot + Vector2(side * RivetFrames.FIG_PX * res, 0.0)
		most = maxf(most, _screen(rig, card, w.moved(foot)).length())
	return most


static func _screen(rig: CutRig, card: Sprite2D, v: Vector2) -> Vector2:
	if card.flip_h:
		v.x = -v.x
	var xf: Transform2D = card.get_global_transform()
	return rig.get_canvas_transform().basis_xform(xf.basis_xform(v))
