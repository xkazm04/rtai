class_name MillWatch
extends RefCounted
## n45 riot-mill: the foes a player has to go and fetch, counted from outside. A case is a foe who
## can walk, is farther off than he can strike or shoot from, and in WINDOW ticks has walked less
## than NEARER_M towards Rivet and has done nothing else. It counts his own steps, so a Rivet who
## runs away makes no case. Also: two foes who stand in one another. Nothing is changed.

const WINDOW: int = 3 * SimClock.TICK_RATE
const NEARER_M: float = 1.0
## Two bodies this deep in one another (share of both radii) for PILE_TICKS are drawn as one heap.
const DEEP: float = 0.6
const PILE_TICKS: int = 30
## Faster than this share of his run he does not walk: Rivet has knocked him back.
const THROWN_K: float = 2.0


class Man:
	var pos: Vector2
	var since: int = 0
	var gain: float = 0.0
	var walked: float = 0.0
	var why: Dictionary[String, int] = {}
	var open: bool = false


var cases: Array[String] = []
var by: Dictionary[String, int] = {}
var case_ticks: int = 0
var foe_ticks: int = 0
var piles: Array[String] = []
var pile_ticks: int = 0
var hurts: int = 0
var lost: float = 0.0
var blows: int = 0
var shots: int = 0
var _arena: CombatArena
var _men: Dictionary[int, Man] = {}
var _pairs: Dictionary[Vector2i, int] = {}
var _hp: float = 0.0


func _init(arena: CombatArena) -> void:
	_arena = arena


## Before the tick: whoever keeps Rivet whole has done it by now.
func before() -> void:
	_hp = _arena.rivet.hp


func step() -> void:
	var hp: float = _arena.rivet.hp
	if hp < _hp:
		hurts += 1
		lost += _hp - hp
	var live: Dictionary[int, bool] = {}
	var up: Array[SquadMind] = []
	for h: Fighter in _arena.hostiles:
		var mind: SquadMind = _arena.squad_ai.minds.get(h.id)
		if h.brain_owned or not h.alive() or mind == null:
			continue
		live[h.id] = true
		foe_ticks += 1
		shots += int(mind.agent.shot_tick == _arena.tick)
		blows += int(h.swing_left > 0 and h.swing_tick == _arena.tick)
		if mind.agent.arch.speed_mps > 0.0:
			up.append(mind)
			_look(h, mind)
	for id: int in _men.keys():
		if not live.has(id):
			@warning_ignore("return_value_discarded")
			_men.erase(id)
	_heaps(up)


func _look(h: Fighter, mind: SquadMind) -> void:
	var e: EnemyAgent = mind.agent
	var m: Man = _men.get(h.id)
	if m == null:
		m = Man.new()
		m.pos = h.pos
		m.since = _arena.tick
		_men[h.id] = m
	var to: Vector2 = _arena.rivet.pos - h.pos
	var moved: Vector2 = h.pos - m.pos
	m.pos = h.pos
	m.gain += moved.dot(to.normalized())
	m.walked += moved.length()
	var acts: bool = e.shot_tick == _arena.tick or h.swing_left > 0 or h.tell_left > 0
	acts = acts or moved.length() > THROWN_K * e.arch.speed_mps * SimClock.TICK_DT
	acts = acts or _arena.tick < maxi(mind.stun_until, mind.fallen_until)
	var brain: NewFoeBrain = NewFoes.brain_of(mind)
	acts = acts or (brain != null and brain.attacking())
	if acts or to.length() <= e.arch.attack_m or m.gain >= NEARER_M:
		_again(m)
		return
	var why: String = _why(h, mind, moved)
	m.why[why] = m.why.get(why, 0) + 1
	if _arena.tick - m.since < WINDOW:
		return
	case_ticks += 1
	if m.open:
		return
	m.open = true
	var most: String = why
	for key: String in m.why:
		most = key if m.why[key] > m.why[most] else most
	var named: String = "%s: %s" % [h.archetype, most]
	by[named] = by.get(named, 0) + 1
	var told: Array = [_arena.tick, named, h.id, h.pos, to.length(), m.walked, m.gain]
	told.append_array([e.vel, mind.destination(), e.sees, up_count()])
	var line: String = "tick %d %s #%d at %s, %.0f m off, walked %.1f m, nearer %.1f m,"
	cases.append((line + " vel %s goal %s sees %s, %d alive") % told)


