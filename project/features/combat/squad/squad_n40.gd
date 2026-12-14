class_name SquadN40
extends RefCounted
## n40 squad (`--squad-n40=on`, also on under `--n40=on`; an explicit `=off` wins): what night
## n40 adds to SquadTactics. Null when off, so every hook is `if tactics.n40 != null`.
##   SquadCars    the parked street cars are cover: men take a car, fire over the bonnet
##                (SquadBonnet) and keep the car between them and Rivet.
##   SquadTurtle  a Rivet who stands behind his guard: two men at a time run round to his back.

const FLAG: String = "--squad-n40"

var cars: SquadCars = SquadCars.new()
var turtle: SquadTurtle = SquadTurtle.new()


static func shipped() -> SquadN40:
	return SquadN40.new() if enabled() else null


## The lane flag wins over the umbrella: `--n40=on --squad-n40=off` is the n39 squad.
static func enabled() -> bool:
	var own: String = LaunchArgs.value(FLAG)
	return own == "on" or (own != "off" and LaunchArgs.on("--n40"))


## Once per tick, before the slots are planned.
func note(arena: CombatArena, pit: EnemyPit, n39_busy: Callable) -> void:
	cars.note(arena, pit)
	turtle.note(arena, pit, n39_busy)


## True for a member on an n40 order (at or on the way to a car, running round a turtle).
func busy(id: int) -> bool:
	return cars.held.has(id) or turtle.runs.has(id)


## A member's order this tick: `squad`, the n39 order (a car's line, the fallback), wins and lets
## go of a car; else the car order (INF: none).
func order(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap, squad: Vector2) -> Vector2:
	if squad.is_finite():
		cars.release(mind.agent.id)
		return squad
	var run: Vector2 = turtle.order(mind, pit, map)
	if run.is_finite():
		cars.release(mind.agent.id)
		return run
	return cars.order(mind, pit, map)


## What n40 did in this run, for the gauge and a report.
func counts() -> Dictionary:
	return {
		"car_takes": cars.took,
		"car_over_rounds": cars.over_rounds,
		"car_stand_ticks": cars.stand_ticks,
		"car_turns": cars.turned,
		"turtle_runs": turtle.sent,
		"turtle_arrived": turtle.arrived,
	}
