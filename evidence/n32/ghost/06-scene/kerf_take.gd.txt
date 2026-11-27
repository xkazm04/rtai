extends "res://dev/ghost_n31/ghost_n31_take.gd"
## n32 ghost 06 (dev only): the n31 take with the strike's death log connected, so a Kerf row
## that broke ("why") also names who killed the old target (killed_by) and on which tick
## (killed_tick) next to the cut tick. Same flags, same sim; the listener only records.


func _open_street(args: ArenaArgs) -> GauntletSession:
	var opened: GauntletSession = super._open_street(args)
	if opened != null:
		_strike.watch(opened.stage.arena)
	return opened
