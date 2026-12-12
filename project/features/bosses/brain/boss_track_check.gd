class_name BossTrackCheck
extends RefCounted
## A last reach check before a plant. A checked swing recovers without an active frame,
## a parry, a follow-up signal or any of the side effects of a completed blow.


static func reaches(f: BossFight, at: Vector2, radius: float) -> bool:
	var a: BossAttack = f.attack
	if a.damage <= 0.0 or a.shape == BossAttack.Shape.NONE:
		return true  # movement, feints and calls do not strike with this geometry
	if a.shape == BossAttack.Shape.CHARGE:
		var distance: float = minf(a.range_m, a.move_mps * a.active * SimClock.TICK_DT)
		var along: float = clampf((at - f.origin).dot(f.aim), 0.0, distance)
		var nearest: Vector2 = f.origin + f.aim * along
		return BossZone.body_hits(nearest, f.body.radius_m, a, at, radius)
	if BossTrackSpot.vault(f):
		# A cross-up goes past a stationary opponent. Its chain, not the landing ring,
		# threatens him if he stands still. Only commit when still vaulting over him.
		var to: Vector2 = at - f.body.pos
		return to.dot(f.aim) > 0.0 and to.length() <= a.max_m
	return BossZone.hits(a, f.origin, f.aim, at, radius)


## Pull the leading foot across, then push off toward the escape. Never strafe a vehicle.
static func step(f: BossFight, target: Vector2, row: BossTrackRow) -> void:
	var to: Vector2 = (target - f.body.pos).normalized()
	if to == Vector2.ZERO:
		to = f.body.facing
	f.body.facing = BossTurn.rotate(f.body.facing, to, row.turn_dps)
	f.aim = f.body.facing
	if BossTrackSpot.riding(f):
		return
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	var side: float = 1.0 if f.brain.seen.orbit_dps < 0.0 else -1.0
	var across: Vector2 = to.orthogonal() * side
	var dir: Vector2 = across if f.t * 3 <= row.check_ticks else to
	f.body.pos += dir * mps * SimClock.TICK_DT
