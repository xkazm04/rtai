class_name CrewLeap
extends RefCounted
## n45 (--chase-bites-n45, sim, free roam only): an officer who has Rivet's stopped car in his
## sights (VehiclePursuitHalt) leaps out of its way when it starts, as the men of a roadblock do
## (BlockMen, by the same rule: BlockSteps.way_out). Before, only a roadblock's men did, and only
## while one of them was out: a crew that had got out round him stood and was driven over. It lasts
## AFTER_TICKS past the moment he is away. No draws: a replay reproduces it.

const AFTER_TICKS: int = 90
const NEAR_M: float = 16.0
const FASTEST_MPS: float = 60.0

## Leaps so far (probe).
var leaps: int = 0
var _left: int = 0
var _was: Vector2 = Vector2.INF
## Slot -> the way he is leaping: he does not turn round in the middle of it.
var _leaping: Dictionary[int, Vector2] = {}


## Once a tick, before the sim's step. `holds`: they have his car in their sights; `men`: a
## roadblock's, who see to every officer near him while one of them is out (null: none).
func step(sim: CitySimBackend, holds: bool, rivet: Vector2, men: BlockMen) -> void:
	_left = AFTER_TICKS if holds else maxi(_left - 1, 0)
	var vel: Vector2 = Vector2.ZERO if _was == Vector2.INF else (rivet - _was) / SimClock.TICK_DT
	_was = rivet
	if _left == 0 or vel.length() > FASTEST_MPS or (men != null and not men.men().is_empty()):
		_leaping.clear()
		return
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		var fell: bool = int(snap[r + 2]) in [SimConst.M_DEAD, SimConst.M_DOWN]
		if int(snap[r + 1]) == SimConst.K_COP and not fell and p.distance_to(rivet) <= NEAR_M:
			_mind(sim, snap, int(snap[r]), [p, rivet, vel])


func _mind(sim: CitySimBackend, snap: PackedFloat64Array, slot: int, who: Array[Vector2]) -> void:
	var on: Vector2 = _leaping.get(slot, Vector2.ZERO)
	var to: Vector2 = BlockSteps.way_out(sim, snap, [who[0], who[1], who[2], on])
	if to == Vector2.INF:
		@warning_ignore("return_value_discarded")
		_leaping.erase(slot)
		return
	sim.get_out(slot, to.x, to.y, 0.0)
	leaps += 0 if _leaping.has(slot) else 1
	_leaping[slot] = to - who[0]
