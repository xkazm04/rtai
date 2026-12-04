class_name DuelParry
extends RefCounted
## Contract stub (lane bw-stance fills it): which blows Rivet's timed parry takes, and what stance a
## hit of his costs its victim.


static func takes(_arena: CombatArena, _killer_id: int, _weapon: StringName) -> bool:
	return false


static func struck(
	_arena: CombatArena, _book: StanceBook, _victim: Fighter, _weapon: StringName
) -> void:
	pass
