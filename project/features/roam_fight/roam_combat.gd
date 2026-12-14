class_name RoamCombat
extends CombatArena
## Night n40 roam: the free-roam fight's arena. As in the gauntlet's waves (GauntletCombat: no
## repair while a wave is live), Rivet's self-repair waits while the police are on him (a pocket
## open, or a street cop sees him: RoamPocket.holds_repair), so their hits stay with him until he
## wins and breaks their line, or runs; out of their sight he repairs as everywhere. No damage or
## hp value changes: only when the existing repair runs.

## True while the repair waits (RoamStage: RoamPocket.holds_repair); unset = always repairs.
var holding: Callable = Callable()


## Swaps `stage`'s arena for a RoamCombat keeping its Rivet, tuning, walls and squad (the street
## stage's own swap, GauntletCombat.install).
static func install(stage: ArenaStage, ctx: WorldContext, hold: Callable) -> RoamCombat:
	var initial: CombatArena = stage.arena
	var c: RoamCombat = RoamCombat.new(initial.tuning, ctx.events, ctx.rng.stream(&"combat"))
	c.rivet = initial.rivet
	c.metal = initial.metal
	c.walls = stage.walls
	c.guard_map = initial.guard_map
	c.squad_ai = initial.squad_ai
	c.holding = hold
	stage.arena = c
	return c


func _repair() -> void:
	if holding.is_valid() and holding.call() == true:
		return
	super._repair()
