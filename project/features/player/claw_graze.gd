class_name ClawGraze
extends RefCounted
## A cut that missed at damage reach can brush a body with the painted pincer.
## Keep graze recipients apart from hits: a body walking closer can still take the blow.

signal grazed(victim: Fighter, direction: Vector2)

const DRAWN_REACH_M: float = 2.25
const SLOT: StringName = &"claw_graze"

var _source: MeleeSweep
var _swing: int
var _seen: Dictionary[int, bool] = {}


static func enabled() -> bool:
	return not (LaunchArgs.has("--claw-graze") and LaunchArgs.value("--claw-graze") == "off")


static func of(arena: CombatArena) -> ClawGraze:
	if not arena.has_meta(SLOT):
		arena.set_meta(SLOT, ClawGraze.new())
	var graze: ClawGraze = arena.get_meta(SLOT)
	return graze


## Exposure protects HP. A living body's painted edge can still brush the pincer.
func cut(
	arena: CombatArena, sweep: MeleeSweep, facing: Vector2, span: Vector2, reach: float
) -> void:
	if _source != sweep or _swing != sweep.swing:
		_seen.clear()
		_source = sweep
		_swing = sweep.swing
	var at: Vector2 = arena.rivet.pos
	for f: Fighter in arena.hostiles:
		if not f.alive() or sweep.struck.has(f.id) or _seen.has(f.id):
			continue
		if at.distance_to(f.pos) <= reach + f.radius_m:
			continue
		if MeleeSweep.crosses(f, at, facing, span, DRAWN_REACH_M):
			_seen[f.id] = true
			grazed.emit(f, at.direction_to(f.pos))
