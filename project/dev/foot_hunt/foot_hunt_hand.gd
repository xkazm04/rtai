class_name FootHuntHand
extends RoamTakeInput
## n45 foot-hunt (dev): Rivet's stick in a hunt on foot. He sprints across the road and along it for
## RUN_TICKS, then stands in the open; whenever the fight pocket is open the test player has the
## stick (RoamTakeInput).

const START_TICK: int = 60

## The way he runs along the road: 1 east, -1 west.
var way: int = 1
## roam_probe's own run from the toner room's door instead.
var door: bool = false


func sample(tick: int) -> TickInput:
	last_tick = tick
	if door:
		return super.sample(tick)
	if stage.pocket.open and stage.arena.rivet.alive():
		return super.sample(tick)
	var t: int = tick - START_TICK
	if t < 0 or t >= RUN_TICKS:
		return TickInput.new()
	var over: bool = t < SOUTH_TICKS
	var x: int = 0 if over else way * TickInput.AXIS_MAX
	return TickInput.new(1 << actions.bit(&"sprint"), x, -TickInput.AXIS_MAX if over else 0)
