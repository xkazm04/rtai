class_name KindStalk
extends RefCounted
## n33 foes (--stalk): feeds a StalkPilot the nearest living rocket trooper each tick and says when
## the stalk window (--stalk-s seconds from the first trooper seen) is over. The bot plays normally
## until a trooper exists, so both arms reach the same first trooper wave.

const TROOPER: StringName = &"rocket_trooper"
const HZ: int = 60

var window_ticks: int = 0
var _start: int = -1


func _init(seconds: float) -> void:
	window_ticks = roundi(seconds * HZ)


## Sets the pilot's target and returns true once the window has run out.
func feed(pilot: StalkPilot, arena: CombatArena, tick: int) -> bool:
	var best: Vector2 = Vector2.INF
	var near: float = INF
	for h: Fighter in arena.hostiles:
		var d: float = h.pos.distance_to(arena.rivet.pos)
		if h.alive() and h.archetype == TROOPER and d < near:
			near = d
			best = h.pos
	pilot.target = best
	if _start < 0 and best.is_finite():
		_start = tick
	return _start >= 0 and tick - _start >= window_ticks
