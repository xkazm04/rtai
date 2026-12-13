class_name SquadAllies
extends RefCounted
## n39 squad, round 2: the squad uses the three new kinds (n39 foes: pouncer, winch, lobber).
## Their own brains keep their bodies (they take no slot: SquadSlots.steerable); the others
## read what those brains are doing:
##   - a winch has Rivet on its cable: every gun holds its fire until the haul ends. He cannot
##     dodge on the cable, and the punch at the end of it is the winch's (told, parryable);
##   - a lobber winds or its canister is in the air: Rivet has to leave his spot, so the ring
##     closes (CLOSE_K of its radius) and takes the ground he has to run to.

const CLOSE_K: float = 0.7

var reeling: bool = false
var lobbed: bool = false
## Ticks the guns were held for a haul and the ring was closed for a canister (a run's counts).
var reel_ticks: int = 0
var lob_ticks: int = 0


## Once per tick, before anyone steps.
func note(arena: CombatArena) -> void:
	reeling = false
	lobbed = false
	if arena.squad_ai == null:
		return
	for mind: SquadMind in arena.squad_ai.minds.values():
		if not mind.has_meta(NewFoes.BRAIN):
			continue
		var brain: NewFoeBrain = mind.get_meta(NewFoes.BRAIN)
		if brain is WinchBrain:
			reeling = reeling or brain.phase == WinchBrain.P_REEL
		elif brain is LobberBrain:
			var lob: LobberBrain = brain as LobberBrain
			var flying: bool = lob.shell_lands >= 0 and not lob.shell_back
			lobbed = lobbed or flying or lob.phase == LobberBrain.P_WIND
	reel_ticks += int(reeling)
	lob_ticks += int(lobbed)


## The ring a strafing member holds, given the one its own brain asked for.
func ring(asked: float) -> float:
	return asked * CLOSE_K if lobbed else asked
