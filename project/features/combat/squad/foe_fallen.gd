class_name FoeFallen
extends RefCounted
## n45 (--small-faults-n45, sim): a man a ground slam or a ram threw flat neither shoots nor
## strikes before he is up. The sim never laid him down (ReactLink plays the fall), so his gun's
## clock ran on and he fired off his face. He still moves as before: a body that lies still would
## make the slam stronger. On his feet he starts his aim anew, with the whole tell.
## Where the sim itself lays a man down (FighterFx) he was quiet already.

const FLAG: String = "--small-faults-n45"
## What human_reactions.json's ghost_wound draws as a fall.
const THROWS: Array[StringName] = [&"ram", &"stomp", &"stomp_wave"]
## The fall till he stands (StreetKnockdown.UP_END of the knockdown's 2.2 s), and the frame the
## picture begins after the hit.
const LIE_TICKS: int = 123


## From HitReaction, for every hit he lives through.
static func after_hit(arena: CombatArena, h: Fighter, weapon: StringName, kind: StringName) -> void:
	if not LaunchArgs.on(FLAG) or not h.alive() or h.kind != Fighter.Kind.GUARD:
		return
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or not squad.owns(h) or kind == &"burned":
		return
	var mind: SquadMind = squad.mind_for(h)
	if THROWS.has(weapon):
		if mind.agent.arch.body == &"human" and _drawn_flat(arena, h):
			mind.fallen_until = arena.tick + LIE_TICKS
	elif arena.tick >= mind.fallen_until - LIE_TICKS + MeleeWound.GAP_TICKS:
		mind.fallen_until = mini(mind.fallen_until, arena.tick)  # the next wound has him upright


## --cop-low-n45 draws a patrol cop who lives through it on his feet: he may shoot.
static func _drawn_flat(arena: CombatArena, h: Fighter) -> bool:
	return CopGunLow.felt(h, arena, &"blast") == &"blast"


static func may_act(mind: SquadMind, tick: int) -> bool:
	return tick >= mind.stun_until and tick >= mind.fallen_until


## Every tick he lies: whatever he had begun is over, and his gun waits a whole tell once he is up.
static func rest(mind: SquadMind, h: Fighter, tick: int) -> void:
	if tick >= mind.fallen_until:
		return
	mind.agent.token = false
	mind.paused_rounds = 0
	h.burst_left = 0
	h.tell_left = 0
	h.swing_left = 0
	if not mind.agent.arch.explicit_spawn and not mind.agent.melee():
		h.cooldown = maxi(h.cooldown, mind.agent.arch.telegraph_ticks)
