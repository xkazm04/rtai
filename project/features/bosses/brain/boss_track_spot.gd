class_name BossTrackSpot
extends RefCounted
## Geometry adapters only. Read the original mount limits from the moves that own them.
## A pad lunge or vault is placed by its own script on the actual plant tick.


static func place(f: BossFight, distance: float) -> Vector2:
	var a: BossAttack = f.attack
	var at: Vector2 = f.body.pos
	if a.leap_m > 0.0:
		var travel: float = minf(distance, a.leap_m)
		var kicker: TorqueMoves = f.moves as TorqueMoves
		if f.t > 0 and kicker != null and a.id == TorqueMoves.SPIN:
			travel = maxf(0.0, travel - kicker.tuning.spin_short_m)
		return at + f.aim * travel
	if a.shape != BossAttack.Shape.CIRCLE:
		return f.origin if f.locked else at
	var crane: KronkMoves = f.moves as KronkMoves
	if crane != null and a.id in crane.tuning.reach_attacks:
		var w: KronkTuning = crane.tuning
		return at + f.aim * clampf(distance, w.reach_min_m, w.reach_max_m)
	if f.moves is KrumpMoves and a.id == KrumpMoves.AIRSTRIKE:
		return at + f.aim * distance
	return f.origin if f.locked else at


static func riding(f: BossFight) -> bool:
	var car: KingMoves = f.moves as KingMoves
	return car != null and car.drive.on() and f.phase < car.foot_phase


static func vault(f: BossFight) -> bool:
	var m: ServoMoves = f.moves as ServoMoves
	return m != null and m.duel != null and m.duel.kit.kind(f.attack.id) == ServoKit.VAULT


static func slide(f: BossFight, a: BossAttack) -> float:
	var m: ServoMoves = f.moves as ServoMoves
	return m.duel.lunge.get(a.id, 0.0) if m != null and m.duel != null else 0.0
