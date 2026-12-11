class_name KingPlateBlows
extends RefCounted
## n37 visual (render only): the two blows of the King's plates that are not a straight throw
## (KingPlates draws those): the sweep's full turn and the slam's rise and fall.


## The sweep: both plates at arm's length, one full turn through the active window.
static func sweep(v: KingPlates, at: Vector2, a: BossAttack, k: float) -> void:
	var fight: BossFight = v.fight
	var p: float = BossView.INK_PX_PER_M
	var turn: float = TAU * k if fight.state == BossFight.State.ACTIVE else 0.0
	var r: float = a.radius_m * 0.75
	if fight.state == BossFight.State.WINDUP:
		r = lerpf(KingPlates.SHOULDER_M, a.radius_m * 0.75, k)
	elif fight.state == BossFight.State.RECOVER:
		r = lerpf(r, KingPlates.SHOULDER_M, smoothstep(0.0, KingPlates.RETRACT_K, k))
		if k >= KingPlates.RETRACT_K:
			return
	var up: Vector2 = ViewMode.shared().lift_px(KingPlates.CHEST_M)
	for hand: float in [-1.0, 1.0]:
		var dir: Vector2 = fight.aim.orthogonal().rotated(turn) * hand
		if fight.state == BossFight.State.ACTIVE:  # the arc it has just swept
			var from: float = dir.angle() - minf(turn, 1.2)
			v.draw_arc(at + up, r * p, from, dir.angle(), 12, Color(KingPlates.GOLD_HI, 0.7), 7.0)
		v.plate(at, at + dir * r * p, KingPlates.CHEST_M, 1.0)


## The slam: through the tell both plates rise over his crown on their pistons (to RAISE_M,
## growing), then come down flat on the ring and stay there while he recovers.
static func slam(v: KingPlates, at: Vector2, a: BossAttack, k: float) -> void:
	var fight: BossFight = v.fight
	var p: float = BossView.INK_PX_PER_M
	if fight.state == BossFight.State.WINDUP:
		var rise: float = smoothstep(0.0, 0.7, k)
		var high: float = lerpf(KingPlates.CHEST_M, KingPlates.RAISE_M, rise)
		for hand: float in [-1.0, 1.0]:
			var out: Vector2 = at + fight.aim.orthogonal() * hand * KingPlates.SHOULDER_M * 1.9 * p
			if k > 0.7:  # they strain at the top
				out.x += sin(float(fight.t) * 2.3 + hand) * 1.5
			v.plate(out, out, high, 1.0 + 0.3 * rise, KingPlates.CHEST_M)
		return
	if fight.state == BossFight.State.RECOVER and k > 0.7:
		return
	var ring: Vector2 = BossView.ink_px(fight.origin)
	var side: Vector2 = fight.aim.orthogonal() * a.radius_m * 0.3 * p
	for hand: float in [-1.0, 1.0]:
		v.plate(ring + side * hand, ring + side * hand, 0.1, 1.35)
