class_name SquadHabits
extends RefCounted
## n43 hunters: how this player fights, as the squad saw it. Four habits, each a running share of
## the last few seconds (FADE_TICKS): nothing older counts, so a player who changes is read anew.
##   turtle  he stands behind the raised guard
##   camp    he holds one place (inside STAY_M of it), guard down
##   rush    he runs straight at them, and what he does at arm's length for CHARGE_TICKS after.
##           A man who walked up to him says nothing: that is the squad's doing, not his
##   kite    he keeps his distance and keeps moving
## Only ticks on which a member sees him are counted: what he does unseen is not known.

const TURTLE: StringName = &"turtle"
const CAMP: StringName = &"camp"
const RUSH: StringName = &"rush"
const KITE: StringName = &"kite"
const NONE: StringName = &""
const ALL: Array[StringName] = [TURTLE, CAMP, RUSH, KITE]

const FADE_TICKS: float = 5.0 * SimClock.TICK_RATE
const NEAR_M: float = 18.0
const STAY_M: float = 2.2
const STAY_TICKS: int = 90
const RUSH_M: float = 3.2
const CHARGE_TICKS: int = 90
const KITE_M: float = 6.0
const MOVES_MPS: float = 1.2
const CLOSING_MPS: float = 3.5
## This much of his pace goes straight at the man: circling past one is no charge.
const STRAIGHT: float = 0.88
## A habit is named over ENTER and dropped under LEAVE; a rival has to beat it by LEAD.
const ENTER: float = 0.5
const LEAVE: float = 0.3
const LEAD: float = 0.12

var share: Dictionary[StringName, float] = {TURTLE: 0.0, CAMP: 0.0, RUSH: 0.0, KITE: 0.0}
## The habit the squad acts on (NONE: he shows no single one), and since which tick.
var now: StringName = NONE
var since: int = -1
var _anchor: Vector2 = Vector2.INF
var _stayed: int = 0
var _charged: int = -100000


## Once per tick on which the squad sees him. True when the named habit changed.
func note(arena: CombatArena, pit: EnemyPit) -> bool:
	var nearest: EnemyAgent = null
	for e: EnemyAgent in pit.agents:
		if e.alive() and (nearest == null or _dist(e, pit) < _dist(nearest, pit)):
			nearest = e
	if nearest == null or _dist(nearest, pit) > NEAR_M:
		return false
	var doing: StringName = _doing(arena, pit, nearest)
	for id: StringName in ALL:
		share[id] += (float(id == doing) - share[id]) / FADE_TICKS
	return _name(pit.tick)


## What he does this tick (NONE: nothing that says anything).
func _doing(arena: CombatArena, pit: EnemyPit, nearest: EnemyAgent) -> StringName:
	var at: Vector2 = pit.rivet_pos
	if not _anchor.is_finite() or at.distance_to(_anchor) > STAY_M:
		_anchor = at
		_stayed = 0
	_stayed += 1
	if arena.guard != null and arena.guard.up():
		return TURTLE
	var d: float = _dist(nearest, pit)
	var closing: float = pit.rivet_vel.dot(at.direction_to(nearest.pos))
	if closing >= maxf(CLOSING_MPS, pit.rivet_vel.length() * STRAIGHT):
		_charged = pit.tick
	if pit.tick == _charged or (d <= RUSH_M and pit.tick - _charged <= CHARGE_TICKS):
		return RUSH
	if _stayed > STAY_TICKS:
		return CAMP
	if d >= KITE_M and pit.rivet_vel.length() >= MOVES_MPS:
		return KITE
	return NONE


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


func reset() -> void:
	for id: StringName in ALL:
		share[id] = 0.0
	now = NONE
	_anchor = Vector2.INF
	_stayed = 0
