class_name StanceSound
extends RefCounted
## Weekend lab --stance: the parry's ring, the break's crack and the finisher's slam, each where it
## happened (audio_cues.json stance_* rows). Render side only.


## `play` is AudioService.cue (or a recorder in tests). Nothing is wired with --stance off.
static func attach(arena: CombatArena, play: Callable) -> void:
	if not DuelParry.on(arena):
		return
	var tally: StanceTally = arena.duel.stance.tally
	# The tally belongs to this fight. Its listeners must not keep the fight alive.
	var watch: WeakRef = weakref(arena)
	@warning_ignore_start("return_value_discarded")
	tally.parried.connect(func(foe: Fighter) -> void: _cue(watch, play, &"stance_parry", foe.pos))
	tally.broke.connect(func(foe: Fighter) -> void: _cue(watch, play, &"stance_break", foe.pos))
	tally.finished.connect(
		func(_foe: Fighter, at: Vector2) -> void: _cue(watch, play, &"stance_finish", at)
	)
	@warning_ignore_restore("return_value_discarded")


static func _cue(watch: WeakRef, play: Callable, id: StringName, at: Vector2) -> void:
	var arena: CombatArena = watch.get_ref()
	if arena != null and play.is_valid():
		play.call(id, at, arena.tick)
