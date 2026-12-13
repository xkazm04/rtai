class_name TorqueVentWalk
extends RefCounted
## n39 unify, round 4 (`--duel-stack`): Torque's vent on his feet. Overheated, he vents for 1.4 s
## (torque.json heat.vent_s) and every hit on him takes x1.5 there: his cash-in. He used to stand
## flat-footed in his steam, and that stand was most of his standing still with Rivet in reach
## (16 % of his free ticks in reach, his other stands 7 %; the other four bosses 1-5 % in all).
## Now he staggers back out of it at a walk, facing Rivet, still in the steam and still open:
## Rivet steps after him to cash in. Only with Rivet inside one of his blows' bands (BossGaps'
## "in reach": nothing to back away from else).
## Moves his body, so it is sim; stateless.

const MPS: float = 0.8


## TorqueDuel.watch, every tick. True: he staggered a step back.
static func step(m: TorqueMoves, f: BossFight) -> bool:
	if not DuelStack.on() or f.brain == null or m.heat.state != TorqueHeat.State.VENT:
		return false
	if f.state != BossFight.State.IDLE or f.dazed <= 0:
		return false
	var read: BossRead = f.brain.seen
	if read.dist < 0.01 or not BossGaps.in_reach(f, read.dist):
		return false
	f.body.pos -= read.rel / read.dist * MPS * SimClock.TICK_DT
	return true
