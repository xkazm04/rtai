extends RefCounted
## n39 squad: the group gauge. Reads every living gauntlet wave member after each tick and
## tallies how the street enemies behave as a group. Read-only: clear_line, no RNG, no writes.
##   idle     share of foe-ticks a foe stands still, not attacking, while Rivet is in clear sight
##   arcs     how many of 8 sectors around Rivet the foes near him cover (queue or surround)
##   lanes    shooter-ticks and rounds with a squad mate standing in the line of fire
##   blind    share of foe-ticks a foe that cannot see Rivet stands still (freezes, not searches)
##   react    what the foes show in the half second after a Rivet action (gauge_react.gd)

const React = preload("res://dev/n39_squad/gauge_react.gd")
const Kinds = preload("res://dev/n39_squad/gauge_kinds.gd")
const SCHEMA: String = "gtai.n39-squad-gauge/1"
const SIGHT_M: float = 14.0
const NEAR_M: float = 9.0
const SCREEN_M: float = 19.0
const IDLE_MPS: float = 0.35
const IDLE_STREAK: int = SimClock.TICK_RATE
const SECTORS: int = 8
const LANE_PAD_M: float = 0.15
const RECENT_SHOT: int = 20

var react: React = React.new()
var kinds: Kinds = Kinds.new()
var _last: Dictionary[int, Vector2] = {}
var _streak: Dictionary[int, int] = {}
var _motion: Dictionary[String, int] = {}
var _hp: float = -1.0
var _hp_lost: float = 0.0
var _idle_by: Dictionary[String, int] = {}
var _n: Dictionary[String, int] = {}


func observe(stage: ArenaStage) -> void:
	var arena: CombatArena = stage.arena
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or arena.rivet == null or not arena.rivet.alive():
		return
	_add("ticks")
	_hp_lost += maxf(0.0, _hp - arena.rivet.hp) if _hp > 0.0 else 0.0
	_hp = arena.rivet.hp
	var seen: Array[Fighter] = []
	var living: Array[Fighter] = []
	for h: Fighter in arena.hostiles:
		if not squad.owns(h) or not h.alive() or not squad.minds.has(h.id):
			continue
		living.append(h)
		var vel: Vector2 = (h.pos - _last.get(h.id, h.pos)) / SimClock.TICK_DT
		_last[h.id] = h.pos
		if _in_sight(h, arena):
			seen.append(h)
			_tally_idle(h, squad.minds[h.id], arena, squad, vel)
		else:
			_streak[h.id] = 0
			_add("blind_ticks")
			_add("blind_idle_ticks", int(vel.length() < IDLE_MPS))
	_tally_arcs(seen, living, arena.rivet.pos)
	_tally_lanes(living, arena, squad)
	react.observe(stage, living, seen)


func _in_sight(h: Fighter, arena: CombatArena) -> bool:
	if h.pos.distance_to(arena.rivet.pos) > SIGHT_M:
		return false
	return arena.guard_map == null or arena.guard_map.clear_line(h.pos, arena.rivet.pos)


static func attacking(h: Fighter, mind: SquadMind, arena: CombatArena, squad: ArenaSquad) -> bool:
	var e: EnemyAgent = mind.agent
	if h.swing_left > 0 or h.tell_left > 0 or h.burst_left > 0:
		return true
	if squad.gaits.close.striking(h.id) or arena.tick - e.shot_tick < RECENT_SHOT:
		return true
	return e.state == EnemyAgent.State.WINDUP or e.state == EnemyAgent.State.FIRE


func _tally_idle(
	h: Fighter, mind: SquadMind, arena: CombatArena, squad: ArenaSquad, vel: Vector2
) -> void:
	if arena.tick < mind.stun_until or arena.tick - h.hurt_tick < EnemyAgent.HURT_TICKS:
		_streak[h.id] = 0
		return
	_add("sight_ticks")
	kinds.add(h.archetype, "sight")
	var key: String = _note_motion(mind)
	if vel.length() >= IDLE_MPS or attacking(h, mind, arena, squad):
		_streak[h.id] = 0
		return
	_add("idle_ticks")
	kinds.add(h.archetype, "idle")
	_idle_by[key] = _idle_by.get(key, 0) + 1
	var run: int = _streak.get(h.id, 0) + 1
	_streak[h.id] = run
	if run == IDLE_STREAK:
		_add("idle_streaks")
		_add("idle_streak_ticks", IDLE_STREAK)
	elif run > IDLE_STREAK:
		_add("idle_streak_ticks")


## What each in-sight foe-tick was doing: who a group layer can steer at all.
func _note_motion(mind: SquadMind) -> String:
	var key: String = "walk"
	if mind.sig != null:
		key = "sig"
	elif mind.walker != null or mind.turret != null or mind.rocket != null or mind.shield != null:
		key = "special"
	elif mind.strafing:
		key = "strafe"
	elif mind.motion != EnemyAgent.State.ENGAGE:
		key = str(EnemyAgent.State.keys()[mind.motion]).to_lower()
	_motion[key] = _motion.get(key, 0) + 1
	return key


