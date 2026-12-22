class_name WinchHunt
extends RefCounted
## n44 (`--turns-n44`): the winch against a man who runs. He aims where Rivet will be, not where he
## is, and keeps the arm down while nothing he throws could reach; he walks to where Rivet is
## going. And his cable only ever gets shorter: Rivet sprints faster than the reel pulls, so he
## used to run off with the hook in him until it let go. Now he drags the winch after him, on its
## heels, until the fist lands. The ways out are the ones that were there: change course or roll
## when the arm locks, parry the hook, hit the winch, roll off the cable, parry the punch. Speeds,
## ranges, times and damage are the rows of new_foes.json.

## How fast the read of his run follows him, a tick: a zigzag stays hard to lead.
const PACE_K: float = 0.12
## His throws lock this many ticks sooner now that they are led (the glint with it): a runner who
## sees it has the time to change course that his own legs need, even one sprinting straight at
## him. From the lock on the arm follows nobody.
const LOCK_MORE: int = 12
## Whoever closes in on the winch at this many metres a second or more is not led at all.
const CLOSE_MPS: float = 3.0
## Metres short of the hook's reach at which a throw is still worth it.
const SPARE_M: float = 0.5
const FIST_SPARE_M: float = 0.1
## Seconds of Rivet's run ahead of him the winch walks to.
const CUT_S: float = 1.0

var _pace: Vector2 = Vector2.ZERO


static func on() -> bool:
	return ConductorShells.plays(ConductorShells.WINCH)


## Once a tick: how he runs, smoothed.
func watch(pit: EnemyPit) -> void:
	_pace = _pace.lerp(pit.rivet_vel, PACE_K)


## Where the hook meets him if it leaves `from` in `wait_s` and he keeps running as he does.
func meets(
	from: Vector2, at: Vector2, wait_s: float, row: NewFoeTable.Row, pace: Vector2 = _pace
) -> Vector2:
	var to: Vector2 = at
	for _i: int in 3:
		to = at + pace * (wait_s + from.distance_to(to) / row.num("hook_mps"))
	return to


## The part of his run the arm leads: what carries him away or across, and the less of it the
## faster he closes in. Whoever comes at the winch is aimed at where he is.
func _led(from: Vector2, at: Vector2) -> Vector2:
	var inward: Vector2 = at.direction_to(from)
	var closing: float = maxf(_pace.dot(inward), 0.0)
	return (_pace - inward * closing) * (1.0 - smoothstep(0.0, CLOSE_MPS, closing))


## The line of a throw that leaves in `left` ticks.
func leads(from: Vector2, at: Vector2, left: int, row: NewFoeTable.Row) -> Vector2:
	return from.direction_to(meets(from, at, left * SimClock.TICK_DT, row, _led(from, at)))


## A throw begun now could reach him.
func worth(from: Vector2, at: Vector2, row: NewFoeTable.Row) -> bool:
	var to: Vector2 = meets(from, at, row.num("windup_s"), row)
	return from.distance_to(to) <= row.num("hook_reach_m") - SPARE_M


## How near he must be for the fist to land. punch_m is further out than the arm is long: a Rivet
## who stood between the two was punched at for ever and never touched.
static func fist_m(e: EnemyAgent, rivet: Fighter) -> float:
	return e.arch.alt_weapon.reach_m + rivet.radius_m - FIST_SPARE_M


## He is out of reach, or running out of it, or too near for the hook and too far for the fist:
## standing on the ring would only watch him.
func chases(e: EnemyAgent, at: Vector2, row: NewFoeTable.Row) -> bool:
	var d: float = e.pos.distance_to(at)
	if not e.sees or d < row.num("throw_min_m"):
		return e.sees
	return d > row.num("throw_max_m") or not worth(e.pos, at, row)


## The walk between throws once he is out of reach: to where he is going, not to where he was.
func cut_off(e: EnemyAgent, at: Vector2) -> Vector2:
	var to: Vector2 = at + _pace * CUT_S - e.pos
	return to.normalized() * e.arch.speed_mps


## One tick on a cable that may be `length` metres long after it: the reel pulls Rivet in; what he
## runs off with, or a wall holds back, the winch makes good with its own body.
static func tow(
	e: EnemyAgent, h: Fighter, arena: CombatArena, map: GuardRouteMap, length: float
) -> void:
	var rivet: Fighter = arena.rivet
	var pull: float = NewFoeTable.shipped().row(NewFoes.WINCH).num("reel_mps") * SimClock.TICK_DT
	pull = minf(pull, maxf(rivet.pos.distance_to(h.pos) - length, 0.0))
	var to: Vector2 = rivet.pos + rivet.pos.direction_to(h.pos) * pull
	if not NewFoeBrain.blocked(arena, map, rivet.pos, to):
		rivet.pos = to
	var slack: float = h.pos.distance_to(rivet.pos) - length
	if slack <= 0.0:
		return
	to = h.pos + h.pos.direction_to(rivet.pos) * slack
	h.pos = NewFoeBrain.keep_out(arena, NewFoeBrain.slide(arena, map, h.pos, to), h.radius_m)
	e.pos = h.pos
