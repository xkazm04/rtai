class_name RivetSwipeTip
extends RefCounted
## n33 fight 02d: the drawn blade's tip for the swoosh (RivetSwipeView). The drawn figure shows one
## static strip cell per strike phase (the wind-up cell, then the strike or facing cell), so the
## sim's swing curve (MeleeSwing.angle) ran 30-75 deg past the blade a player sees
## (evidence/n33-fight/02-reach/02d-cause.md). Each table cell holds its blade's tip in the cell's
## texture px (measured on the art, build/n33/02d/cell_tips.py + by hand where the head read
## brighter); the card's own transform (offset, flip, lean, scale) puts it on screen, as
## RivetMuzzle does for a gun's muzzle. A cell without an entry: Vector2.INF (the sim curve stands).
## The band's polygon lives here too (crescent), the view's size cap.

## n33 fight 02e: the crescent's greatest radial thickness as a share of its outer radius (the bar:
## <= 0.30), how far its outer edge runs past the drawn tip (m, the bar: <= 0.3), and how its width
## grows from 0 at the trailing end to the greatest just behind the tip (pow of the trail share).
const THIN: float = 0.24
const TIP_OUT_M: float = 0.1
const TAPER_POW: float = 1.4
## The greatest width as a share of the arc's length (a short trail stays a sliver, not a comma);
## 04e: 0.15 -> 0.25, the 32 px/m band was ~1 px over its visible half.
const LEN_K: float = 0.25
## Strip (under RivetStrips.DIR) -> cell -> tip (texture px from the cell's top-left, unmirrored).
const TIPS: Dictionary[String, Dictionary] = {
	"p70/rivet_eq_katana.png":
	{
		0: Vector2(324, 209),
		1: Vector2(384, 145),
		2: Vector2(314, 146),
		3: Vector2(330, 92),
		4: Vector2(329, 148),
		5: Vector2(432, 161),
		6: Vector2(206, 253),
		7: Vector2(252, 112),
	},
	"p70/rivet_eq_katana_windup.png": {0: Vector2(61, 33), 1: Vector2(170, 37)},
	"p70/rivet_eq_katana_left.png": {0: Vector2(7, 161), 1: Vector2(29, 161), 2: Vector2(35, 162)},
	"p70/rivet_eq_katana_left_windup.png": {0: Vector2(261, 15)},
	"p70/rivet_eq_katana_left_strike.png": {0: Vector2(5, 119)},
	# the lunge's drawn thrust and its recovery (RivetThrust: 0 side, 1 camera, 2 left)
	"p70/rivet_eq_katana_thrust.png":
	{0: Vector2(402, 184), 1: Vector2(229, 251), 2: Vector2(76, 180)},
	"p70/rivet_eq_katana_thrust_recover.png":
	{0: Vector2(393, 176), 1: Vector2(229, 253), 2: Vector2(73, 176)},
}


## The drawn blade tip of `card`'s cell (global px), or Vector2.INF when its cell has none.
static func tip_of(card: Sprite2D) -> Vector2:
	if RivetCut.shows(card):  # n45
		return RivetCut.tip(card)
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


## 02g-e: true while `card` shows the lunge's camera cell (thrust or its recovery, cell 1: the 90
## facing, whose blade is drawn longer than the cut's k5-7 cell).
static func lunge_camera(card: Sprite2D) -> bool:
	if card == null or card.frame != 1:
		return false
	var path: String = str(card.get_meta(RivetFrames.ON, ""))
	return path.contains("_thrust")


## The trail's far angle for a band whose lead sits on the drawn tip (`lead`): always back along
## the sim's swing (a0 -> a1, the side the hit cuts) by its swept span |a1 - a0|. n33 fight 04e:
## the wind-up cell's tip (`from`, NAN when none was seen) only shortens it, when it lies on that
## side; the short way to it used to pick the far side of the cop (04e-cause.md section 3).
static func trail_of(lead: float, from: float, a0: float, a1: float) -> float:
	var dir: float = signf(a1 - a0)
	var span: float = absf(a1 - a0)
	if not is_nan(from):
		var back: float = wrapf(from - lead, -PI, PI)
		if signf(back) == -dir:
			span = minf(span, absf(back))
	return lead - dir * span