## Sectors of the circle around Rivet that hold a foe within NEAR_M; a surround is a group whose
## widest empty gap is under half the circle. Round 2 adds the same test at two wider ranges:
## `wide` inside SIGHT_M with a clear line (where the pistols stand off), `screen` inside
## SCREEN_M (what the player has on screen: a cop 15 m behind him is behind him).
func _tally_arcs(seen: Array[Fighter], living: Array[Fighter], rivet: Vector2) -> void:
	var angles: Array[float] = []
	var used: Dictionary[int, bool] = {}
	for h: Fighter in seen:
		var to: Vector2 = h.pos - rivet
		if to.length() <= NEAR_M:
			var a: float = fposmod(to.angle(), TAU)
			angles.append(a)
			used[int(a / (TAU / SECTORS)) % SECTORS] = true
	_ring("wide", seen, rivet, SIGHT_M)
	_ring("screen", living, rivet, SCREEN_M)
	if angles.size() < 3:
		return
	_add("group_ticks")
	_add("arcs", used.size())
	_add("arcs_possible", mini(angles.size(), SECTORS))
	_add("surround_ticks", int(_widest(angles) < PI))


func _ring(key: String, foes: Array[Fighter], rivet: Vector2, within: float) -> void:
	var angles: Array[float] = []
	for h: Fighter in foes:
		if h.pos.distance_to(rivet) <= within:
			angles.append(fposmod((h.pos - rivet).angle(), TAU))
	if angles.size() >= 3:
		_add(key + "_ticks")
		_add(key + "_surround_ticks", int(_widest(angles) < PI))


static func _widest(angles: Array[float]) -> float:
	angles.sort()
	var widest: float = TAU - angles[-1] + angles[0]
	for i: int in range(1, angles.size()):
		widest = maxf(widest, angles[i] - angles[i - 1])
	return widest


func _tally_lanes(living: Array[Fighter], arena: CombatArena, squad: ArenaSquad) -> void:
	for h: Fighter in living:
		var e: EnemyAgent = squad.minds[h.id].agent
		if e.melee() or not e.token or not e.has_shot_at(arena.rivet.pos):
			continue
		var blocked: bool = mate_in_lane(h, arena.rivet.pos, living)
		_add("shooter_ticks")
		kinds.add(h.archetype, "armed")
		_add("lane_blocked_ticks", int(blocked))
		if e.shot_tick == arena.tick:
			_add("rounds")
			kinds.add(h.archetype, "rounds")
			kinds.add(h.archetype, "through", int(blocked))
			_add("rounds_through_mate", int(blocked))


## True when another living member's body lies on the segment from `h` to `target`.
static func mate_in_lane(h: Fighter, target: Vector2, living: Array[Fighter]) -> bool:
	var to: Vector2 = target - h.pos
	var dist: float = to.length()
	if dist < 0.6:
		return false
	var dir: Vector2 = to / dist
	for o: Fighter in living:
		if o == h or o.archetype == SquadLanes.SCREEN:  # the shield robot is cover by design
			continue
		var along: float = (o.pos - h.pos).dot(dir)
		if along < 0.3 or along > dist - 0.3:
			continue
		if absf((o.pos - h.pos).cross(dir)) < o.radius_m + LANE_PAD_M:
			return true
	return false


func to_dict() -> Dictionary:
	var out: Dictionary = {"schema": SCHEMA, "counts": _n.duplicate()}
	out["idle_share"] = _share("idle_ticks", "sight_ticks")
	out["idle_streak_share"] = _share("idle_streak_ticks", "sight_ticks")
	out["blind_idle_share"] = _share("blind_idle_ticks", "blind_ticks")
	out["arcs_mean"] = _share("arcs", "group_ticks")
	out["arcs_share"] = _share("arcs", "arcs_possible")
	out["surround_share"] = _share("surround_ticks", "group_ticks")
	out["wide_surround_share"] = _share("wide_surround_ticks", "wide_ticks")
	out["screen_surround_share"] = _share("screen_surround_ticks", "screen_ticks")
	out["lane_blocked_share"] = _share("lane_blocked_ticks", "shooter_ticks")
	out["rounds_through_mate_share"] = _share("rounds_through_mate", "rounds")
	out["rivet_hp_lost"] = snappedf(_hp_lost, 0.1)
	out["motion"] = _motion.duplicate()
	out["idle_by_motion"] = _idle_by.duplicate()
	out["kinds"] = kinds.to_dict()
	out["react"] = react.to_dict()
	return out


func _add(key: String, n: int = 1) -> void:
	_n[key] = _n.get(key, 0) + n


func _share(part: String, whole: String) -> float:
	var of: int = _n.get(whole, 0)
	var n: int = _n.get(part, 0)
	return snappedf(float(n) / of, 0.001) if of > 0 else 0.0
