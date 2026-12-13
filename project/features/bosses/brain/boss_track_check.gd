class_name BossTrackCheck
extends RefCounted
## A last reach check before a plant. A checked swing recovers without an active frame,
## a parry, a follow-up signal or any of the side effects of a completed blow.


## A pick band can be much wider than the actual blow. Keep the band and cooldown,
## but don't waste a tell outside contact distance unless Rivet is running into it.
static func fits(f: BossFight, a: BossAttack, distance: float) -> bool:
	if not a.fits(distance):
		return false
	if f.track == null or not f.track.owns_windup() or a.damage <= 0.0:
		return true  # no tracker, a boss who aims his own tells (his lane's picks), or no blow
	var approaching: float = maxf(0.0, f.brain.seen.closing)
	var seconds: float = maxf(0.0, (a.windup - f.track.row.lock_ticks) * SimClock.TICK_DT)
	var near: float = distance - approaching * minf(f.track.row.lead_s, seconds)
	var radius: float = f.track.target_r
	match a.shape:
		BossAttack.Shape.CHARGE:
			return near <= travel(a) + f.body.radius_m + a.width_m * 0.5 + radius
		BossAttack.Shape.LINE:
			return near <= a.range_m + BossTrackSpot.slide(f, a)
		BossAttack.Shape.CONE:
			return near <= a.range_m + radius + BossTrackSpot.slide(f, a)
		BossAttack.Shape.CIRCLE:
			if a.leap_m > 0.0:
				return near <= a.leap_m + a.radius_m + radius
	return true


static func travel(a: BossAttack) -> float:
	return minf(a.range_m, a.move_mps * a.active * SimClock.TICK_DT)


static func reaches(f: BossFight, at: Vector2, radius: float) -> bool:
	var a: BossAttack = f.attack
	if a.damage <= 0.0 or a.shape == BossAttack.Shape.NONE:
		return true  # movement, feints and calls do not strike with this geometry
	if a.shape == BossAttack.Shape.CHARGE:
		var along: float = clampf((at - f.origin).dot(f.aim), 0.0, travel(a))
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
		var car: KingCarDrive = (f.moves as KingMoves).drive
		car.steer(to, car.pivot_k)
		return
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	var side: float = 1.0 if f.brain.seen.orbit_dps < 0.0 else -1.0
	var across: Vector2 = to.orthogonal() * side
	var dir: Vector2 = across if f.t * 3 <= row.check_ticks else to
	f.body.pos += dir * mps * SimClock.TICK_DT
