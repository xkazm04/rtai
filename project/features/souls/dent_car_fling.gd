class_name DentCarFling
extends RefCounted
## Night n40 souls: Dent's one-press drop finds the car that is there. n39 blew a car only when
## one lay on his ram lane (DentCarBomb), and the street parks its cars at the curbs, away from
## the fight: 1 car in 44 presses. Now, when no car is on the lane, the nearest live parked car
## within seek_m of Rivet, with no wall between it and the lane's end, is torn off the curb on
## the press. Through the wind-up it flies straight to the lane's end, nose first and faster as
## it goes, and on the ram tick DentCarBomb blows it there, in the men Rivet aimed at. It is
## Dent's while it flies (the soul-hijacked plate; no cover). Nothing with the flag off.
## ghost_n40.json dent_fling.

## Walls the car cannot be thrown through (a parked car's own low box, others' too, it clears).
const SOLID: Array[String] = ["wall_high", "cover_high"]
## Faster than this (m/s) a car is being driven, and Dent leaves it alone.
const STILL_MPS: float = 0.5

var enabled: bool = SoulsN40.on()
var tuning: SoulsN40 = SoulsN40.shipped()
## The car in the air (null = none), where it left the curb, where it lands and when.
var car: VehicleBody = null
var from: Vector2 = Vector2.ZERO
## The car's heading at the curb: it swings from this to the throw over the first half.
var head0: Vector2 = Vector2.RIGHT
var to: Vector2 = Vector2.ZERO
var start_tick: int = -1
var land_tick: int = -1
## A run's count of cars torn off the curb.
var flings: int = 0


## The live parked car of `cars` nearest `rivet` within `seek_m` whose throw to `end` is clear
## (null = none). Wrecks, seized cars, Rivet's seat and moving cars stay where they are.
static func seek(
	cars: Array[VehicleBody], rivet: Vector2, end: Vector2, seek_m: float, sight: Callable
) -> VehicleBody:
	var best: VehicleBody = null
	var best_d: float = seek_m
	for b: VehicleBody in cars:
		if b.state == VehicleBody.State.WRECK or b.soul_hijacked or b.seated:
			continue
		if b.vel.length() > STILL_MPS:
			continue  # a car someone drives (the police, the city's traffic) keeps its road
		var d: float = b.pos.distance_to(rivet)
		if d > best_d or (d == best_d and best != null) or not sight.call(b.pos, end):
			continue
		best = b
		best_d = d
	return best


## No high wall between `a` and `b` (low cover, parked cars included, is flown over; the
## city's cells are walls).
static func clear(walls: ArenaWalls, cells: StageCells, a: Vector2, b: Vector2) -> bool:
	if walls != null and walls.blocks_kinds(a, b, SOLID):
		return false
	return cells == null or cells.swept_clear(a, b, ArenaWalls.FACE_NUDGE_M)


## Dent's press (his lane is laid): take a car when the lane has none of its own. True = a car
## flies; it lands on the press tick + `ticks`.
## The stage is the deploy's (TonnageDump.stage_now, set by GhostPilot.drive just before).
func begin(ghost: GhostDeploy, ticks: int) -> bool:
	release()
	var stage := ghost.dump.stage_now
	if not enabled or ghost.form != DentStage.GHOST or stage.vehicles == null or ticks <= 0:
		return false
	var reach: float = SoulsN39.shipped().car_reach_m
	if DentCarBomb.pick(stage.cars(), ghost.origin, ghost.spot, reach) != null:
		return false  # n39: a car on the lane blows where it stands
	var walls: ArenaWalls = stage.arena.walls
	var cells: StageCells = stage.cells
	var sight: Callable = func(a: Vector2, b: Vector2) -> bool: return clear(walls, cells, a, b)
	car = seek(stage.cars(), stage.arena.rivet.pos, ghost.spot, tuning.fling_seek_m, sight)
	if car == null:
		return false
	from = car.pos
	to = ghost.spot
	head0 = car.head
	@warning_ignore("return_value_discarded")
	DentCurbGap.on_stage(stage, from)  # its cover box leaves the curb with it
	start_tick = stage.tick
	land_tick = stage.tick + ticks
	car.soul_hijacked = true
	flings += 1
	step(stage.tick)
	return true


## Each tick of the wind-up: the car's place on its throw (k squared: it leaves slowly and
## lands fast), swinging to lie along the throw, no speed for the cars' physics to carry on.
func step(tick: int) -> void:
	if car == null:
		return
	var k: float = progress(tick, start_tick, land_tick)
	car.pos = from.lerp(to, k * k)
	if from != to:
		car.head = heading(head0, from.direction_to(to), k)
	car.vel = Vector2.ZERO


## The flying car's heading at throw progress k: it swings from its curb heading `parked` to
## lie along the throw `dir` over the first half, whichever end is nearer (nose or tail first).
static func heading(parked: Vector2, dir: Vector2, k: float) -> Vector2:
	var along: Vector2 = dir if parked.dot(dir) >= 0.0 else -dir
	var swing: float = clampf(k * 2.0, 0.0, 1.0)
	return Vector2.from_angle(lerp_angle(parked.angle(), along.angle(), swing))


## 0 on the press tick, 1 on the landing tick.
static func progress(tick: int, start: int, end: int) -> float:
	if end <= start:
		return 1.0
	return clampf(float(tick - start) / float(end - start), 0.0, 1.0)


## The ram tick: the car is on the spot; hand it to the car bomb and forget it.
func land() -> VehicleBody:
	var out: VehicleBody = car
	if out != null:
		out.pos = to
		out.vel = Vector2.ZERO
	car = null
	return out


## A drop that ends early (Rivet died): the car stays where it is and is nobody's.
func release() -> void:
	if car != null:
		car.soul_hijacked = false
		car.vel = Vector2.ZERO
	car = null
