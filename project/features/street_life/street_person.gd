class_name StreetPerson
extends RefCounted
## One bystander (n43 street): plays its role's loop at its spot, glances at Rivet when he is
## near and steps out of his way; on the place's alarm it flinches, bolts through the door it
## belongs to (or drops at the wall with none near) and comes back once it is calm, some to stare.
## A drawing with a memory: no fighter, no collider, nothing in the replay state.

enum State { LOOP, FLINCH, RUN, INSIDE, COWER, GAPE }

const PX: float = SimConst.PX_PER_M
## How far a body travels for one turn of the walk sheet: two steps.
const STRIDE_PX: float = 1.45 * PX
const NEAR_PX: float = 5.0
## A foe this close: no freezing, run.
const FOE_M: float = 5.0
const REROUTE: int = 12
const FADE: float = 1.0 / 7.0
## The share of people who stop and look when they come back out.
const GAPERS: float = 0.6

var who: String
var salt: float
var size_k: float
var pos: Vector2
var face: int = 2
var pose: StringName = &"stand"
var frame: int = 1
var item: StringName = &""
var mark: StringName = &""
var mark_k: float = 0.0
## 1 = in the open, 0 = gone through the door.
var seen: float = 1.0
var umbrella: float = 0.0
var state: State = State.LOOP
## Stands under an awning in the rain: needs no umbrella.
var sheltered: bool = false
var door: Vector2 = StreetEnv.NOWHERE
var exits: StreetExits = null

var _role: StreetLifeTable.Role
var _home: Vector2
var _strip: Rect2
var _t: StreetLifeTable
var _since: int = 0
var _gait: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _sample: StreetLifeTable.Sample = StreetLifeTable.Sample.new()


func _init(
	table: StreetLifeTable, role: StreetLifeTable.Role, home: Vector2, strip: Rect2, key: int
) -> void:
	_t = table
	_role = role
	_home = home
	_strip = strip
	salt = StreetEnv.unit(key, 5)
	size_k = 0.94 + 0.12 * StreetEnv.unit(key, 6)
	pos = home
	who = role.who[int(StreetEnv.unit(key, 7) * role.who.size())]


func step(env: StreetEnv, alarm: StreetAlarm, loop: int) -> void:
	seen = move_toward(seen, 0.0 if state == State.INSIDE else 1.0, FADE)
	mark = &""
	match state:
		State.LOOP, State.GAPE:
			if alarm.phase == StreetAlarm.Phase.FLEE or alarm.phase == StreetAlarm.Phase.SHUT:
				_enter(State.FLINCH, env.tick)
				face = StreetEnv.octant(alarm.from - pos)
			elif state == State.GAPE:
				_gape(env, alarm)
			else:
				_live(env, loop)
		State.FLINCH:
			_hold(&"brace")
			var frozen: int = _t.ticks(&"flinch_s") + roundi(16.0 * salt)
			if env.tick - _since > frozen or env.foe_near(pos, FOE_M):
				_enter(State.RUN if door != StreetEnv.NOWHERE else State.COWER, env.tick)
				_flee(env)
		State.RUN:
			if env.open_street and env.tick % REROUTE == 0 and env.foe_near(pos, FOE_M):
				_flee(env)
			if _walk(_path[0], _t.num(&"run_mps") * (0.9 + 0.2 * salt)):
				_path.remove_at(0)
				if _path.is_empty():
					_enter(State.INSIDE, env.tick)
		State.INSIDE:
			var late: float = 320.0 if env.open_street else 140.0  # a row there shares its doors
			if alarm.calm() and alarm.age(env.tick) > roundi(late * salt):
				_enter(State.GAPE if salt < GAPERS else State.LOOP, env.tick)
		State.COWER:
			_hold(&"brace")
			if alarm.calm() and alarm.age(env.tick) > roundi(90.0 * salt):
				_enter(State.LOOP, env.tick)
	_shade(env)


