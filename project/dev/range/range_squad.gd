class_name RangeSquad
extends GauntletStreet.StreetSquad
## n36 shooting range (dev only): the street squad with its AI step suppressed (no movement,
## no fire, no swing), as the reaction matrix pins a kind (MatrixInput.StandSquad). Enrolment,
## armour, stun, area effects, shoves, hit reactions and deaths stay the game's.


func step(_h: Fighter, _arena: CombatArena, _rng: RandomNumberGenerator) -> Shot:
	return null
