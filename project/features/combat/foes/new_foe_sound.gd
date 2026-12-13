class_name NewFoeSound
extends RefCounted
## The strike sounds of the n39 street kinds, from cues the cast already has (no new audio
## tonight): the pouncer's launch and rake take the claw's swipe, the winch's throw the catcher
## pole's cue and its punch the shield slab's. StageAudio asks once a tick per living kind.

const LEAP: StringName = &"foe_claw"
const RAKE: StringName = &"foe_claw"
const THROW: StringName = &"foe_warden"
const PUNCH: StringName = &"foe_shield"


## The cue of the blow `brain` let go on its agent's shot_tick ("" = none of ours).
static func cue_for(brain: NewFoeBrain) -> StringName:
	if brain is PouncerBrain:
		return LEAP if brain.phase == PouncerBrain.P_LEAP else RAKE
	if brain is WinchBrain:
		return THROW if brain.phase == WinchBrain.P_THROW else PUNCH
	if brain is LobberBrain:
		return THROW if brain.struck_pose == NewFoeBrain.STRIKE_A else PUNCH
	return &""


## The cue to play for `mind` when it let a blow go in (since, now], else "".
static func released(mind: SquadMind, since: int, now: int) -> StringName:
	var at: int = mind.agent.shot_tick
	if at <= since or at > now:
		return &""
	return cue_for(NewFoes.brain_of(mind))
