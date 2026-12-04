extends "res://dev/gauntlet/gauntlet.gd"
## Weekend lab, dev only: the gauntlet with --overclock=on and the skill beats lane stance will
## send. Of every ten kills, GTAI_BEATS (0 to 10) came from a parry, a broken stance and a finisher.

var _share: int = OS.get_environment("GTAI_BEATS").to_int()
var _kills: int = 0


func _open_street(args: ArenaArgs) -> GauntletSession:
	var street: GauntletSession = super._open_street(args)
	if street != null:
		@warning_ignore("return_value_discarded")
		street.stage.arena.kill_landed.connect(_on_kill)
	return street


func _on_kill(
	_victim: Fighter, _weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	_kills += 1
	if _kills * 7 % 10 >= _share:
		return
	var arena: CombatArena = session.stage.arena
	for id: StringName in [Duel.PARRY, Duel.STANCE_BREAK, Duel.FINISH]:
		arena.duel.beat(arena, id)
