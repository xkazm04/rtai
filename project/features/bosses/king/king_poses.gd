class_name KingPoses
extends RefCounted
## Which of King's attack rows play which pose (render only): the rows of today's fight and of
## the duel under --boss-brain (data/tables/king.json) share the rig, the cape and the coins.

## Which arm strikes per attack (BodyPlan.L / R, 2 = both press plates); others: by body id.
const ARMS: Dictionary[StringName, int] = {
	&"press_slam": 2,
	&"charge": BodyPlan.L,
	&"decree": BodyPlan.R,
	&"coin_fan": BodyPlan.L,
	&"duel_slam": 2,
	&"turn_sweep": 2,
	&"press_jab": BodyPlan.L,
	&"press_jab_b": BodyPlan.R,
	&"press_crush": 2,
	&"frenzy_slam": 2,
	&"royal_charge": BodyPlan.L,
	&"coin_toss": BodyPlan.R,
	&"decree_blast": BodyPlan.R,
}
## Attacks whose tell lifts both arms over the head (the press plates up before the slam).
const RAISE_IN_TELL: Array[StringName] = [&"press_slam", &"duel_slam", &"frenzy_slam"]
## Attacks that gather the cape through the tell and flare it through the active window.
const CHARGING: Array[StringName] = [
	&"charge",
	&"ram",
	&"press_slam",
	&"royal_charge",
	&"hunt_ram",
	&"duel_slam",
	&"turn_sweep",
	&"frenzy_slam",
	&"bumper_shunt",
]
## Attacks whose landing spreads the cape's hem.
const LANDING: Array[StringName] = [&"press_slam", &"duel_slam", &"frenzy_slam"]


## Half the angle the coins of `a` spray over, or -1 when it throws none: a cone of coins, a
## coin burst down a lane (its width at its reach); never a blow of his own body (a jab, the
## megaphone blast).
static func coin_half(a: BossAttack) -> float:
	if a == null or a.melee:
		return -1.0
	if a.shape == BossAttack.Shape.CONE:
		return deg_to_rad(a.arc_deg) * 0.5
	if a.shape == BossAttack.Shape.LINE:
		return atan2(a.width_m * 0.5, maxf(a.range_m, 0.1))
	return -1.0