## n33 fight 02e: the crescent about `root` (px) from trailing angle `a0` to leading `a1`: the outer
## edge at `r_px` (trailing to leading, RivetSwipeView.STEPS + 1 points), CAP points rounding the
## lead, then the inner edge back (leading to trailing, STEPS points: the trailing end is a point).
## Its width is `w_px` (at most THIN of r_px, LEN_K of the arc length) just behind the lead and
## tapers as pow(t, TAPER_POW) to 0 at the trailing end, so the inner edge curves with the outer
## one: no sector toward the body.
static func crescent(
	root: Vector2, r_px: float, a0: float, a1: float, w_px: float
) -> PackedVector2Array:
	var steps: int = RivetSwipeView.STEPS
	var w_max: float = clampf(w_px, 0.0, r_px * minf(THIN, LEN_K * absf(a1 - a0)))
	var outer: PackedVector2Array = PackedVector2Array()
	var inner: PackedVector2Array = PackedVector2Array()
	for s: int in steps + 1:
		var t: float = float(s) / steps
		var d: Vector2 = Vector2.from_angle(lerpf(a0, a1, t))
		@warning_ignore("return_value_discarded")
		outer.append(root + d * r_px)
		if s > 0:
			@warning_ignore("return_value_discarded")
			inner.append(root + d * (r_px - w_max * width_at(t)))
	inner.reverse()
	outer.append_array(_cap(root, a1, signf(a1 - a0), r_px, r_px - w_max))
	outer.append_array(inner)
	return outer


## The crescent's width share at trail share `t` (0 trailing end .. 1 the lead): 0 -> 1.
static func width_at(t: float) -> float:
	return pow(clampf(t, 0.0, 1.0), TAPER_POW)


## The crescent's outer radius (px) for a drawn tip `tip_px` from the root: just past the tip.
static func out_of_tip(tip_px: float) -> float:
	return tip_px + TIP_OUT_M * SimConst.PX_PER_M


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


## n33 fight 02e: the view's per-frame numbers, pure (RivetSwipeView._process/_draw), so a unit test
## pins them. The angle `a` taken the short way round from the trail's last one `prev`.
static func unwrap(prev: float, a: float) -> float:
	return prev + wrapf(a - prev, -PI, PI)


## 04e-c: the crescent now as (trailing angle, leading angle, outer radius px) from the view's
## last angles: on the drawn tip (`lead`, its length `tip_r`, the wind-up tip `from`) when known,
## else the sim's angles at `r_px`.
static func shape_of(
	angles: PackedFloat32Array, lead: float, from: float, r_px: float, tip_r: float
) -> Vector3:
	var a0: float = angles[0]
	var a1: float = angles[angles.size() - 1]
	if is_nan(lead):
		return Vector3(a0, a1, r_px)
	return Vector3(trail_of(lead, from, a0, a1), lead, out_of_tip(tip_r))


## 04e-c: whether `s` is a real arc (at least MIN_SPAN) longer than `than`.
static func longer(s: Vector3, than: Vector3) -> bool:
	return absf(s.y - s.x) >= RivetSwipeView.MIN_SPAN and arc_px(s) > arc_px(than)


## 04e-c: the arc length (px) of a crescent shape (trailing angle, leading angle, radius px).
static func arc_px(shape: Vector3) -> float:
	return absf(shape.y - shape.x) * shape.z


## The finished arc's alpha `after` frames past its cut: full, then out by LINGER + 1.
static func fade_of(after: int) -> float:
	var n: float = float(RivetSwipeView.LINGER + 1)
	return clampf(1.6 - float(after) / n * 1.6, 0.0, 1.0)


## The band's alpha share at outer point `s` (0 trailing .. STEPS the lead, the cap past it: full).
static func alpha_at(s: int) -> float:
	var t: float = minf(float(s) / RivetSwipeView.STEPS, 1.0)
	return lerpf(RivetSwipeView.TAIL_A, 1.0, t)


## The swing's side for the combo's last hit index (odd: +1, even: -1).
static func side_of(last_index: int) -> float:
	return 1.0 if last_index % 2 == 1 else -1.0


## The current hit, or the one that just ended (its follow-through still draws), or null.
static func hit_of(c: MeleeCombo) -> MeleeHit:
	if c.current() != null:
		return c.current()
	var i: int = c.last_index
	return c.table.hits[i - 1] if i > 0 and i <= c.table.hits.size() else null
