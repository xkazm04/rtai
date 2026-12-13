class_name SquadCar
extends RefCounted
## n39 squad, round 2: Rivet takes a car (a stage with `--car-seat`: he sits in the driver's
## seat, hidden from rounds until the car is damaged). Before, the wave treated a moving car as
## Rivet on foot: it kept its places in the car's path and was run down in a row. Now, while he
## is seated and the car moves, a member standing in the lane the car sweeps in the next LOOK_S
## seconds leaves it sideways at a run, by the nearer side: the squad scatters from its line.
## The guns keep working: `pit.rivet_pos` is the seat, so the rounds go at the driver's side.

const MOVING_MPS: float = 2.0
const LOOK_S: float = 1.2
const LANE_M: float = 1.5
const RUN_K: float = 1.5

var seated: bool = false
## Ticks a member spent leaving the car's line (a run's count).
var scatter_ticks: int = 0


## Once per tick.
func note(arena: CombatArena) -> void:
	seated = arena.rivet.get_meta(ArenaCarSeat.SEATED, false)


## The run of `e` out of the car's lane (INF: it is not in it, its own brain carries on).
func scatter(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var speed: float = pit.rivet_vel.length()
	if not seated or speed < MOVING_MPS or e.arch.speed_mps <= 0.0:
		return Vector2.INF
	var dir: Vector2 = pit.rivet_vel / speed
	var rel: Vector2 = e.pos - pit.rivet_pos
	var along: float = rel.dot(dir)
	var off: float = rel.cross(dir)
	if along < 0.0 or along > speed * LOOK_S + LANE_M or absf(off) > LANE_M + e.radius():
		return Vector2.INF
	scatter_ticks += 1
	var away: float = e.strafe_sign if is_zero_approx(off) else signf(off)
	return dir.orthogonal() * away * e.arch.speed_mps * RUN_K
