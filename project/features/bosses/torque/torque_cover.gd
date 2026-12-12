class_name TorqueCover
extends RefCounted
## Only the last tracking step can turn an impossible strike into a pursuit.
## A charge can still close distance and a leap can clear cover.


static func pull(f: BossFight, target: Vector2, radius: float) -> void:
	if f.brain == null or f.state != BossFight.State.WINDUP or f.locked:
		return
	var a: BossAttack = f.attack
	if f.tell_left() != a.lock or a.damage <= 0.0:
		return
	if a.shape != BossAttack.Shape.CONE and a.shape != BossAttack.Shape.LINE:
		return
	var reach: float = a.range_m + (radius if a.shape == BossAttack.Shape.CONE else 0.0)
	if f.brain.seen.los_blocked or f.body.pos.distance_to(target) > reach:
		@warning_ignore("return_value_discarded")
		f.daze(0)  # drop this tell and start circling again this tick
