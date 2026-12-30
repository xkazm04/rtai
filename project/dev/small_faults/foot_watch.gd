class_name FootWatch
extends RefCounted
## What a player would call broken in a street foe, counted tick by tick from outside: he walks on
## the spot, he stands about, he attacks while he is drawn lying down. Nothing is changed.

## Drawn walking from this pace up, yet gets less than GAIN of the way he wants.
const PACE_MPS: float = 0.6
const GAIN: float = 0.25
const SPOT_TICKS: int = 45
const IDLE_TICKS: int = 600
const IDLE_M: float = 0.6
## The drawn fall of whoever lives through a slam (StreetKnockdown: 0.92 of 2.2 s).
const FLAT_TICKS: int = 121


class Man:
	var who: String
	var pos: Vector2
	var spot: int = 0
	var anchor: Vector2
	var since: int = 0
	var flat_until: int = -1
	var told: bool = false


var shots: int = 0
var shots_flat: int = 0
var thrown: int = 0
## Ticks of all gunmen who are up and see Rivet: rounds are compared by this, not by the clock.
var gun_ticks: int = 0
var spots: Array[String] = []
var spot_ticks: int = 0
var idles: Array[String] = []
var _arena: CombatArena
var _men: Dictionary[int, Man] = {}


func _init(arena: CombatArena) -> void:
	_arena = arena
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_wounded)


func _wounded(h: Fighter, weapon: StringName) -> void:
	var mind: SquadMind = _arena.squad_ai.minds.get(h.id)
	if mind == null or not _men.has(h.id) or mind.agent.arch.body != &"human":
		return
	var thrown_now: bool = weapon in FoeFallen.THROWS
	thrown += int(thrown_now)
	_men[h.id].flat_until = _arena.tick + FLAT_TICKS if thrown_now else -1


func step() -> void:
	for h: Fighter in _arena.hostiles:
		var mind: SquadMind = _arena.squad_ai.minds.get(h.id)
		if h.brain_owned:
			continue
		if not h.alive() or mind == null:
			if _men.has(h.id):
				_end_spot(_men[h.id])
			@warning_ignore("return_value_discarded")
			_men.erase(h.id)
			continue
		if not _men.has(h.id):
			_men[h.id] = Man.new()
			_men[h.id].who = "%s %d" % [h.archetype, h.id]
			_men[h.id].pos = h.pos
			_men[h.id].since = _arena.tick
			_men[h.id].anchor = h.pos
		_look(h, mind, _men[h.id])


func _look(h: Fighter, mind: SquadMind, m: Man) -> void:
	var e: EnemyAgent = mind.agent
	gun_ticks += int(not e.melee() and e.sees and _arena.tick >= m.flat_until)
	if e.shot_tick == _arena.tick:
		shots += 1
		shots_flat += int(_arena.tick < m.flat_until)
	var stride: float = e.vel.length() * SimClock.TICK_DT
	var moved: float = h.pos.distance_to(m.pos)
	m.pos = h.pos
	var fx: FighterFx = _arena.areas.effect(h) if _arena.areas != null else null
	var held: bool = _arena.tick < mind.stun_until or (fx != null and fx.holds())
	var free: bool = not held and h.swing_left == 0 and h.tell_left == 0
	if free and e.vel.length() > PACE_MPS and moved < stride * GAIN:
		m.spot += 1
		spot_ticks += int(m.spot > SPOT_TICKS)
	else:
		_end_spot(m)
	if h.pos.distance_to(m.anchor) > IDLE_M or e.shot_tick == _arena.tick:
		m.anchor = h.pos
		m.since = _arena.tick
		m.told = false
	elif _arena.tick - m.since > IDLE_TICKS and not m.told and e.arch.speed_mps > 0.0:
		m.told = true
		var away: float = h.pos.distance_to(_arena.rivet.pos)
		var doing: String = EnemyAgent.State.keys()[mind.motion]
		doing = "HELD" if held else doing
		var seen: Array = [doing, e.sees, e.token, h.cooldown, e.vel, mind.destination()]
		var why: String = "%s sees %s turn %s cooldown %d vel %s goal %s" % seen
		var told: Array = [h.archetype, h.id, h.pos, m.since, away, why]
		idles.append("%s %d %s from tick %d, %.0f m off: %s" % told)


## The fight is over: who still walks on the spot counts too.
func finish() -> void:
	for m: Man in _men.values():
		_end_spot(m)


func _end_spot(m: Man) -> void:
	if m.spot >= SPOT_TICKS:
		var from: int = _arena.tick - m.spot
		spots.append("%s at %s, tick %d for %d" % [m.who, m.pos, from, m.spot])
	m.spot = 0
