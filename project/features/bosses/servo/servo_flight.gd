class_name ServoFlight
extends RefCounted
## --servo-look-n45: what is in Servo's way does not hold him up in the air. A vault, a hop, the
## break-off and a long lunge carry him to a spot fixed at their lock, over crates and Rivet alike;
## but every tick the arena took him out of the crate or wall he was over, so he hung behind it and
## crossed what was left in the last two or three ticks (up to 3.8 m in one). Now each tick of a
## flight goes on from where the last one left him, so he is as fast at its end as at its start.
## Where he lands, when, and what the blow takes are the same.

## Ticks he was put back on his way (telemetry).
var held: int = 0
## The attack (by the tick it began) that carries him, and where its last tick left him.
var _of: int = -1
var _at: Vector2 = Vector2.ZERO


## null with the switch off: nothing is stepped or written into the state.
static func make() -> ServoFlight:
	return ServoFlight.new() if ServoSwing.on() else null


## First thing in a tick of his (ServoMoves.tick), before the flight's own next step.
func resume(f: BossFight) -> void:
	if f.state != BossFight.State.WINDUP or f.now() - f.t != _of:
		_of = -1
		return
	held += int(f.body.pos.distance_to(_at) > 0.01)
	f.body.pos = _at


## After the duel's step: where he is once this tick is over, if the row carries him (ServoKit, a
## lunge of more than CARRY_M). The engine takes a hop's step itself, later in the tick
## (BossFight._step_windup).
func note(f: BossFight, duel: ServoDuel) -> void:
	if f.state != BossFight.State.WINDUP or not f.locked:
		return
	var hops: bool = f.attack.leap_m > 0.0
	var lunges: bool = duel.lunge.has(f.attack.id) and not duel.answer.track.tracking(f)
	if lunges and _of < 0:
		lunges = f.origin.distance_to(f.body.pos) > ServoHover.CARRY_M
	if not (hops or lunges or duel.kit.flying):
		return
	_of = f.now() - f.t
	_at = f.body.pos
	if hops:
		_at += (f.origin - _at) / float(maxi(f.attack.windup - f.t, 1))


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_of)
	out.put_float(_at.x)
	out.put_float(_at.y)
