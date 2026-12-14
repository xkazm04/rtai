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
## n40 duel (DuelN40): backed against the floor's edge or a car he stood pinned in his steam for
## half a second at a time (the last of his stands in reach). Now, when the step straight back has
## no room, he staggers back and round (45 degrees), then along the edge (90), turning first to the
## side of the floor's middle; with no room any way, a corner holds him and Rivet earned it.

const MPS: float = 0.8
## The turns tried off straight back, in degrees, each to the middle's side first.
const BENDS: Array[float] = [45.0, 90.0]


## TorqueDuel.watch, every tick. True: he staggered a step back.
static func step(m: TorqueMoves, f: BossFight) -> bool:
	if not DuelStack.on() or f.brain == null or m.heat.state != TorqueHeat.State.VENT:
		return false
	if f.state != BossFight.State.IDLE or f.dazed <= 0:
		return false
	var read: BossRead = f.brain.seen
	if read.dist < 0.01 or not BossGaps.in_reach(f, read.dist):
		return false
	var back: Vector2 = -read.rel / read.dist * MPS * SimClock.TICK_DT
	f.body.pos += slide(f, back) if DuelN40.on() else back
	return true


## The step `back`, or the first bend of it with room (zero: cornered). Without the tracking
## layer's floor (a bare test fight) the step is taken as it is.
static func slide(f: BossFight, back: Vector2) -> Vector2:
	if f.track == null:
		return back
	var route: BossTrackRoute = f.track.walk.route()
	var r: float = f.body.radius_m
	if route.has_room(f.body.pos + back, r):
		return back
	var to_mid: Vector2 = route.middle(f.spec.arena.boss_at) - f.body.pos
	var side: float = 1.0 if back.rotated(PI / 2.0).dot(to_mid) >= 0.0 else -1.0
	for deg: float in BENDS:
		for s: float in [side, -side]:
			var bent: Vector2 = back.rotated(deg_to_rad(deg) * s)
			if route.has_room(f.body.pos + bent, r):
				return bent
	return Vector2.ZERO
