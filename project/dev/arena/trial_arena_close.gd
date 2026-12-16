class_name TrialArenaClose
extends RefCounted
## Only for the end of a scene that owns the whole arena. Graze, impact and
## stance effects can close over the arena through their signal handlers.


## Both the sky and lamp callbacks capture the street. The lamp pool also
## keeps its own callback for the next grade. This scene owns them all.
static func close_street(session: GauntletSession, view: GauntletView) -> void:
	session.pilot.ghosts.deploy.dump.stage_now = null
	release(session.stage.arena)
	_release(session.street.window_changed)
	if is_instance_valid(view) and view._lamps != null:
		view._lamps.refresh = Callable()
	session.close()


static func release(arena: CombatArena) -> void:
	arena.remove_meta(ClawGraze.SLOT)
	arena.remove_meta(ImpactFx.CAM_KEY)
	_release(arena.struck)
	_release(arena.wounded)
	_release(arena.kill_landed)
	if arena.duel != null and arena.duel.stance != null:
		var tally: StanceTally = arena.duel.stance.tally
		_release(tally.parried)
		_release(tally.broke)
		_release(tally.finished)


static func _release(source: Signal) -> void:
	for link: Dictionary in source.get_connections():
		var callback: Callable = link["callable"]
		source.disconnect(callback)
