class_name MatrixInput
extends InputSource
## One primary press. A spin-up trigger stays held only until the first round leaves.


class StandSquad:
	extends GauntletStreet.StreetSquad

	func step(_h: Fighter, _arena: CombatArena, _rng: RandomNumberGenerator) -> Shot:
		return null


var actions: PlayerActions
var aim: Vector2 = Vector2.RIGHT
var pressing: bool = false


func sample(_tick: int) -> TickInput:
	var bits: int = PlayerCommand.pack_aim(aim, actions)
	if pressing:
		bits |= 1 << actions.bit(&"fire")
	return TickInput.new(bits)


func hold_squad(arena: CombatArena, mods: StatMods) -> void:
	var squad: StandSquad = StandSquad.new(arena.guard_map)
	squad.mods = mods
	squad.pit.bounds = arena.squad_ai.pit.bounds
	squad.mounts.host = arena.squad_ai.mounts.host
	arena.squad_ai = squad


func prime(session: GauntletSession, victim: Fighter) -> bool:
	pressing = true
	session.step()
	pressing = false
	for i: int in 45:
		session.step()
	return MeleeShutdown.primed(victim, session.stage.tick)
