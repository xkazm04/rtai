class_name SquadStandoff
extends RefCounted
## n43 hunters: the end of a stand-off. The last cop of a wave took a car and fired over it at a
## Rivet who kept his distance; nobody hit anybody for a minute. After WAIT_TICKS in which nobody
## on either side was hurt, with Rivet in sight and his guard down, the gunmen leave their cover
## and walk in to NEAR_M, where their own brain takes over (held there, a cop with no clear shot
## stood on one spot for 36 s); the first hit ends it. It moves them only: the tokens are
## EnemySquad's.

const WAIT_TICKS: int = 8 * SimClock.TICK_RATE
const NEAR_M: float = 5.0

var calls: int = 0
var _since: int = -1
var _on: bool = false


func note(arena: CombatArena, pit: EnemyPit, blind: int) -> void:
	var last: int = arena.rivet.hurt_tick
	for h: Fighter in arena.hostiles:
		last = maxi(last, h.hurt_tick)
	var guarded: bool = arena.guard != null and arena.guard.up()
	if _since < 0 or blind > 0 or guarded or pit.agents.is_empty() or last >= _since:
		_since = pit.tick
	var was: bool = _on
	_on = pit.tick - _since > WAIT_TICKS
	calls += int(_on and not was)


## The walk in of `mind`'s gunman (INF: no stand-off, or a man of another kind).
func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	if not _on or e.melee() or e.arch.speed_mps <= 0.0:
		return Vector2.INF
	if e.sees and e.pos.distance_to(pit.rivet_pos) <= NEAR_M:
		return Vector2.INF
	mind.motion = EnemyAgent.State.ENGAGE
	e.state = EnemyAgent.State.ENGAGE
	return mind.walk_to(pit.rivet_pos, map)
