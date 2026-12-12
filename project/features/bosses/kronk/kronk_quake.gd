class_name KronkQuake
extends RefCounted
## The storm's bound (n37, moved out of KronkStride in n38): from the storm on his lurch lands as
## a quake round the landing spot, comes sooner, and he crouches longer before it so his body
## tells it (the quake's ring on the floor is a zone, off by default). Static helpers on the
## stride's state (the sim: KronkMoves reads them).


## The storm begins (KronkMoves.phase_entered).
static func storm(st: KronkStride, w: KronkTuning) -> void:
	st.quake_r = w.quake_radius_m
	st.cd_k = w.storm_lurch_cd_k
	st.storm_crouch = w.storm_crouch_ticks


## The landing of a storm lurch shakes the ground round it: true on the tick after he lands
## for a body of radius `r` at `at` inside quake_r of his feet.
static func hits(st: KronkStride, now: int, feet: Vector2, at: Vector2, r: float) -> bool:
	return st.quake_r > 0.0 and now == st.landed_tick + 1 and feet.distance_to(at) <= st.quake_r + r


## The way out of the coming landing's quake for a body at `at` (radius `r`), or zero.
static func away(st: KronkStride, at: Vector2, r: float) -> Vector2:
	var coming: bool = st.lurch == KronkStride.Lurch.CROUCH or st.lurch == KronkStride.Lurch.PUSH
	if st.quake_r <= 0.0 or not coming or st.land_at.distance_to(at) > st.quake_r + r:
		return Vector2.ZERO
	return (at - st.land_at).normalized() if at.distance_to(st.land_at) > 0.05 else Vector2.UP
