class_name NewFoeSound
extends RefCounted
## The strike sounds of the n39 street kinds: cues of their own in audio_cues.json, each an
## existing sample at its own pitch (no new recordings: a spring let go for the leap, the
## nailgun's air shot dropped low for the hook leaving the tube, the kill punch dropped for the
## piston fist, flexing sheet metal for the sling arm). StageAudio asks once a tick per kind.

const LEAP: StringName = &"foe_pounce"
const RAKE: StringName = &"foe_pounce_rake"
const THROW: StringName = &"foe_winch_throw"
const PUNCH: StringName = &"foe_winch_punch"
const LOB: StringName = &"foe_lob"
const SWAT: StringName = &"foe_lob_swat"
const SNAP: StringName = &"foe_snap"
const CATCH: StringName = &"foe_snap_catch"


## The cue of the blow `brain` let go on its agent's shot_tick ("" = none of ours).
static func cue_for(brain: NewFoeBrain) -> StringName:
	if brain is PouncerBrain:
		return LEAP if brain.phase == PouncerBrain.P_LEAP else RAKE
	if brain is WinchBrain:
		return THROW if brain.phase == WinchBrain.P_THROW else PUNCH
	if brain is SnapperBrain:
		return CATCH if brain.phase == SnapperBrain.P_CATCH else SNAP
	if brain is LobberBrain:
		return LOB if brain.struck_pose == NewFoeBrain.STRIKE_A else SWAT
	return &""


## The cue to play for `mind` when it let a blow go in (since, now], else "".
static func released(mind: SquadMind, since: int, now: int) -> StringName:
	var at: int = mind.agent.shot_tick
	if at <= since or at > now:
		return &""
	return cue_for(NewFoes.brain_of(mind))
