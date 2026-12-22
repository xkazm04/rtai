class_name ConductorShells
extends RefCounted
## n44 (`--turns-n44`): the robot gunner's cannon is an attack in the phrase, no longer gunfire
## beside it. He plants and raises the barrel only when his salvo has a beat of its own: its first
## shell keeps a beat from every other blow, its last one leaves a guard time to be up again.
## After Rivet's timed parry he lets the barrel down, and a salvo half fired stops. His wind-up,
## rounds, damage and reload are the rows they always were; between turns he steps aside as after
## a shot.

const FLAG: String = "--turns-n44"
const WEAPON: StringName = &"cannon"
## Metres from his centre at which a round leaves the barrel (FoeAttacks.equip_round).
const MUZZLE_M: float = 0.1
## Ticks after his last shell in which a guard cannot be up again for the next blow.
const REARM: int = 20


## True for a gunner whose salvo waits its turn.
static func takes_turn(e: EnemyAgent) -> bool:
	return e.arch.weapon.id == WEAPON and e.arch.sig != null and LaunchArgs.on(FLAG)


## What a salvo needs over a single blow's beat, in ticks: one guard answers all of its shells, and
## the next blow finds that guard ready again.
static func tail(e: EnemyAgent, beat: int) -> int:
	var salvo: int = (e.arch.sig.burst_rounds - 1) * e.arch.sig.burst_gap_ticks
	return maxi(salvo + REARM - beat, 0)


## The start gate of his wind-up (True with no conductor or the flag off): books the salvo.
static func starts(e: EnemyAgent, pit: EnemyPit) -> bool:
	var c: SquadConductor = pit.conductor
	if c == null or not takes_turn(e):
		return true
	var told: int = e.arch.sig.plant_ticks
	var lands: int = pit.tick + told + _flight(e, pit.rivet_pos, pit.rivet_radius)
	return c.may_commit(e, pit.tick, lands, told, tail(e, c.rules.beat))


static func _flight(e: EnemyAgent, at: Vector2, radius: float) -> int:
	var gap: float = e.pos.distance_to(at) - e.radius() - MUZZLE_M - radius
	return ceili(maxf(gap, 0.0) / e.arch.weapon.speed_mps * SimClock.TICK_RATE)


## His wind-up was broken off (a hit, a mate on the line, Rivet out of reach): he keeps his place in
## the phrase and may start over, as he could before he had to wait for one.
static func broken_off(e: EnemyAgent, pit: EnemyPit) -> void:
	if pit.conductor != null and takes_turn(e):
		pit.conductor.start_over(e)


## The tick the first shell of the salvo `h` is winding up reaches Rivet, or -1 (not winding).
static func reads(arena: CombatArena, h: Fighter) -> int:
	if h.tell_left <= 0 or arena.squad_ai == null or not arena.squad_ai.minds.has(h.id):
		return -1
	var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
	if not takes_turn(e):
		return -1
	return arena.tick + h.tell_left - 1 + _flight(e, arena.rivet.pos, arena.rivet.radius_m)


## Rivet stands where a gunner can shell him (True for every other kind): a part goes to nobody
## who has to walk up to him or away from him first.
static func reaches(e: EnemyAgent, at: Vector2) -> bool:
	if not takes_turn(e):
		return true
	var d: float = e.pos.distance_to(at)
	return d >= e.arch.danger_m and d <= e.arch.attack_m


## A salvo half fired stops: its next shells never leave the barrel, and he reloads as after a
## whole one.
static func cut(e: EnemyAgent, h: Fighter) -> bool:
	if h.burst_left <= 0 or not takes_turn(e):
		return false
	h.burst_left = 0
	h.cooldown = e.arch.weapon.cooldown_ticks
	e.token = false
	return true
