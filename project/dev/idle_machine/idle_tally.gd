class_name StandTally
extends RefCounted
## n45 idle-machine (dev): foes who stand within NEAR_M of Rivet and do nothing. Read off the sim
## after each tick. A stand is broken by a step, a tell, a swing, a round, a hurt or a stun; one
## of STAND_TICKS or more is a row, with how many of its ticks had which reason:
##   recovers  its last attack's cooldown runs    waits  in range with a line, not its attack turn
##   hides     at its cover spot                  held   in range with a line, its turn, no attack
##   far       sees him, out of range             blind  no line to him
## `turned`: ticks in which its body turned as well. `bare`: the longest stretch of held, far and
## blind without a turn of the body: nothing excuses it. `wait`: the longest wait for its turn.

const NEAR_M: float = 12.0
const STAND_TICKS: int = 3 * SimClock.TICK_RATE
const STILL_M: float = 0.15
const TURN_RAD: float = 0.01
const COVER_AT_M: float = 0.75
const BARE: Array[String] = ["held", "far", "blind"]


class Stand:
	var from: Vector2
	var since: int
	var facing: Vector2
	var hp: float
	var bare: int = 0
	var wait: int = 0
	var row: Dictionary = {}


var rows: Array[Dictionary] = []
## Ticks each kind was alive, unstunned and near.
var near: Dictionary[String, int] = {}
## The tick from which only --rivet-floor keeps Rivet up: a player's fight is over. -1 = never.
var fell: int = -1
## `near` as it was then.
var near_fell: Dictionary[String, int] = {}
var _stands: Dictionary[int, Stand] = {}


func see(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if fell < 0 and arena.rivet.hp <= maxf(arena.rivet.hp_floor, 0.0):
		fell = arena.tick
		near_fell = near.duplicate()
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = squad.minds.get(h.id) if h.alive() and squad.owns(h) else null
		if mind == null or h.pos.distance_to(arena.rivet.pos) > NEAR_M or _stunned(mind, h, arena):
			_drop(h.id)
			continue
		var kind: String = String(h.archetype)
		var had: int = near.get(kind, 0)
		near[kind] = had + 1
		var s: Stand = _stands.get(h.id)
		if s == null or _acts(mind, h, arena.tick) or h.hp < s.hp or _walked(h, s):
			_drop(h.id)
			_stands[h.id] = _fresh(h, arena.tick)
			continue
		_note(s, mind, h, arena)


func close() -> void:
	for id: int in _stands.keys():
		_drop(id)


static func _stunned(mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	var fx: FighterFx = arena.areas.effect(h) if arena.areas != null else null
	return not FoeFallen.may_act(mind, arena.tick) or (fx != null and fx.holds())


static func _acts(mind: SquadMind, h: Fighter, tick: int) -> bool:
	if h.tell_left > 0 or h.swing_left > 0 or h.burst_left > 0 or mind.agent.shot_tick == tick:
		return true
	if mind.turret != null and mind.turret.phase in [FoeTurret.Phase.TELL, FoeTurret.Phase.SWEEP]:
		return true
	if mind.shield != null and mind.shield.lunge_left > 0:
		return true
	return mind.agent.state == EnemyAgent.State.WINDUP


static func _walked(h: Fighter, s: Stand) -> bool:
	return h.pos.distance_to(s.from) > STILL_M


static func _fresh(h: Fighter, tick: int) -> Stand:
	var s: Stand = Stand.new()
	s.from = h.pos
	s.since = tick
	s.facing = h.facing
	s.hp = h.hp
	return s


func _note(s: Stand, mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var why: String = _why(mind, h, arena)
	var turned: bool = absf(s.facing.angle_to(h.facing)) > TURN_RAD
	s.facing = h.facing
	_add(s, why)
	if turned:
		_add(s, "turned")
	s.bare = s.bare + 1 if why in BARE and not turned else 0
	s.wait = s.wait + 1 if why == "waits" else 0
	_most(s, "bare", s.bare)
	_most(s, "wait", s.wait)
	s.row["ticks"] = arena.tick - s.since
	if arena.tick - s.since == STAND_TICKS:
		s.row.merge(_scene(s, mind, h, arena))


static func _add(s: Stand, key: String) -> void:
	var had: int = s.row.get(key, 0)
	s.row[key] = had + 1


static func _most(s: Stand, key: String, now: int) -> void:
	var had: int = s.row.get(key, 0)
	s.row[key] = maxi(had, now)


static func _why(mind: SquadMind, h: Fighter, arena: CombatArena) -> String:
	var e: EnemyAgent = mind.agent
	if h.cooldown > 0 or e.cooldown > 0 or e.state == EnemyAgent.State.RECOVER:
		return "recovers"
	if mind.motion == EnemyAgent.State.COVER and e.pos.distance_to(e.goal) <= COVER_AT_M:
		return "hides"
	if not e.sees:
		return "blind"
	if not e.has_shot_at(arena.rivet.pos):
		return "far"
	return "waits" if not e.token or _uncalled(e, arena.squad_ai.pit.conductor) else "held"


## It has a token, but the squad's phrase has not come to the blows yet.
static func _uncalled(e: EnemyAgent, phrase: SquadConductor) -> bool:
	if phrase == null or not SquadConductor.commits(e):
		return false
	return phrase.phase != SquadConductor.Phase.COMMIT


## Where it stood when the stand had lasted STAND_TICKS.
static func _scene(s: Stand, mind: SquadMind, h: Fighter, arena: CombatArena) -> Dictionary:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = arena.squad_ai.pit
	var free: Vector2 = arena.walls.push_out(h.pos, h.radius_m)
	return {
		"kind": String(h.archetype),
		"id": h.id,
		"tick": s.since,
		"at": str(h.pos.snappedf(0.01)),
		"rivet": str(arena.rivet.pos.snappedf(0.01)),
		"gap_m": snappedf(h.pos.distance_to(arena.rivet.pos), 0.1),
		"in_wall_m": snappedf(free.distance_to(h.pos), 0.01),
		"in_street": pit.bounds.has_point(h.pos),
		"motion": EnemyAgent.State.keys()[mind.motion],
		"goal": str(e.goal.snappedf(0.1)),
		"allies": pit.agents.size(),
	}


func _drop(id: int) -> void:
	var s: Stand = _stands.get(id)
	if s != null and s.row.has("kind"):
		rows.append(s.row)
	@warning_ignore("return_value_discarded")
	_stands.erase(id)
