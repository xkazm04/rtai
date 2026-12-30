class_name TorqueLowFists
extends RefCounted
## n45 torque-walk (render only, `--torque-walk-n45`): an arm of Torque's goes up or back for a blow
## and for nothing else. Off a blow he is drawn only in cells that carry both rivet guns low: his
## walk sheet's (walking, circling, hopping, waiting, squaring up, between phases) and TorqueActs'
## doubled-over one (spent after a blow, venting, broken). In a wind-up an arm is drawn back until
## the blow goes (TorqueTells). On the ticks he really turns a hit (TorqueWard, BossHurt.guarding)
## both guns are barred across his belly. One thing still flings his arms up: the recoil of a
## perfect parry, over backwards. Drawings only: no clock of a tell, a blow or a recovery moves.

const FLAG: String = "--torque-walk-n45"
## The walk sheet's two drawings with both boots under him: skip by skip they change.
const STANDS: Array[int] = [3, 7]
## Spent he stays down for this share of the recovery, then he straightens up.
const SPENT_SHARE: float = 0.76
const SPENT_DIP: Array[float] = [0.02, 0.08]
## A delayed beat: weight back on his heels, chest up, guns hanging.
const WAIT_TILT: float = -0.17
const WAIT_TALL: float = 1.1
const SWELL: float = 0.1
const SWELL_TICKS: float = 72.0

## Tests force it (-1 = read the launch flags).
static var forced: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## TorquePose has read the fight: the same clocks, other drawings.
static func repose(p: TorquePose, f: BossFight) -> void:
	match f.state:
		BossFight.State.IDLE:
			if p.row == TorqueCard.TUCK:  # the delayed beat (TorquePose._wait), k = how far in
				var k: float = (p.height - 1.0) / 0.19
				p.row = -1
				p.lean = signf(p.lean) * absf(WAIT_TILT) * k
				_stand(p, lerpf(1.0, WAIT_TALL, k))
		BossFight.State.TRANSITION:
			_stand(p, 1.0 + SWELL * sin(PI * clampf(float(f.t) / SWELL_TICKS, 0.0, 1.0)))
		BossFight.State.WINDUP:
			if f.attack.id == &"feint":
				p.row = TorqueCard.REAR if f.t < 5 else -1
			elif TorqueTells.LOAD.has(f.attack.id) or p.row == TorquePose.LOW:
				p.row = TorqueCard.REAR
		BossFight.State.RECOVER:
			_spend(p, f)


static func _stand(p: TorquePose, tall: float) -> void:
	p.height = tall
	p.width = 1.0 + (1.0 - tall) * 0.52


static func _spend(p: TorquePose, f: BossFight) -> void:
	if not spent(f, null):
		p.row = -1
		return
	p.row = TorquePose.LOW
	var into: float = smoothstep(0.0, 0.25, float(f.t) / float(maxi(f.attack.recovery, 1)))
	_stand(p, 1.0 - SPENT_DIP[int(f.attack.tier == &"heavy")] * into)


## His blow is over and he has nothing left, he vents, or his stance is broken: doubled over.
static func spent(f: BossFight, moves: TorqueMoves) -> bool:
	match f.state:
		BossFight.State.RECOVER:
			var gone: float = float(f.t) / float(maxi(f.attack.recovery, 1))
			return f.attack.damage > 0.0 and gone < SPENT_SHARE
		BossFight.State.IDLE:
			return moves != null and moves.heat.state == TorqueHeat.State.VENT
	return f.state == BossFight.State.DOWN


## He turns a hit on his forearms right now: only then his guard shows.
static func guards(f: BossFight, moves: TorqueMoves) -> bool:
	return f.now() - moves.ward.turn_tick < TorqueCard.WARD_TICKS or BossHurt.guarding(f)


## The attack sheet's row for the card, `row` being what TorqueCard chose, or -1: the walk sheet.
static func rest(f: BossFight, moves: TorqueMoves, tell: TorquePose, row: int) -> int:
	match f.state:
		BossFight.State.WINDUP:
			return tell.row if f.brain != null else row
		BossFight.State.ACTIVE, BossFight.State.DEFEATED:
			return row
	if TorqueActs.hurt_act(f) != TorqueActs.Act.NONE:
		return TorquePose.LOW
	if guards(f, moves):
		return TorqueCard.TUCK
	return TorquePose.LOW if spent(f, moves) else -1


## The act that stands on the attack cell: the reel's beat with an arm up gives way to the stumble,
## and spent he hangs over his guns.
static func act(f: BossFight, moves: TorqueMoves, now: TorqueActs.Act) -> TorqueActs.Act:
	if now == TorqueActs.Act.REEL_A:
		return TorqueActs.Act.STUMBLE
	if now != TorqueActs.Act.NONE or guards(f, moves):
		return now
	return TorqueActs.Act.STRUCK if spent(f, moves) else now


## The walk sheet's drawing while no walk is on: a bound holds a stride, a skip changes his boots.
static func boots(kind: TorqueGait.Kind, bounds: int) -> int:
	if kind in [TorqueGait.Kind.BOUND, TorqueGait.Kind.RUN, TorqueGait.Kind.HOP]:
		return TorqueCard.STRIDES[bounds % TorqueCard.STRIDES.size()]
	return STANDS[bounds % STANDS.size()]
