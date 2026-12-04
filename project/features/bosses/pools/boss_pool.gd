class_name BossPool
extends RefCounted
## One pool on the floor: told (shown, harmless) -> live (it bites, and spreads) -> drying
## (harmless, fading) -> gone.

var pos: Vector2 = Vector2.ZERO
var age: int = 0
var tuning: BossPoolTuning


static func at(p: Vector2, t: BossPoolTuning) -> BossPool:
	var b: BossPool = BossPool.new()
	b.pos = p
	b.tuning = t
	return b


func radius() -> float:
	var k: float = clampf(float(age) / float(tuning.spread), 0.0, 1.0)
	return lerpf(tuning.first_m, tuning.full_m, k)


func told() -> bool:
	return age < tuning.warn


func live() -> bool:
	return age >= tuning.warn and age < tuning.warn + tuning.live


func gone() -> bool:
	return age >= tuning.warn + tuning.live + tuning.dry


## Share of the drying done (0 while it can still bite, 1 = gone).
func dried() -> float:
	var past: int = age - tuning.warn - tuning.live
	return clampf(float(past) / float(maxi(tuning.dry, 1)), 0.0, 1.0)


## More coolant on a live pool keeps it going; it never turns harmless and back.
func top_up() -> void:
	if live():
		age = mini(age, maxi(tuning.warn, tuning.spread))


## A foot at `p` is in it: the drawn edge, with no hidden reach past it.
func holds(p: Vector2) -> bool:
	return pos.distance_to(p) <= radius()
