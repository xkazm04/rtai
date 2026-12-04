class_name DuelParry
extends RefCounted
## Contract stub (lane bw-stance fills it): which blows Rivet's timed parry takes, and what stance a
## hit of his costs its victim.

## The second tell colour: an attack that cannot be parried, squads and bosses alike (owner,
## 2026-12-04: a new colour AND a different shape, only under --stance).
const UNPARRYABLE: Color = Color("#8a4fd8")


## True while Rivet's parry window is open toward a blow coming from `from` (metres). A boss asks
## this itself, because its hits carry their own rules.
static func window_open(_arena: CombatArena, _from: Vector2) -> bool:
	return false


static func takes(_arena: CombatArena, _killer_id: int, _weapon: StringName) -> bool:
	return false


## Never called for its effect on a boss: a boss feeds its own stance.
static func struck(
	_arena: CombatArena, _book: StanceBook, _victim: Fighter, _weapon: StringName
) -> void:
	pass
