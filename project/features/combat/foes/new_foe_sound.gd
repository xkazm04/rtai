class_name NewFoeSound
extends RefCounted
## The strike sounds of the n39 street kinds: cues of their own in audio_cues.json (round 4: no
## sample another kind uses, each layered or pitched apart from every cue on its sample; no new
## recordings). The leap is a push-off thump and a spring, the hook a tube's air shot and a cable,
## the punch a piston, the lob a hollow knock, the strike a dry clack and a jaw. The tells are
## NewFoeTells'. StageAudio asks once a tick per kind.

const LEAP: StringName = &"foe_pounce"
const RAKE: StringName = &"foe_pounce_rake"
const THROW: StringName = &"foe_winch_throw"
const PUNCH: StringName = &"foe_winch_punch"
const LOB: StringName = &"foe_lob"
const SWAT: StringName = &"foe_lob_swat"
const SNAP: StringName = &"foe_snap"
const CATCH: StringName = &"foe_snap_catch"
## Each blow's weapon (enemies.json) -> its strike cue. The register's audio stage reads this map
## (tools/enemy/sources.mjs): a kind whose weapon is here has an attack sound of its own.
const WEAPON_CUES: Dictionary[StringName, StringName] = {
	&"pounce": LEAP,
	&"rake": RAKE,
	&"hook": THROW,
	&"haul_punch": PUNCH,
	&"lob": LOB,
	&"swat": SWAT,
	&"snap": SNAP,
	&"snap_catch": CATCH,
}


## The cue of the blow `brain` let go on its agent's shot_tick ("" = none of ours).
static func cue_for(brain: NewFoeBrain) -> StringName:
	return WEAPON_CUES.get(weapon_of(brain), &"")


## The weapon of the blow `brain` lets go now ("" = none of ours).
static func weapon_of(brain: NewFoeBrain) -> StringName:
	if brain is PouncerBrain:
		return &"pounce" if brain.phase == PouncerBrain.P_LEAP else &"rake"
	if brain is WinchBrain:
		return &"hook" if brain.phase == WinchBrain.P_THROW else &"haul_punch"
	if brain is SnapperBrain:
		return &"snap_catch" if brain.phase == SnapperBrain.P_CATCH else &"snap"
	if brain is LobberBrain:
		return &"lob" if brain.struck_pose == NewFoeBrain.STRIKE_A else &"swat"
	return &""


## The cue to play for `mind` when it let a blow go in (since, now], else "".
static func released(mind: SquadMind, since: int, now: int) -> StringName:
	var at: int = mind.agent.shot_tick
	if at <= since or at > now:
		return &""
	return cue_for(NewFoes.brain_of(mind))
