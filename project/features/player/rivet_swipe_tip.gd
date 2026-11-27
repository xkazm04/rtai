class_name RivetSwipeTip
extends RefCounted
## n33 fight 02d: the drawn blade's tip for the swoosh (RivetSwipeView). The drawn figure shows one
## static strip cell per strike phase (the wind-up cell, then the strike or facing cell), so the
## sim's swing curve (MeleeSwing.angle) ran 30-75 deg past the blade a player sees
## (evidence/n33-fight/02-reach/02d-cause.md). Each table cell holds its blade's tip in the cell's
## texture px (measured on the art, build/n33/02d/cell_tips.py + by hand where the head read
## brighter); the card's own transform (offset, flip, lean, scale) puts it on screen, as
## RivetMuzzle does for a gun's muzzle. A cell without an entry: Vector2.INF (the sim curve stands).
## The band's polygon lives here too (smear_band), the view's size cap.

## The band's default inner radius at the lead (RivetSwipeView.IN_M, px).
const IN_PX: float = RivetSwipeView.IN_M * SimConst.PX_PER_M
## Strip (under RivetStrips.DIR) -> cell -> tip (texture px from the cell's top-left, unmirrored).
const TIPS: Dictionary[String, Dictionary] = {
	"p70/rivet_eq_katana.png":
	{
		0: Vector2(324, 209),
		1: Vector2(323, 179),
		2: Vector2(314, 146),
		3: Vector2(311, 141),
		4: Vector2(329, 148),
		5: Vector2(432, 161),
		6: Vector2(206, 253),
		7: Vector2(252, 112),
	},
	"p70/rivet_eq_katana_windup.png": {0: Vector2(61, 33), 1: Vector2(170, 37)},
	"p70/rivet_eq_katana_left.png": {0: Vector2(7, 161), 1: Vector2(29, 161), 2: Vector2(35, 162)},
	"p70/rivet_eq_katana_left_windup.png": {0: Vector2(279, 6)},
	"p70/rivet_eq_katana_left_strike.png": {0: Vector2(5, 119)},
	# the lunge's drawn thrust and its recovery (RivetThrust: 0 side, 1 camera, 2 left)
	"p70/rivet_eq_katana_thrust.png":
	{0: Vector2(440, 184), 1: Vector2(229, 251), 2: Vector2(38, 180)},
	"p70/rivet_eq_katana_thrust_recover.png":
	{0: Vector2(393, 176), 1: Vector2(229, 253), 2: Vector2(73, 176)},
}


## The drawn blade tip of `card`'s cell (global px), or Vector2.INF when its cell has none.
static func tip_of(card: Sprite2D) -> Vector2:
	if card == null or card.texture == null or card.vframes != 1 or card.hframes < 1:
		return Vector2.INF
	var path: String = str(card.get_meta(RivetFrames.ON, "")).trim_prefix(RivetStrips.DIR)
	var cells: Dictionary = TIPS.get(path, {})
	if not cells.has(card.frame):
		return Vector2.INF
	var p: Vector2 = cells[card.frame]
	var w: float = card.texture.get_width() / float(card.hframes)
	return card.to_global(card.offset + Vector2(w - p.x if card.flip_h else p.x, p.y))


## True while `card` shows a wind-up cell (the blade cocked, the cut not yet on screen).
static func winding(card: Sprite2D) -> bool:
	var path: String = str(card.get_meta(RivetFrames.ON, "")) if card != null else ""
	return path.ends_with(RivetWindup.FILE) or path.ends_with(RivetWindup.LEFT_FILE)


## The trail's far angle for a band whose lead sits on the drawn tip (`lead`): back toward the
## wind-up cell's tip (`from`, NAN when none was seen: the sim's own side, a0 -> a1) by the sim's
## swept span |a1 - a0|, never past the wind-up tip.
static func trail_of(lead: float, from: float, a0: float, a1: float) -> float:
	var span: float = absf(a1 - a0)
	if is_nan(from):
		return lead - signf(a1 - a0) * span
	var back: float = wrapf(from - lead, -PI, PI)
	return lead + signf(back) * minf(span, absf(back))


## The smear band about `root` (px) from trailing angle `a0` to leading `a1` (RivetSwipeView's
## STEPS, MIN_BAND_M, LEAD_POW): the outer edge at `r_px` (trailing to leading), CAP points rounding
## the lead, then the inner edge back (leading to trailing), its width growing from MIN_BAND_M at
## the trailing end to r_px - `in_px` (the inner radius at the lead; 02d: on the drawn blade).
static func smear_band(
	root: Vector2, r_px: float, a0: float, a1: float, in_px: float = IN_PX
) -> PackedVector2Array:
	var steps: int = RivetSwipeView.STEPS
	var w0: float = RivetSwipeView.MIN_BAND_M * SimConst.PX_PER_M
	var lead_in: float = clampf(in_px, 0.0, r_px - w0)
	var outer: PackedVector2Array = PackedVector2Array()
	var inner: PackedVector2Array = PackedVector2Array()
	for s: int in steps + 1:
		var t: float = float(s) / steps
		var d: Vector2 = Vector2.from_angle(lerpf(a0, a1, t))
		var w: float = lerpf(w0, r_px - lead_in, pow(t, RivetSwipeView.LEAD_POW))
		@warning_ignore("return_value_discarded")
		outer.append(root + d * r_px)
		@warning_ignore("return_value_discarded")
		inner.append(root + d * (r_px - w))
	inner.reverse()
	outer.append_array(_cap(root, a1, signf(a1 - a0), r_px, lead_in))
	outer.append_array(inner)
	return outer


## The rounded lead: CAP points from the outer edge to the inner one at angle `a`, bulging along
## the travel (`dir`: +1 toward larger angles) by CAP_K of the half width.
static func _cap(
	root: Vector2, a: float, dir: float, r_out: float, r_in: float
) -> PackedVector2Array:
	var d: Vector2 = Vector2.from_angle(a)
	var fwd: Vector2 = d.rotated(PI * 0.5) * dir * RivetSwipeView.CAP_K
	var mid: float = (r_out + r_in) * 0.5
	var half: float = (r_out - r_in) * 0.5
	var n: int = RivetSwipeView.CAP
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in n:
		var th: float = PI * float(i + 1) / float(n + 1)
		@warning_ignore("return_value_discarded")
		out.append(root + d * (mid + half * cos(th)) + fwd * half * sin(th))
	return out
