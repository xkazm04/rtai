class_name ImpactSound
extends RefCounted
## n39 impact: the sound of an earned contact: existing cues layered on the contact tick
## (audio_cues.json impact_* rows). The stage's audio offers its cue player on the arena; the
## view asks for it when a contact lands, so neither side needs the other to exist first.

const KEY: StringName = &"impact_cue_player"


## `player` is AudioService.cue (or a recorder in tests): (id, at, tick).
static func offer(arena: CombatArena, player: Callable) -> void:
	if arena != null and ImpactFlag.on():
		arena.set_meta(KEY, player)


## Plays `cues` together at `at`; returns how many were asked for (0 with no player offered).
static func play(arena: CombatArena, cues: Array[StringName], at: Vector2) -> int:
	if arena == null or not arena.has_meta(KEY):
		return 0
	var player: Callable = arena.get_meta(KEY)
	if not player.is_valid():
		return 0
	for id: StringName in cues:
		player.call(id, at, arena.tick)
	return cues.size()
