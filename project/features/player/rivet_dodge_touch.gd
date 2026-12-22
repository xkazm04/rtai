class_name RivetDodgeTouch
extends RefCounted
## n44 roll: where a drawn dodge meets the road (rivet_dodge.json touches: the tick, the dust, the
## cue). RivetBeatsView steps it once a frame; it plays each touch once. Render only.

var _seen: int = -1


## True while a drawn dodge plays: its own touches stand in for the old roll's two puffs.
func step(rig: CutRig, arena: CombatArena, dust: RivetDust) -> bool:
	var d: RivetDodge = RivetDodge.of(rig) if rig != null else null
	if d == null:
		_seen = -1
		return false
	var now: int = d.tick(rig)
	if now < _seen:
		_seen = -1  # a new dodge began on the last one's heels
	for t: RivetDodgeMove.Touch in d.move.touches:
		if t.tick > _seen and t.tick <= now:
			_touch(t, d.along, arena, dust)
	_seen = now
	return true


func _touch(t: RivetDodgeMove.Touch, along: Vector2, arena: CombatArena, dust: RivetDust) -> void:
	var at: Vector2 = arena.rivet.pos
	if dust != null:
		for deg: float in t.ways_deg:
			dust.kick(at, along.rotated(deg_to_rad(deg)), t.dust)
	if t.cue == &"" or not arena.has_meta(ImpactSound.KEY):
		return
	var play: Callable = arena.get_meta(ImpactSound.KEY)
	if play.is_valid():
		play.call(t.cue, at, arena.tick)
