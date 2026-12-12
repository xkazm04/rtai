class_name BossTrackReflex
extends RefCounted
## An answer to the current read, independent of the picker. A committed body can
## acknowledge a cue but only free feet get a step. No dodge, i-frames or new attack.

enum Cue { NONE, HAND, ROLL, SHOT }

const SPAN: int = 10
const ACROSS: float = 0.8
const INWARD: float = 0.6

var cue: Cue = Cue.NONE
var at: int = -SPAN
var bearing: Vector2 = Vector2.RIGHT
var stepped: int = -1
var _wind: bool = false
var _swing: bool = false
var _side: float = 1.0
var _shots: int = 0
var _fired: bool = false


## The stage counts accepted fire even for an intent with no GunHand (arena bots).
## Consume the union with BossRead.shooting once, without changing its other listeners.
func shots(count: int) -> void:
	_fired = count > _shots
	_shots = count


func read(f: BossFight) -> void:
	var s: BossRead = f.brain.seen
	var hand: bool = s.winding and not _wind or s.swinging and not _swing
	_wind = s.winding
	_swing = s.swinging
	var shot: bool = s.shooting or _fired
	_fired = false
	if disabled(f):
		cue = Cue.NONE
		return
	if not (s.rolled or hand or shot):
		return
	cue = Cue.ROLL if s.rolled else (Cue.HAND if hand else Cue.SHOT)
	at = f.now()
	bearing = s.rel.normalized() if s.dist > 0.01 else f.body.facing
	_side = signf(s.orbit_dps) if absf(s.orbit_dps) >= f.brain.table.strafe_cut_dps else -_side


static func disabled(f: BossFight) -> bool:
	var s: BossRead = f.brain.seen
	return (
		s.los_blocked
		or s.hp_frac <= 0.0
		or f.dazed > 0
		or f.state in [BossFight.State.DOWN, BossFight.State.TRANSITION, BossFight.State.DEFEATED]
	)


func live(f: BossFight) -> bool:
	return cue != Cue.NONE and f.now() - at < SPAN and not disabled(f)


## The first step is the strongest. Come off a firing line diagonally. Turn across a
## swing without leaving punish distance. Cut towards the exit of a roll.
func step(f: BossFight, from: Vector2, target: Vector2) -> Vector2:
	var d: Vector2 = target - from
	var to: Vector2 = d.normalized() if d != Vector2.ZERO else bearing
	var row: BossTrackRow = f.track.row
	var k: float = 1.0 - 0.5 * float(f.now() - at) / SPAN
	var m: float = row.reset_mps * 2.0 * k * SimClock.TICK_DT
	stepped = f.now()
	if cue == Cue.ROLL:
		return from + BossTrackWalk.intercept(d, f.brain.seen.vel, row.cut_s) * m
	if cue == Cue.HAND and d.length() > 0.01:
		var arc: float = minf(m / d.length(), 2.0 * SimClock.TICK_DT)
		return target - d.rotated(-_side * arc)
	return from + (to.orthogonal() * _side * ACROSS + to * INWARD) * m


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(at)
	out.put_8(cue)
	out.put_float(bearing.angle())
	out.put_float(_side)
	out.put_32(_shots)
	out.put_8(int(_wind))
	out.put_8(int(_swing))
