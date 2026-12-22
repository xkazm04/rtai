class_name SquadHabits
extends RefCounted
## n43 hunters: how this player fights, as the squad saw it. Four habits, each a running share of
## the last few seconds (FADE_TICKS): nothing older counts, so a player who changes is read anew.
##   turtle  he stands behind the raised guard
##   camp    he keeps to one place (inside HOME_M of it), or is still there when they look again:
##           the time he sat out of sight behind his box counts, once they find him at it
##   rush    he runs straight at them, and what he does at arm's length for CHARGE_TICKS after.
##           A man who walked up to him says nothing: that is the squad's doing, not his
##   kite    he keeps his distance and keeps moving
## Only what a member saw is counted: what he does unseen is not known.

const TURTLE: StringName = &"turtle"
const CAMP: StringName = &"camp"
const RUSH: StringName = &"rush"
const KITE: StringName = &"kite"
const NONE: StringName = &""
const ALL: Array[StringName] = [TURTLE, CAMP, RUSH, KITE]

const FADE_TICKS: float = 5.0 * SimClock.TICK_RATE
const NEAR_M: float = 18.0
## His place is the slow middle of where they saw him (HOME_TICKS), and this wide.
const HOME_M: float = 4.0
const HOME_TICKS: float = 8.0 * SimClock.TICK_RATE
## A run at a man is a charge once it leaves this circle: a camper's lunge is not.
const LUNGE_M: float = 2.0
## Out of sight for longer than this, then found within HOME_M of where he went: he sat there.
const AWAY_TICKS: int = 30
const AWAY_MOST: int = 240
const RUSH_M: float = 3.2
const CHARGE_TICKS: int = 90
const KITE_M: float = 5.0
const MOVES_MPS: float = 2.0
const CLOSING_MPS: float = 3.5
## This much of his pace goes straight at the man: circling past one is no charge.
const STRAIGHT: float = 0.88
## A habit is named over ENTER and dropped under LEAVE; a rival has to beat it by LEAD.
const ENTER: float = 0.45
const LEAVE: float = 0.3
const LEAD: float = 0.12

var share: Dictionary[StringName, float] = {TURTLE: 0.0, CAMP: 0.0, RUSH: 0.0, KITE: 0.0}
## The habit the squad acts on (NONE: he shows no single one), and since which tick.
var now: StringName = NONE
var since: int = -1
var _home: Vector2 = Vector2.INF
var _charged: int = -100000
var _seen_at: Vector2 = Vector2.INF
var _away: int = 0


## A tick on which nobody sees him.
func missed() -> void:
	_away += 1


## Once per tick on which the squad sees him. True when the named habit changed.
func note(arena: CombatArena, pit: EnemyPit) -> bool:
	var nearest: EnemyAgent = null
	for e: EnemyAgent in pit.agents:
		if e.alive() and (nearest == null or _dist(e, pit) < _dist(nearest, pit)):
			nearest = e
	if nearest == null:  # the wave is over: the next one meets him somewhere else
		_home = Vector2.INF
		_seen_at = Vector2.INF
		_away = 0
		return false
	var at: Vector2 = pit.rivet_pos
	if _away > AWAY_TICKS and _seen_at.is_finite() and at.distance_to(_seen_at) < HOME_M:
		_weigh(CAMP, mini(_away, AWAY_MOST))
	_away = 0
	_seen_at = at
	_home = at if not _home.is_finite() else _home + (at - _home) / HOME_TICKS
	if _dist(nearest, pit) <= NEAR_M:
		_weigh(_doing(arena, pit, nearest), 1)
	return _name(pit.tick)


func _weigh(what: StringName, ticks: int) -> void:
	var k: float = 1.0 - pow(1.0 - 1.0 / FADE_TICKS, ticks)
	for id: StringName in ALL:
		share[id] += (float(id == what) - share[id]) * k


## What he does this tick (NONE: nothing that says anything).
func _doing(arena: CombatArena, pit: EnemyPit, nearest: EnemyAgent) -> StringName:
	if arena.guard != null and arena.guard.up():
		return TURTLE
	var pace: float = pit.rivet_vel.length()
	var d: float = _dist(nearest, pit)
	var out_m: float = pit.rivet_pos.distance_to(_home)
	var closing: float = pit.rivet_vel.dot(pit.rivet_pos.direction_to(nearest.pos))
	if closing >= maxf(CLOSING_MPS, pace * STRAIGHT) and out_m > LUNGE_M:
		_charged = pit.tick
	if pit.tick == _charged:
		return RUSH
	if d >= KITE_M and pace >= MOVES_MPS and closing < 1.0:
		return KITE
	if out_m < HOME_M:
		return CAMP
	return RUSH if d <= RUSH_M and pit.tick - _charged <= CHARGE_TICKS else NONE


func _name(tick: int) -> bool:
	var best: StringName = NONE
	for id: StringName in ALL:
		if share[id] >= ENTER and (best == NONE or share[id] > share[best]):
			best = id
	var next: StringName = now
	if now != NONE and share[now] < LEAVE:
		next = NONE
	if best != NONE and (next == NONE or share[best] > share[next] + LEAD):
		next = best
	if next == now:
		return false
	now = next
	since = tick
	return true


static func _dist(e: EnemyAgent, pit: EnemyPit) -> float:
	return e.pos.distance_to(pit.rivet_pos)
