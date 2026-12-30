class_name CityCordon
extends RefCounted
## n39 squad (`--squad-tactics=on`, also on under `--n39=on`; off = null, the police as before):
## the city police work a chase as one unit instead of three systems that never look at each other.
##   The roadblock follows the chase. n18 parked ONE block an episode past the first junction
##   ahead: one turn and it never mattered again. A block Rivet has got away from (ESCAPED_M off,
##   and behind him or off his road) is given up and the next is set ahead of where he runs now,
##   MAX_BLOCKS an episode, REBLOCK_TICKS apart at the least.
##   It is found from the road, not from his feet: n18 looked for the junction along a line
##   through Rivet himself, so a man on the sidewalk (off the road's tiles) got a block one run in
##   three, late. The search now starts on the road beside him. And the block is manned: a foot
##   cop on each sidewalk beside the cruisers (the patrol's own count covers them), so a man
##   who walks round the cars walks past the unit.
##   The cars close both ends of his road. The dispatcher took any bearing round the last-seen
##   point; now its first car comes in ahead of the way he was last seen running, the next behind
##   him, and so on, SPREAD_RAD either side.
## Round 2, next to the vehicles lane's cruisers (--cars-n39: two cars that hunt the car he
## drives along his own trail): the block must not stop them, and two systems must not add up to
## a wall. While he DRIVES with them in the game a block is given up CRUISER_ESCAPED_M past (the
## road behind him is open again before they reach it) and the next waits CRUISER_REBLOCK_TICKS.
## On foot nothing hunts him but this unit, and its pace is round 1's.
## Deterministic: no draws of its own (the dispatcher's draw is passed in).

const FLAG: String = "--squad-tactics"
const MAX_BLOCKS: int = 4
## The least time between giving a block up and the next one standing (the table's delay if longer).
const REBLOCK_TICKS: int = 8 * SimClock.TICK_RATE
const ESCAPED_M: float = 40.0
const CRUISER_ESCAPED_M: float = 24.0
const CRUISER_REBLOCK_TICKS: int = 14 * SimClock.TICK_RATE
## He drives when he covers more than this in a straight line over PACE_TICKS (a sprint is 7.5).
const DRIVE_MPS: float = 9.0
const PACE_TICKS: int = 30
const OFF_ROAD_M: float = 20.0
const SPREAD_RAD: float = 0.5
const ART_COP: int = 7
## How far either side of Rivet the road he runs along is looked for, and the sidewalk beside a
## block where its cops stand (m from the road's centre line).
const ROAD_SCAN_M: Array[float] = [0.0, 4.0, -4.0, 8.0, -8.0, 12.0, -12.0]
const POST_M: float = 6.5
const DX: Array[float] = [1.0, 0.0, -1.0, 0.0]
const DY: Array[float] = [0.0, 1.0, 0.0, -1.0]

## Blocks set this episode.
var blocks: int = 0
## The street direction (0..3) Rivet ran when a cop last saw him; -1 until then.
var heading: int = -1
## n45 (--block-men-n45): the officers of a block set while he drives wait in its cruisers (null:
## off).
var men: BlockMen = null
## n45: he sits in a car (CityHeat, only with `men`).
var seated: bool = false
## True while Rivet moves at a car's pace (`pace`).
var drives: bool = false
var _pace_at: Vector2 = Vector2.INF
var _pace_n: int = 0


## Null when the flag is off: every hook is `if cordon != null`.
static func shipped() -> CityCordon:
	return CityCordon.new() if enabled() else null


static func enabled() -> bool:
	var own: String = LaunchArgs.value(FLAG)
	return own == "on" or (own != "off" and LaunchArgs.on("--n39"))


## Once a tick from CityHeat: `dir` is the roadblock's reading of his heading right now.
func note(level: int, dir: int, seen: bool) -> void:
	if level <= 0:
		blocks = 0
		heading = -1
	elif seen and dir >= 0:
		heading = dir


## True when the block standing at `at` is out of the chase (`dir`: his heading now) and the
## episode has another to give.
func gives_up(at: Vector2, rivet: Vector2, dir: int) -> bool:
	if blocks >= MAX_BLOCKS or dir < 0:
		return false
	var to: Vector2 = at - rivet
	if to.length() < (CRUISER_ESCAPED_M if hunted() else ESCAPED_M):
		return false
	var ahead: float = to.x * DX[dir] + to.y * DY[dir]
	var off: float = absf(to.x * DY[dir] - to.y * DX[dir])
	return ahead < 0.0 or off > OFF_ROAD_M


## Once a tick from the roadblock: is he driving?
func pace(rivet: Vector2) -> void:
	if _pace_at == Vector2.INF:
		_pace_at = rivet
	_pace_n += 1
	if _pace_n >= PACE_TICKS:
		drives = _pace_at.distance_to(rivet) > DRIVE_MPS * PACE_TICKS * SimClock.TICK_DT
		_pace_at = rivet
		_pace_n = 0


## True while the vehicles lane's cruisers hunt the car he drives.
func hunted() -> bool:
	return drives and CarsN39.on()


## Ticks before the next block may be set.
func reblock_ticks() -> int:
	return CRUISER_REBLOCK_TICKS if hunted() else REBLOCK_TICKS


## Where the junction search starts: Rivet's own spot when he is on a road tile along `dir`, else
## the nearest spot on such a road beside him (he runs the sidewalk), else his own spot.
static func origin(sim: CitySimBackend, rivet: Vector2, dir: int) -> Vector2:
	var want: int = SimConst.T_ROAD_H if dir % 2 == 0 else SimConst.T_ROAD_V
	for off: float in ROAD_SCAN_M:
		var p: Vector2 = rivet + Vector2(DY[dir], DX[dir]) * off
		var t: int = sim.tile_at(p.x, p.y)
		if t == want or t == SimConst.T_INTER:
			return p
	return rivet


## A block of cruisers now stands at `at` across a road along `dir`: count it and post a foot cop
## on each sidewalk beside it, facing the way Rivet comes. Returns the cops posted.
func stood(sim: CitySimBackend, at: Vector2, dir: int) -> int:
	blocks += 1
	if men != null and seated:
		men.wait_in(sim, at)
		return 0
	var posted: int = 0
	for side: float in [-1.0, 1.0]:
		var p: Vector2 = at + Vector2(DY[dir], DX[dir]) * side * POST_M
		if sim.cell_at(p.x, p.y) != SimConst.C_WALK:
			continue
		var spec: Array = [SimConst.K_COP, p.x, p.y, -DX[dir], -DY[dir], ART_COP, 0, 3.4, 0.0, 0]
		posted += int(sim.spawn(PackedFloat64Array(spec)) >= 0)
	return posted


## The bearing from the last-seen point of the dispatcher's `k`th car, from its draw `u` (0..1):
## even cars ahead of his heading, odd cars behind; any bearing while no heading is known.
func bearing(k: int, u: float) -> float:
	if heading < 0:
		return u * TAU
	var base: float = Vector2(DX[heading], DY[heading]).angle() + (PI if k % 2 == 1 else 0.0)
	return base + (u - 0.5) * 2.0 * SPREAD_RAD


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(blocks)
	out.put_8(heading)
