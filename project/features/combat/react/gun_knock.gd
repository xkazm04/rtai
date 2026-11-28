class_name GunKnock
extends RefCounted
## Render-side weight and planted-card placement for a gun flinch.


## The original short flinch is selected by its table length, before weighting.
static func apply(r: HumanReact, weight: float) -> void:
	if r.kind != &"flinch" or weight <= 0.0 or r.length <= 0.24:
		return
	r.lean_k = weight
	r.travel *= weight
	r.snap_px *= weight
	r.hold_s = clampf(roundf(13.0 * weight), 13.0, 18.0) * SimClock.TICK_DT
	r.length = maxf(r.length * weight, r.hold_s + ReactPose.FLINCH_RELEASE_S)


## The walking sheet's sole pin replaces the wound transform when it plants a step. Carry
## that same step through recovery and keep the corrected transform for frame_pre_draw.
static func place_card(rig: CutRig, placed: Transform2D) -> Transform2D:
	if not rig.head_card.has_meta(StreetCopWalk.CONTACT):
		return placed
	var contact: StreetCopWalk.RigContact = rig.head_card.get_meta(StreetCopWalk.CONTACT)
	if not contact.pinned:
		return placed
	var wound: Vector3 = StreetWalkerHit.shove(rig)
	var pivot: Vector2 = rig.global_position
	var shift: Vector2 = pivot - pivot.rotated(wound.z) + Vector2(wound.x, wound.y)
	contact.placed = Transform2D(wound.z, shift) * placed
	return contact.placed
