class_name CrescentMetric
extends RefCounted
## n33 fight 04e: what RivetSwipeView._draw puts on screen this frame, in screen px, print-free:
## the outer arc's length where alpha > ALPHA_MIN, its greatest radial thickness there, the share
## of that length at least THICK_MIN thick, and whether the trail sits behind the lead along the
## sim's swing (the side the hit cuts). Reads the view's own state and RivetSwipeTip's math.

const ALPHA_MIN: float = 0.2
const THICK_MIN: float = 3.0


static func of(v: RivetSwipeView) -> Dictionary:
	var out: Dictionary = {"visible": false, "len_px": 0.0, "thick_px": 0.0, "thick_share": 0.0}
	if not v.is_visible_in_tree() or v._angles.size() < 2 or v._wind:
		return out
	var s0: float = v._angles[0]
	var s1: float = v._angles[v._angles.size() - 1]
	var a0: float = s0
	var a1: float = s1
	var r_out: float = v._r
	if not is_nan(v._lead):
		a0 = RivetSwipeTip.trail_of(v._lead, v._from, s0, s1)
		a1 = v._lead
		r_out = RivetSwipeTip.out_of_tip(v._tip_r)
	var span: float = absf(a1 - a0)
	if span < RivetSwipeView.MIN_SPAN:
		return out
	var zoom: float = (v.get_canvas_transform() * v.get_global_transform()).x.length()
	var w_max: float = r_out * minf(RivetSwipeTip.THIN, RivetSwipeTip.LEN_K * span) * zoom
	var fade: float = RivetSwipeTip.fade_of(v._after)
	var seen: Vector3 = _steps(w_max, fade)
	var shown: int = int(seen.x)
	var thick: int = int(seen.y)
	var most: float = seen.z
	if shown == 0:
		return out
	out["visible"] = true
	out["len_px"] = snappedf(r_out * span * zoom * shown / RivetSwipeView.STEPS, 0.1)
	out["thick_px"] = snappedf(most, 0.1)
	out["thick_share"] = snappedf(float(thick) / shown, 0.01)
	out["behind"] = signf(a0 - a1) == -signf(s1 - s0)
	out["behind_02e"] = _behind_02e(v, s0, s1)
	out["fade"] = snappedf(fade, 0.01)
	out["zoom"] = snappedf(zoom, 0.001)
	return out


## The 02e rule (before 04e): the trail went the short way toward the wind-up tip.
static func _behind_02e(v: RivetSwipeView, s0: float, s1: float) -> bool:
	if is_nan(v._lead) or is_nan(v._from):
		return true
	var back: float = wrapf(v._from - v._lead, -PI, PI)
	return signf(back) == -signf(s1 - s0)


## Over the outer edge's segments (each judged at its leading point) with alpha * fade above
## ALPHA_MIN: (how many, how many at least THICK_MIN px thick, the greatest thickness px).
static func _steps(w_max: float, fade: float) -> Vector3:
	var steps: int = RivetSwipeView.STEPS
	var out: Vector3 = Vector3.ZERO
	for s: int in steps:
		if RivetSwipeTip.alpha_at(s + 1) * fade <= ALPHA_MIN:
			continue
		var w: float = w_max * RivetSwipeTip.width_at(float(s + 1) / steps)
		out.x += 1.0
		out.y += 1.0 if w >= THICK_MIN else 0.0
		out.z = maxf(out.z, w)
	return out
