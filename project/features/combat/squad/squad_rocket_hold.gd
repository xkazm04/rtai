class_name SquadRocketHold
extends RefCounted
## n40 squad: the rocket trooper holds his launch while a mate stands in its flight. n39 checked
## the lane only when the windup began; the windup is long, the rocket slow, and mates walked into
## its flight (0.43 of rockets crossed a living mate). Now at the end of the windup he keeps aiming
## while a mate is on the ray or will walk into it before the rocket passes (SquadLanes.on_ray with
## the rocket's speed); after MAX_HOLD ticks he lowers the launcher (no round) and steps off.

const MAX_HOLD: int = 45

## Trooper id -> ticks held at the end of this windup.
var held: Dictionary[int, int] = {}
var holds: int = 0
var dropped: int = 0


## True while the launch at the end of `e`'s windup waits (the tell is kept one more tick).
func waits(e: EnemyAgent, pit: EnemyPit, target: Vector2) -> bool:
	var dir: Vector2 = e.pos.direction_to(target)
	var reach: float = e.pos.distance_to(target)
	if dir.is_zero_approx() or not SquadLanes.on_ray(e, pit, dir, reach, e.arch.weapon.speed_mps):
		@warning_ignore("return_value_discarded")
		held.erase(e.id)
		return false
	var n: int = held.get(e.id, 0) + 1
	held[e.id] = n
	holds += int(n == 1)
	return n <= MAX_HOLD


## True when the hold ran out: no round this windup.
func spent(e: EnemyAgent) -> bool:
	if held.get(e.id, 0) <= MAX_HOLD:
		return false
	@warning_ignore("return_value_discarded")
	held.erase(e.id)
	dropped += 1
	return true
