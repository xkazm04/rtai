class_name SilentRecall06
extends RefCounted
## The optional terminal defaults to a diversion. A sustained second input
## isolates one porter. Release, move or break the interaction to cancel it.
const COMMIT: int = 29
const IMPACT: int = 42

var holds: int = 0
var target: int = -1
var age: int = -1
var point := Vector2.INF


func charge(held: bool) -> void:
	holds = mini(COMMIT, holds + 1) if held else 0


func order(guards: Array[SilentWarden06], source: Vector2) -> bool:
	if holds < COMMIT or age >= 0:
		return false
	var nearest: float = INF
	for i: int in guards.size():
		var d: float = source.distance_squared_to(guards[i].at)
		if d < nearest and not guards[i].scrapped:
			target = i
			nearest = d
	if target < 0:
		return false
	age = 0
	point = guards[target].at
	guards[target].scrapped = true
	guards[target].struck = -1
	guards[target].armour = 0
	guards[target].sees = false
	guards[target].certainty = 0.
	guards[target].pace = 0.
	return true


func advance() -> bool:
	if age < 0:
		return false
	age += 1
	return age == IMPACT


func focus() -> float:
	if age < 0:
		return 0.
	return smoothstep(0., 26., age) * (1. - smoothstep(71., 111., age))
