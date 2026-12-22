class_name SquadCall
extends RefCounted
## n39 squad, round 4: the fallback's own tell (the owner's verdict: "keep it if it reads as
## they regroup, then give it a tell"). Before, four heads got chevrons in the same tick and ran;
## nothing said who gave the order or that one was coming. Now one cop CALLS it: for
## SIGNAL_TICKS he stops, turns his back on Rivet toward the way back (the line, or for the push
## along his line toward its middle), holds his fire and shouts (SquadShoutCue: a police yelp cut
## from the siren take; SquadMarksView: shout strokes over his head). The others hold their own
## fight for those ticks; only then does the line move. Every cop on screen faces Rivet but one:
## that one is the order. The push (the line coming back) opens with the same call.

const S := EnemyAgent.State
## 0.5 s: long enough to read at normal speed, short enough that the order is still news.
const SIGNAL_TICKS: int = SimClock.TICK_RATE / 2
## n40: the caller's distance from Rivet the pick prefers (on screen, out of his reach).
const CALL_M: float = 9.0

## Who calls (-1: nobody yet), the tick of the call, where he turns; calls so far (the shout cue
## plays when this rises).
var caller: int = -1
var since: int = -1
var face: Vector2 = Vector2.INF
var calls: int = 0


## Every call the squad can give: the fallback, the push and (n43) a plan.
static func all(tactics: SquadTactics) -> Array[SquadCall]:
	var out: Array[SquadCall] = [tactics.rally.call, tactics.rally.push.call]
	if tactics.playbook != null:
		out.append(tactics.playbook.call)
	return out


## A call by the member of `who` farthest from Rivet (the one with time to stand a beat), who
## turns toward `face_to`. n40 (`--squad-n40`): the one nearest CALL_M off him instead, so the
## caller stands on screen beside the fight, not at its edge (n39: he was often off screen).
func give(who: Array[EnemyAgent], rivet: Vector2, face_to: Vector2, tick: int) -> void:
	var best: float = -INF
	var near: bool = SquadN40.enabled()
	for e: EnemyAgent in who:
		var d: float = e.pos.distance_to(rivet)
		d = -absf(d - CALL_M) if near else d
		if d > best or (d == best and e.id < caller):
			best = d
			caller = e.id
	since = tick
	face = face_to
	calls += 1


## A call by `id` itself (the push: the man at the end of the line).
func give_by(id: int, face_to: Vector2, tick: int) -> void:
	caller = id
	since = tick
	face = face_to
	calls += 1


## True while the call is being given: the line waits.
func signalling(tick: int) -> bool:
	return since >= 0 and tick >= since and tick < since + SIGNAL_TICKS


## True for the caller while he calls: he stands, turned away, and does not fire.
func holds(id: int, tick: int) -> bool:
	return id == caller and signalling(tick)


## The caller's posture this tick: no step, turned toward `face`. EnemyMotor faces Rivet in a
## fight; in PATROL it keeps the facing of a body that does not move, so the turn holds.
func hold(mind: SquadMind) -> Vector2:
	var e: EnemyAgent = mind.agent
	mind.strafing = false
	if mind.destination().is_finite():
		mind.forget_route()
	mind.motion = S.ENGAGE
	e.state = S.PATROL
	if face.is_finite():
		EnemyMotor.turn_toward(e, face - e.pos)
	return Vector2.ZERO