## Behind a parapet the nearest door will do; on an open pavement, a way out of the fight.
func _flee(env: StreetEnv) -> void:
	_path = [door]
	if env.open_street and exits != null and not exits.ways.is_empty():
		_path = StreetRoute.pick(pos, exits.ways, exits.kerb_y, env)
		door = _path[-1]


## Walks inside `lane` (px) only.
func keep_to(lane: Rect2) -> void:
	_strip = lane
	pos = pos.clamp(lane.position, lane.end)


func hidden() -> bool:
	return state == State.INSIDE and seen <= 0.0


func _enter(to: State, tick: int) -> void:
	state = to
	_since = tick


func _hold(with: StringName) -> void:
	pose = with
	frame = 1
	item = &""


## Back at his own spot (never a crowd at the door), then a hand at the mouth and a look at where
## the shots were.
func _gape(env: StreetEnv, alarm: StreetAlarm) -> void:
	item = &""
	if not _walk(_aside(_home, env), _t.num(&"walk_mps")):
		_since = env.tick
		return
	_hold(&"hush" if (env.tick - _since) % 90 < 60 else &"stand")
	face = StreetEnv.octant(alarm.from - pos)
	if env.tick - _since > 70 + roundi(130.0 * salt):
		_enter(State.LOOP, env.tick)


func _live(env: StreetEnv, loop: int) -> void:
	_role.sample(loop, _sample)
	var beat: StreetLifeTable.Beat = _sample.beat
	var goal: Vector2 = _home + _sample.offset * Vector2(PX, _strip.size.y)
	goal = _aside(goal.clamp(_strip.position, _strip.end), env)
	item = beat.item
	if not _walk(goal, _t.num(&"walk_mps")):
		return
	pose = beat.pose
	face = beat.face
	if beat.pose == &"walk":
		frame = _step_frame()
		return
	frame = 1
	mark = beat.mark
	mark_k = _sample.k
	if beat.pose == &"stand" and beat.item != &"read" and _notices(env):
		face = StreetEnv.octant(env.rivet - pos)


## True when he is close enough to stare at, and this one is the staring kind.
func _notices(env: StreetEnv) -> bool:
	if env.rivet == StreetEnv.NOWHERE or salt > 0.75:
		return false
	return env.rivet.distance_to(pos) < _t.num(&"look_m") * PX


## `goal` moved out of Rivet's way, along the pavement and never off it.
func _aside(goal: Vector2, env: StreetEnv) -> Vector2:
	var room: float = _t.num(&"step_aside_m") * PX
	if env.rivet == StreetEnv.NOWHERE or env.rivet.distance_to(goal) > room:
		return goal
	var side: float = 1.0 if goal.x >= env.rivet.x else -1.0
	var out: Vector2 = Vector2(env.rivet.x + side * room, goal.y)
	return out.clamp(_strip.position, _strip.end)


## One tick toward `goal`; true when there. A goal that drifts with a walking beat is followed.
func _walk(goal: Vector2, mps: float) -> bool:
	var d: Vector2 = goal - pos
	var reach: float = mps * PX * SimClock.TICK_DT
	_gait += minf(d.length(), reach) / STRIDE_PX
	if d.length() <= maxf(reach, NEAR_PX if state == State.LOOP and pose != &"walk" else 0.0):
		pos = goal
		return true
	pos += d.normalized() * reach
	pose = &"walk"
	face = StreetEnv.octant(d)
	frame = _step_frame()
	return false


func _step_frame() -> int:
	return posmod(floori(_gait * 4.0), 4)


func _shade(env: StreetEnv) -> void:
	var up: bool = env.rain > 0.12 + 0.5 * salt and not sheltered
	up = up and (state == State.LOOP) and pose != &"brace"
	umbrella = move_toward(umbrella, 1.0 if up else 0.0, 1.0 / 16.0 if up else 1.0 / 6.0)
