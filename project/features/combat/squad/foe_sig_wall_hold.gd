class_name FoeSigWallHold
extends RefCounted
## n34 foes F3: the riot rank holds while it advances. With the hold on, the line keeps the
## last tick's left-to-right order unless a re-sort saves real walking (no slot swaps each time
## Rivet turns), slides a slot that lies in or behind a prop toward Rivet until it is clear,
## and paces the rank: its centre moves no faster than a cop walks and its facing turns at most
## TURN_DEG_S, so a Rivet sidestep no longer drags every slot out from under its cop.
## `--foe-wall=off` restores the n33 line; `=hold` forces this; unset keeps the row (rank_hold).

const FLAG: String = "--foe-wall"
## A re-sort must save this much walking per member (m) to replace the kept order.
const RESORT_GAIN_M: float = 0.5
const NUDGE_STEP_M: float = 0.3
const NUDGE_MAX_M: float = 2.1
## The rank's centre moves at this share of the riot cop's walk; its facing turns this fast.
const PACE_K: float = 0.9
const TURN_DEG_S: float = 90.0


static func on(sig: FoeSigRow) -> bool:
	var m: String = LaunchArgs.value(FLAG) if LaunchArgs.has(FLAG) else ""
	if m == "off":
		return false
	return m == "hold" or sig.rank_hold


## `sorted` is this tick's lateral order; `kept` the last tick's. Returns the order to use.
static func order(
	sorted: Array[EnemyAgent], kept: Array[int], slot_at: Callable
) -> Array[EnemyAgent]:
	if kept.size() != sorted.size():
		return sorted
	var by_id: Dictionary[int, EnemyAgent] = {}
	for e: EnemyAgent in sorted:
		by_id[e.id] = e
	var old: Array[EnemyAgent] = []
	for id: int in kept:
		if not by_id.has(id):
			return sorted
		old.append(by_id[id])
	if _cost(sorted, slot_at) < _cost(old, slot_at) - RESORT_GAIN_M * sorted.size():
		return sorted
	return old


static func _cost(members: Array[EnemyAgent], slot_at: Callable) -> float:
	var sum: float = 0.0
	for i: int in members.size():
		var slot: Vector2 = slot_at.call(i)
		sum += members[i].pos.distance_to(slot)
	return sum


## A slot in or behind a prop slides toward Rivet until it sees him (or stays put).
static func nudge(slot: Vector2, rivet: Vector2, map: GuardRouteMap) -> Vector2:
	if map == null or map.clear_line(slot, rivet):
		return slot
	var toward: Vector2 = slot.direction_to(rivet)
	var room: float = slot.distance_to(rivet)
	var step: float = NUDGE_STEP_M
	while step <= minf(NUDGE_MAX_M, room - 1.0):
		var p: Vector2 = slot + toward * step
		if map.clear_line(p, rivet):
			return p
		step += NUDGE_STEP_M
	return slot


## The paced rank: `prev` (centre, facing) moved toward `want` by one tick's walk and turn.
static func pace(prev: Array[Vector2], want: Array[Vector2], speed_mps: float) -> Array[Vector2]:
	if prev.size() != 2 or not prev[0].is_finite() or prev[1] == Vector2.ZERO:
		return want
	var step: float = speed_mps * PACE_K * SimClock.TICK_DT
	var turn: float = deg_to_rad(TURN_DEG_S) * SimClock.TICK_DT
	var angle: float = clampf(prev[1].angle_to(want[1]), -turn, turn)
	return [prev[0].move_toward(want[0], step), prev[1].rotated(angle)]
