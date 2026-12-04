class_name StanceSound
extends RefCounted
## Weekend lab --stance: the parry's ring, the break's crack and the finisher's slam, each where it
## happened (audio_cues.json stance_* rows). Render side only.


## `play` is AudioService.cue (or a recorder in tests). Nothing is wired with --stance off.
static func attach(arena: CombatArena, play: Callable) -> void:
	if not DuelParry.on(arena):
		return
	var tally: StanceTally = arena.duel.stance.tally
	@warning_ignore_start("return_value_discarded")
	tally.parried.connect(
		func(foe: Fighter) -> void: play.call(&"stance_parry", foe.pos, arena.tick)
	)
	tally.broke.connect(func(foe: Fighter) -> void: play.call(&"stance_break", foe.pos, arena.tick))
	tally.finished.connect(
		func(_foe: Fighter, at: Vector2) -> void: play.call(&"stance_finish", at, arena.tick)
	)
	@warning_ignore_restore("return_value_discarded")