func up_count() -> int:
	return _arena.squad_ai.pit.agents.size()


func _again(m: Man) -> void:
	m.since = _arena.tick
	m.gain = 0.0
	m.walked = 0.0
	m.why.clear()
	m.open = false


## Who keeps him: an order of the squad, his own rank, the search, a thing in his way, his turn.
func _why(h: Fighter, mind: SquadMind, moved: Vector2) -> String:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = _arena.squad_ai.pit
	var held: bool = moved.length() < 0.25 * e.vel.length() * SimClock.TICK_DT
	if e.vel.length() > 0.6 and held:
		return "way shut"
	if mind.motion == EnemyAgent.State.PANIC:
		return "runs away"
	var orders: RouteOrders = RouteOrders.of(_arena)
	if orders != null and (orders.runners.has(h.id) or orders.posts.has(h.id)):
		return "post or runner"
	var order: String = _order(h.id, pit.tactics)
	if order != "":
		return order
	return _own(h, mind, pit)


static func _order(id: int, t: SquadTactics) -> String:
	if t == null:
		return ""
	var named: Dictionary[String, bool] = {
		"falls back": t.rally.ordered(id),
		"in the push": t.rally.push.has(id),
		"walks in": t.entry.inbound.has(id) or t.entry.beyond.has(id),
		"at a car": t.n40 != null and t.n40.busy(id),
		"searches": t.memory != null and t.memory.lost(),
	}
	for order: String in named:
		if named[order]:
			return order
	return ""


func _own(h: Fighter, mind: SquadMind, pit: EnemyPit) -> String:
	var e: EnemyAgent = mind.agent
	var line: FoeSigWall.Line = null
	if pit.has_meta(FoeSigWall.LINE):
		line = pit.get_meta(FoeSigWall.LINE)
	if mind.sig is FoeSigWall and line != null and line.slots.has(h.id) and not mind.strafing:
		return "in the wall"
	if mind.motion == EnemyAgent.State.COVER:
		return "cover"
	if pit.conductor != null and pit.conductor.holds_back(e) and e.sees:
		return "waits for his turn"
	return "%s%s" % ["to his place" if mind.strafing else "walks", "" if e.sees else ", blind"]


func _doing(mind: SquadMind) -> String:
	var e: EnemyAgent = mind.agent
	var free: String = "down" if _arena.tick < maxi(mind.stun_until, mind.fallen_until) else "up"
	var does: String = EnemyAgent.State.keys()[e.state]
	return "%s #%d (%s, %s, %.1f m/s)" % [e.arch.id, e.id, free, does, e.vel.length()]


func _heaps(up: Array[SquadMind]) -> void:
	var now: Dictionary[Vector2i, int] = {}
	for i: int in up.size():
		var a: EnemyAgent = up[i].agent
		for j: int in range(i + 1, up.size()):
			var b: EnemyAgent = up[j].agent
			if a.pos.distance_to(b.pos) > DEEP * (FoeApart.size(a) + FoeApart.size(b)):
				continue
			var key: Vector2i = Vector2i(a.id, b.id)
			now[key] = _pairs.get(key, 0) + 1
			pile_ticks += int(now[key] > PILE_TICKS)
			if now[key] == PILE_TICKS:
				var told: Array = [_arena.tick, _doing(up[i]), _doing(up[j]), a.pos]
				piles.append("tick %d %s and %s at %s" % told)
	_pairs = now
