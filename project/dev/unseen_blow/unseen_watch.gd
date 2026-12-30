class_name UnseenWatch
extends RefCounted
## n45 unseen-blow (dev): each time Rivet loses health, who did it and could a player see it coming.
## Kept from outside, tick by tick: what every foe does (TellState) and how much of him is to be
## seen (UnseenSight). A blow is unseen when, for most of the LOOK ticks before it lands, its man
## was out of the picture or more than half hidden, or when no wind-up was drawn before his blow
## or the first round of his burst, or that wind-up itself was hidden.

## 0.4 s, and the half second in which others may strike too.
const LOOK: int = UnseenMan.LOOK
const CROWD: int = 30
## Rounds of one foe this close belong to one burst.
const BURST: int = 16


class Hurt:
	var weapon: StringName
	var amount: float
	var id: int = -1
	var from: int = -1  # the tick the round left him (-1: a blow)


var hurts: int = 0
var lost: float = 0.0
var blows: int = 0
var by_reason: Dictionary[String, int] = {}
var by_kind: Dictionary[String, int] = {}
var others: int = 0
## Every burst of the three street guns, hit or miss, and how many came with no arm raised before.
var bursts: int = 0
var bare: int = 0
var lines: Array[String] = []
## Hurts by a riot officer's baton, and those whose raised arm was hidden for most of the look.
var batons: int = 0
var arm_hidden: int = 0
var _arena: CombatArena
var _men: Dictionary[int, UnseenMan] = {}
var _born: Dictionary[Shot, int] = {}
var _new: Array[Hurt] = []


func _init(arena: CombatArena) -> void:
	_arena = arena
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_on_damaged)


func step() -> void:
	for h: Fighter in _arena.hostiles:
		if h.alive() and not h.brain_owned and _arena.squad_ai.minds.has(h.id):
			_note(h)
	for hurt: Hurt in _new:
		_judge(hurt)
	_new.clear()
	var live: Dictionary[Shot, int] = {}
	for s: Shot in _arena.shots:
		if not s.from_rivet:
			live[s] = _born.get(s, _arena.tick)
	_born = live


func _note(h: Fighter) -> void:
	var m: UnseenMan = _men.get(h.id)
	if m == null:
		m = UnseenMan.new()
		m.kind = h.archetype
		_men[h.id] = m
	var state: TellState = TellState.of_foe(h, _arena)
	var now: UnseenMan.Moment = UnseenMan.Moment.new()
	now.tick = _arena.tick
	now.tells = state.doing == TellState.Doing.TELL
	now.strikes = state.doing == TellState.Doing.BLOW
	now.seen = UnseenSight.look(h, _arena)
	m.past.append(now)
	if m.past.size() > UnseenMan.KEEP:
		m.past.pop_front()
	var e: EnemyAgent = _arena.squad_ai.minds[h.id].agent
	var fired: bool = e.shot_tick == _arena.tick
	if fired or (m.was_left > 0 and m.was_left <= 2 and not now.tells):
		var fresh: bool = m.struck.is_empty() or _arena.tick - m.struck[-1] > BURST
		blows += int(fresh)
		if fresh and fired and h.swing_left == 0 and h.archetype in RangedTell.STREET:
			bursts += 1
			bare += int(m.tell(_arena.tick) == "no wind-up")
		if m.struck.is_empty() or m.struck[-1] != _arena.tick:
			m.struck.append(_arena.tick)
	m.was_left = state.left if now.tells else 0


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, at: Vector2, _k: float
) -> void:
	if victim != _arena.rivet:
		return
	var hurt: Hurt = Hurt.new()
	hurt.weapon = weapon
	hurt.amount = amount
	var round_in: Shot = _round(weapon, at)
	if round_in != null:
		hurt.id = round_in.shooter_id
		hurt.from = _born.get(round_in, _arena.tick)
	else:
		hurt.id = _striker(weapon)
	_new.append(hurt)


## The hostile round that lands now: a bullet is still in the list, a shell has just left it.
func _round(weapon: StringName, at: Vector2) -> Shot:
	var best: Shot = null
	for s: Shot in _arena.shots:
		if s.from_rivet or s.weapon != weapon or EnemyRounds.splash_m(weapon) > 0.0:
			continue
		if best == null or s.pos.distance_to(at) < best.pos.distance_to(at):
			best = s
	if best != null and best.pos.distance_to(at) < best.vel.length() * SimClock.TICK_DT + 0.7:
		return best
	for s: Shot in _born:
		if s.weapon == weapon and not _arena.shots.has(s):
			return s
	return null


