class_name SquadKinds
extends RefCounted
## n39 squad, round 2: the kinds that keep their own ground (the riot wall, the SWAT pair, the
## planted gunner, the turret, the rocket trooper) take no slot, but each gets one decision that
## depends on what the rest of the squad is doing. From wave 6 they are five foe-ticks in six.
##   - Nobody fires with a mate on the line (`clear`). The planted gunner steps off the line by
##     its own side step, the pair's holder hands the lane to its partner (FoeSigPairLeg), the
##     turret and the rocket wait; and the strafers give way to them (SquadLanes.give_way).
##   - The riot wall advances while the guns pin Rivet. With guns alive that are not on him yet
##     (still walking in, held, behind a prop) the rank waits WALL_WAIT_M off him, shoulder to
##     shoulder, for WALL_WAIT_TICKS at most; with no gun left it comes on as before. And
##     while the gunmen fall back (SquadRally) the rank holds the street WALL_COVER_M off him.

const WALL_WAIT_M: float = 5.5
const WALL_COVER_M: float = 6.0
const WALL_WAIT_TICKS: int = 4 * SimClock.TICK_RATE
## A gun pins for this long after its last round.
const PIN_TICKS: int = SimClock.TICK_RATE

## Ticks the wall has waited since the guns last pinned (the gauge reads it).
var wall_waited: int = 0
## All the ticks the wall has waited (a run's count).
var wall_wait_total: int = 0
## True while the squad's gunmen are falling back (SquadTactics.plan sets it).
var covering: bool = false
var _guns: int = 0
var _pinning: int = 0
var _wall_tick: int = -1
var _wall_waits: bool = false


## Once per tick: how many guns the squad has and how many are on Rivet.
func note(pit: EnemyPit) -> void:
	_guns = 0
	_pinning = 0
	for e: EnemyAgent in pit.agents:
		if not e.alive() or e.melee() or NewFoes.is_kind(e.arch.id):
			continue
		_guns += 1
		var fired: bool = pit.tick - e.shot_tick <= PIN_TICKS
		_pinning += int(fired or (e.token and e.sees and e.has_shot_at(pit.rivet_pos)))


## FoeSigWall's line: `reach` with the flag off.
static func reach_of(pit: EnemyPit, reach: float) -> float:
	return reach if pit.tactics == null else pit.tactics.kinds.wall_reach(pit, reach)


func pinned() -> bool:
	return _pinning > 0


## The riot wall's line: `reach` metres off Rivet is where the rank would stand this tick.
func wall_reach(pit: EnemyPit, reach: float) -> float:
	if _wall_tick != pit.tick:
		_wall_tick = pit.tick
		if _pinning > 0 or _guns == 0:
			wall_waited = 0
		_wall_waits = _guns > 0 and _pinning == 0 and wall_waited < WALL_WAIT_TICKS
		if _wall_waits and reach <= WALL_WAIT_M:
			wall_waited += 1
			wall_wait_total += 1
	if covering:
		return maxf(reach, WALL_COVER_M)
	return maxf(reach, WALL_WAIT_M) if _wall_waits else reach
