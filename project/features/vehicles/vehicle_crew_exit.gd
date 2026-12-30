class_name VehicleCrewExit
extends RefCounted
## n45 (--free-spot-n45): the crew of a stopped cruiser, as VehicleCrewDoors asks for it. The city's
## answer is CityCrewExit; this base holds nobody.


## How many officers a cruiser holds (`squad`: wanted level 3).
func size(_squad: bool) -> int:
	return 0


## Officer `k` (0, 1, ...) of cruiser `b` gets out and goes to his place round `door`, facing `to`.
## True when he is out.
func out(_b: VehicleBody, _door: Vector2, _to: Vector2, _squad: bool, _k: int) -> bool:
	return false


## n45 (--chase-bites-n45): the nearest officer on foot who can walk straight to `spot` goes there.
## True when one does.
func fetch(_svc: VehicleService, _spot: Vector2) -> bool:
	return false