## The nearest foe whose arm this weapon is and who has just struck.
func _striker(weapon: StringName) -> int:
	var best: Fighter = null
	for h: Fighter in _arena.hostiles:
		var mind: SquadMind = _arena.squad_ai.minds.get(h.id)
		if not h.alive() or mind == null:
			continue
		var a: EnemyRoster.Archetype = mind.agent.arch
		if a.weapon.id != weapon and (a.alt_weapon == null or a.alt_weapon.id != weapon):
			continue
		if not _busy(h, mind) and best != null:
			continue
		if best == null or _off(h) < _off(best) or not _busy(best, _arena.squad_ai.minds[best.id]):
			best = h
	return best.id if best != null else -1


func _off(h: Fighter) -> float:
	return h.pos.distance_to(_arena.rivet.pos)


func _busy(h: Fighter, mind: SquadMind) -> bool:
	var m: UnseenMan = _men.get(h.id)
	var brain: NewFoeBrain = NewFoes.brain_of(mind)
	return (m != null and m.was_left > 0) or (brain != null and brain.attacking())


func _judge(hurt: Hurt) -> void:
	hurts += 1
	lost += hurt.amount
	var m: UnseenMan = _men.get(hurt.id)
	var kind: String = String(m.kind) if m != null else "no foe (%s)" % hurt.weapon
	var why: String = _why(hurt, m) if m != null else "no foe"
	var crowd: int = 0
	for id: int in _men:
		if id != hurt.id and not _men[id].struck.is_empty():
			crowd += int(_arena.tick - _men[id].struck[-1] <= CROWD)
	others += crowd
	if m != null and m.kind == &"riot_cop":
		batons += 1
		arm_hidden += int(m.arm_hidden(_arena.tick))
	_count(by_reason, why)
	_count(by_kind, "%s: %s" % [kind, why])
	if why == "seen":
		return
	var told: Array = [_arena.tick, kind, hurt.id, hurt.weapon, hurt.amount, why, crowd]
	var line: String = "tick %d %s #%d %s -%.1f hp: %s, %d others struck" % told
	lines.append(
		line + _where(hurt.id) + (m.before(_first(hurt, m), _arena.tick) if m != null else "")
	)


func _why(hurt: Hurt, m: UnseenMan) -> String:
	var worst: Dictionary[String, int] = {}
	var looks: int = 0
	for past: UnseenMan.Moment in m.past:
		if past.tick > _arena.tick - LOOK:
			looks += 1
			if past.seen.open() <= 0.5:
				_count(worst, _part(past.seen))
	var hid: int = 0
	var most: String = ""
	for part: String in worst:
		hid += worst[part]
		most = part if most == "" or worst[part] > worst[most] else most
	if hid * 2 > looks:
		return most
	return m.tell(_first(hurt, m))


static func _part(s: UnseenSight.Seen) -> String:
	if s.inside <= 0.5:
		return "out of the picture"
	if s.rivet >= s.mates:
		return "behind Rivet"
	return "behind a %s" % s.by


## The tick his blow, or the first round of this burst, was let go. A leap, a hook or a neck that
## shot out is under way for a while before it lands: back to where that began.
func _first(hurt: Hurt, m: UnseenMan) -> int:
	var at: int = hurt.from if hurt.from >= 0 else _arena.tick
	if hurt.from < 0:
		var i: int = m.past.size() - 1
		while i > 0 and (m.past[i].strikes or m.past[i].tick >= _arena.tick - 1):
			i -= 1
		return mini(at, m.past[i].tick + 1) if i >= 0 else at
	for i: int in range(m.struck.size() - 1, -1, -1):
		if m.struck[i] <= at and at - m.struck[i] <= BURST:
			at = m.struck[i]
	return at


func _where(id: int) -> String:
	for h: Fighter in _arena.hostiles:
		if h.id == id:
			var off: Vector2 = h.pos - _arena.rivet.pos
			return ", he stands %.1f, %.1f from Rivet" % [off.x, off.y]
	return ""


static func _count(into: Dictionary[String, int], key: String) -> void:
	into[key] = into.get(key, 0) + 1
