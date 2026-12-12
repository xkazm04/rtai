class_name SparFootwork
extends RefCounted
## Steps between strokes and the outside cut shared with the gather.

const INTERCEPT_S: float = 0.18


## Step round the near shoulder while bodies line up. Tangential motion preserves reach.
static func outside(offset: Vector2, preferred: float) -> Vector2:
	var across: Vector2 = offset.normalized().orthogonal()
	var hand: float = -signf(offset.x * across.x)
	var weight: float = 1.0 - smoothstep(0.9, 1.6, absf(offset.x))
	return across * (hand if hand != 0.0 else preferred) * weight


static func approach(f: BossFight, offset: Vector2, side: float, breathing: bool) -> void:
	var n: Vector2 = offset.normalized()
	BossTurn.face(f, n)
	var gap: float = offset.length() - f.spec.keep_m
	var pace: float = f.spec.move_mps
	var step: Vector2 = n * clampf(gap, -1.0, 1.0)
	if gap > 1.0:
		var lead: Vector2 = f.brain.seen.vel.limit_length(pace) * INTERCEPT_S
		step = (offset + lead).normalized()
		if gap > f.spec.attacks[SparMoves.DRIVE].max_m or f.brain.seen.closing < -pace * 0.6:
			pace *= 1.6
	else:
		var cut: Vector2 = outside(offset, side)
		var arc: Vector2 = cut if cut.length_squared() > 0.1 else n.orthogonal() * side
		step += arc * BossAttack.opt(f.spec.brain, "strafe_k", 0.0)
		if breathing:
			pace *= 0.6
	f.body.pos += step.limit_length(1.0) * pace * SimClock.TICK_DT
