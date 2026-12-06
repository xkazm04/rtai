class_name BossBotParry
extends RefCounted
## `--bot-parry` (with --bot=boss --stance=on): the boss bot stands up to a blow a parry takes and
## raises the guard as it arrives, instead of dodging it. It reads the sim only, so a run replays.

const FLAG: String = "--bot-parry"
## The guard goes up this many ticks before the blow reaches Rivet.
const EARLY_TICKS: int = 5


## A coming blow this bot parries rather than dodges.
static func answers(f: BossFight) -> bool:
	return f.attack != null and f.attack.parryable and f.attack.shape == BossAttack.Shape.CHARGE


static func raise_now(f: BossFight, me: Vector2, r: float) -> bool:
	if not answers(f):
		return false
	var a: BossAttack = f.attack
	var gap: float = me.distance_to(f.body.pos) - f.body.radius_m - a.width_m * 0.5 - r
	var near: bool = gap <= a.move_mps * SimClock.TICK_DT * EARLY_TICKS
	var begins: bool = f.state == BossFight.State.WINDUP and f.tell_left() <= EARLY_TICKS
	return near and (begins or f.state == BossFight.State.ACTIVE)
