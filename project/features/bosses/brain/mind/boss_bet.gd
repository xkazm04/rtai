class_name BossBet
extends RefCounted
## What a boss does with a read (n43): one bet on one blow, told by his body and fixed before the
## blow falls. HOLD: he stops at the top of his tell and lets it fall late (the general's held
## beat, KrumpBeat, for every boss): a press on the count meets nothing. CUT: while his aim still
## follows Rivet he steps across and aims to the side Rivet always leaves by; from the lock
## nothing moves (d8), so a Rivet who goes the other way, or stays and parries, beats it. A bet
## that lost leaves him over-committed (`caught`): he goes on past Rivet, his flank turned, and
## his recovery stands open. Sim state: hashed through BossMind.

const HOLD: StringName = &"hold"
const CUT: StringName = &"cut"
const NONE: StringName = &""
## Ticks the over-step of a lost bet takes.
const SLIP_TICKS: int = 16
## A cone's edge keeps this much of a standing Rivet inside (rad).
const EDGE_RAD: float = 0.2

var table: BossMindTable
var kind: StringName = NONE
## +1 / -1 along (Rivet - boss).orthogonal(): the side the cut goes to.
var side: float = 0.0
## Ticks the held tell still stands.
var left: int = 0
## Ticks the lost bet still holds his recovery open.
var caught: int = 0
var _hold: int = 0
var _slip: int = 0
var _facing: Vector2 = Vector2.RIGHT
var _way: Vector2 = Vector2.ZERO


func _init(t: BossMindTable) -> void:
	table = t


## A blow a held beat can be put on: his own body's, not a hop (it would land and wait).
static func can_hold(a: BossAttack) -> bool:
	return (
		a.damage > 0.0
		and a.shape != BossAttack.Shape.NONE
		and a.leap_m <= 0.0
		and (a.melee or a.blockable)
	)


## A blow whose aim can lean to a side.
static func can_cut(f: BossFight, a: BossAttack) -> bool:
	if a.damage <= 0.0 or a.shape == BossAttack.Shape.NONE:
		return false
	return a.shape != BossAttack.Shape.CIRCLE or a.leap_m > 0.0 or _reaches(f, a)


## `hold`: the ticks his tell will stand still at its top.
func place(p_kind: StringName, p_side: float, hold: int) -> void:
	kind = p_kind
	side = p_side
	_hold = hold
	left = 0


func clear() -> void:
	kind = NONE
	left = 0
	_hold = 0


## BossTurn.track (and Kronk's ring): how far to the side of `target` the tell looks, so that a
## Rivet who stands still is still inside the blow.
func aside(f: BossFight, target: Vector2) -> Vector2:
	if kind != CUT or f.attack == null:
		return Vector2.ZERO
	var d: Vector2 = target - f.body.pos
	var dist: float = d.length()
	if dist < 0.01:
		return Vector2.ZERO
	var a: BossAttack = f.attack
	var m: float = table.cut_m
	match a.shape:
		BossAttack.Shape.CONE:
			var most: float = maxf(deg_to_rad(a.arc_deg) * 0.5 - EDGE_RAD, 0.0)
			m = minf(m, dist * tan(minf(most, 1.2)))
		BossAttack.Shape.CIRCLE:
			m = minf(m, a.radius_m * 0.6)
		_:
			m = minf(m, a.width_m * 0.5)
	return d.orthogonal() / dist * side * m


## Every tick, after the boss script moved him (BossMind.step).
func step(f: BossFight, target: Vector2) -> void:
	match f.state:
		BossFight.State.WINDUP:
			if kind == CUT and not f.locked:
				_across(f, target)
			elif kind != NONE:
				_stand(f)
		BossFight.State.RECOVER:
			_overstep(f)
		BossFight.State.IDLE, BossFight.State.DOWN, BossFight.State.TRANSITION:
			caught = 0


## The bet on the blow that just ended lost. `past`: he goes on by himself (a parry already threw
## him: he only stays open longer).
func lose(f: BossFight, past: bool) -> void:
	caught = table.caught_ticks
	_slip = SLIP_TICKS if past else 0
	_facing = f.aim
	_way = f.aim
	if kind == CUT:
		_way = (f.aim + f.aim.orthogonal() * side).normalized()


func write_state(out: StreamPeerBuffer) -> void:
	out.put_8([NONE, HOLD, CUT].find(kind))
	out.put_float(side)
	out.put_32(left)
	out.put_32(caught)
	out.put_32(_hold)
	out.put_32(_slip)


## The clock stands with hold_at ticks of the tell left; the target stays where it locked.
func _stand(f: BossFight) -> void:
	if _hold > 0 and f.tell_left() <= table.hold_at:
		left = _hold
		_hold = 0
	if left > 0:
		left -= 1
		f.t -= 1


## A step across, round Rivet, while the aim is still free: it eases in and is spent at the lock.
func _across(f: BossFight, target: Vector2) -> void:
	var d: Vector2 = target - f.body.pos
	var dist: float = d.length()
	if dist < 0.5 or BossTrackSpot.riding(f):
		return
	var ease_k: float = clampf(float(f.t) / 6.0, 0.0, 1.0)
	f.body.pos += d.orthogonal() / dist * side * table.cut_mps * ease_k * SimClock.TICK_DT


## The recovery's clock stands (the punish window stays open) and he does not turn back yet.
func _overstep(f: BossFight) -> void:
	if caught <= 0:
		return
	caught -= 1
	if f.t >= 3:
		f.t -= 1
	if _slip <= 0:
		return
	var n: float = float(SLIP_TICKS)
	f.body.pos += _way * table.caught_m * 2.0 * float(_slip) / (n * (n + 1.0))
	f.body.facing = _facing
	_slip -= 1


static func _reaches(f: BossFight, a: BossAttack) -> bool:
	var crane: KronkMoves = f.moves as KronkMoves
	return crane != null and a.id in crane.tuning.reach_attacks
