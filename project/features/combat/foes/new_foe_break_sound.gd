class_name NewFoeBreakSound
extends RefCounted
## n40 foes (--foes-n40): each n39 kind's own sound when the stance book breaks it and when a
## finisher kills it, laid over the book's shared crack and slam (StanceSound): the pouncer's
## springs unload and pop out, the winch's motor dies and its cable whips off, the lobber's
## canisters knock and one cooks off, the snapper's ratchet slips and its jaw claps a last time.
## Render side only (audio_cues.json foe_*_break / foe_*_finish).

const BREAK: Dictionary[StringName, StringName] = {
	NewFoes.POUNCER: &"foe_pounce_break",
	NewFoes.WINCH: &"foe_winch_break",
	NewFoes.LOBBER: &"foe_lob_break",
	NewFoes.SNAPPER: &"foe_snap_break",
}
## Seconds the finisher's part cue waits (render time): about five frames.
const PART_DELAY_S: float = 0.09
const FINISH: Dictionary[StringName, StringName] = {
	NewFoes.POUNCER: &"foe_pounce_finish",
	NewFoes.WINCH: &"foe_winch_finish",
	NewFoes.LOBBER: &"foe_lob_finish",
	NewFoes.SNAPPER: &"foe_snap_finish",
}


## `play` is AudioService.cue (or a recorder in tests). Nothing is wired with --stance or the
## flag off.
static func attach(arena: CombatArena, play: Callable) -> void:
	if not DuelParry.on(arena) or not NewFoesN40.on():
		return
	var tally: StanceTally = arena.duel.stance.tally
	var watch: WeakRef = weakref(arena)
	@warning_ignore_start("return_value_discarded")
	tally.broke.connect(func(foe: Fighter) -> void: _cue(watch, play, foe, foe.pos, false))
	tally.finished.connect(
		func(foe: Fighter, at: Vector2) -> void: _cue(watch, play, foe, at, true)
	)
	@warning_ignore_restore("return_value_discarded")


static func _cue(watch: WeakRef, play: Callable, foe: Fighter, at: Vector2, finish: bool) -> void:
	var arena: CombatArena = watch.get_ref()
	if arena == null or not play.is_valid():
		return
	if finish:
		_later(play, FINISH, foe, at, arena.tick)
	elif BREAK.has(foe.archetype):
		play.call(BREAK[foe.archetype], at, arena.tick)


## The finisher's moment already starts the slam, the kill, the hit and the death (AudioService
## plays four a frame, and the death's frame is full too): the part's cue comes PART_DELAY_S
## later, as the part flies out after the blow.
static func _later(
	play: Callable, cues: Dictionary[StringName, StringName], foe: Fighter, at: Vector2, tick: int
) -> void:
	if not cues.has(foe.archetype):
		return
	var id: StringName = cues[foe.archetype]
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		play.call(id, at, tick)
		return
	@warning_ignore("return_value_discarded")
	tree.create_timer(PART_DELAY_S).timeout.connect(
		func() -> void:
			if play.is_valid():
				play.call(id, at, tick)
	)
