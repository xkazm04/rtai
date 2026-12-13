class_name NewFoeTells
extends RefCounted
## n39 foes round 4: the tell sounds of the new street kinds, render side (StageAudio asks once a
## frame per kind; nothing is written back). Each kind sounds its own cue (audio_cues.json) on the
## tick its first attack starts winding (the TELL_A pose: the pouncer's crouch, the winch's arm,
## the lobber's sling, the snapper's coil); a close blow's short wind-up stays silent (its strike
## has a sound). The snapper also ticks while its jaw is armed: one dry ratchet tick every
## ARMED_EVERY ticks while the jaw is open and set and Rivet is inside its watch, the ground where
## a roll is bitten. It is silent while the jaw re-cocks, so the silence says a roll is safe.

const POUNCE: StringName = &"foe_pounce_tell"
const WINCH: StringName = &"foe_winch_tell"
const LOB: StringName = &"foe_lob_tell"
const SNAP: StringName = &"foe_snap_tell"
const ARMED: StringName = &"foe_snap_armed"
## 0.4 s between two ratchet ticks: often enough to hear while a leap is coming beside it.
const ARMED_EVERY: int = 24

## Fighter id -> the attack_no last told.
var _told: Dictionary[int, int] = {}
## Snapper id -> the tick of its last armed tick.
var _ticked: Dictionary[int, int] = {}


static func tell_cue(brain: NewFoeBrain) -> StringName:
	if brain is PouncerBrain:
		return POUNCE
	if brain is WinchBrain:
		return WINCH
	if brain is SnapperBrain:
		return SNAP
	if brain is LobberBrain:
		return LOB
	return &""


## The tell cues fighter `h` with brain `brain` sounds at `tick`, with Rivet standing at `rivet`.
func cues(brain: NewFoeBrain, h: Fighter, rivet: Vector2, tick: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if brain == null:
		return out
	if brain.attack_no > _told.get(h.id, 0):
		_told[h.id] = brain.attack_no
		if brain.pose == NewFoeBrain.TELL_A:
			out.append(tell_cue(brain))
	var snapper: SnapperBrain = brain as SnapperBrain
	if snapper != null and snapper.armed(tick):
		if h.pos.distance_to(rivet) <= snapper.row.num("watch_m"):
			if tick - _ticked.get(h.id, -ARMED_EVERY) >= ARMED_EVERY:
				_ticked[h.id] = tick
				out.append(ARMED)
	return out


## Plays this frame's tell cues of `h` through `play` (AudioService.cue, or a recorder in tests).
func play(play_cue: Callable, brain: NewFoeBrain, h: Fighter, rivet: Vector2, tick: int) -> void:
	for id: StringName in cues(brain, h, rivet, tick):
		play_cue.call(id, h.pos, tick)
