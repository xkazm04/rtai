class_name ClawGraze
extends RefCounted
## A cut that missed at damage reach can brush a body with the painted pincer.
## Keep graze recipients apart from hits: a body walking closer can still take the blow.

signal grazed(victim: Fighter, direction: Vector2)

const DRAWN_REACH_M: float = 2.0
const SLOT: StringName = &"claw_graze"

var _source: MeleeSweep
var _swing: int
var _seen: Dictionary[int, bool] = {}


static func enabled() -> bool:
	return LaunchArgs.has("--claw-graze") and LaunchArgs.value("--claw-graze") != "off"


static func of(arena: CombatArena) -> ClawGraze:
	if not arena.has_meta(SLOT):
		arena.set_meta(SLOT, ClawGraze.new())
	var graze: ClawGraze = arena.get_meta(SLOT)
	return graze


## The caller already rejected this target at hit reach using this same padded sector.
func brush(sweep: MeleeSweep, f: Fighter, at: Vector2, facing: Vector2, span: Vector2) -> void:
	if not MeleeSweep.crosses(f, at, facing, span, DRAWN_REACH_M):
		return
	if _source != sweep or _swing != sweep.swing:
		_seen.clear()
		_source = sweep
		_swing = sweep.swing
	if _seen.has(f.id):
		return
	_seen[f.id] = true
	grazed.emit(f, at.direction_to(f.pos))
