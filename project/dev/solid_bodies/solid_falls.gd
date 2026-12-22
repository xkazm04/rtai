extends RefCounted
## n44 solid: the men a sprint or a dash of Rivet's floors, and how long they are out of the fight.

var _arena: CombatArena
var _down: Dictionary[int, bool] = {}
var _sprint: int = 0
var _dash: int = 0
var _down_ticks: int = 0
var _any_ticks: int = 0
var _man_ticks: int = 0
var _sprint_ticks: int = 0
var _ticks: int = 0


func watch(arena: CombatArena) -> void:
	_arena = arena


func observe() -> void:
	var living: int = 0
	var down: int = 0
	var read: RivetRead = RivetRead.of(_arena)
	var sprinting: bool = read != null and read.sprinting
	for h: Fighter in _arena.hostiles:
		if not h.alive() or h.brain_owned:
			continue
		living += 1
		if _arena.solid != null and _arena.solid.fallen.has(h.id):
			_down[h.id] = true
			_sprint += int(sprinting)
			_dash += int(not sprinting)
		var fx: FighterFx = _arena.areas.effect(h) if _arena.areas != null else null
		if fx == null or fx.down_ticks == 0:
			@warning_ignore("return_value_discarded")
			_down.erase(h.id)
		down += int(_down.has(h.id))
	if living == 0:
		return
	_ticks += 1
	_sprint_ticks += int(sprinting)
	_man_ticks += living
	_down_ticks += down
	_any_ticks += int(down > 0)


func to_dict() -> Dictionary:
	var minutes: float = maxf(1.0, _ticks) * SimClock.TICK_DT / 60.0
	return {
		"fight_min": snappedf(minutes, 0.01),
		"floored_sprint": _sprint,
		"floored_other": _dash,
		"man_down": snappedf(_down_ticks / maxf(1.0, _man_ticks), 0.0001),
		"any_down": snappedf(_any_ticks / maxf(1.0, _ticks), 0.0001),
		"sprinting": snappedf(_sprint_ticks / maxf(1.0, _ticks), 0.0001),
	}
