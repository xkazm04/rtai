class_name BlockMenTally
extends RefCounted
## What the officers at a roadblock do while Rivet goes by (dev, n45 block-men): read off the
## city's snapshot after every tick, so the game's own switches cannot colour it. A passage runs
## from the tick he comes within MET_M of a block's middle to the tick he is AWAY_M from it; every
## officer within ROUND_M of the block has a row in it (BlockManRow).

const MET_M: float = 12.0
const AWAY_M: float = 16.0
const ROUND_M: float = 10.0
const POSTED_M: float = 8.5
const JUMP_M: float = 1.5

## One row a passage.
var passages: Array[Dictionary] = []
## Blocks set in this chase, and officers posted at them.
var blocks: int = 0
var posted: int = 0
## A line a tick on the officers of the passage under way (`watch`: from, to).
var watch: Vector2i = Vector2i(-1, -1)
var lines: PackedStringArray = []
var _at: Array[Vector2] = []
var _posts: Array[Dictionary] = []
var _open: int = -1
var _men: Dictionary[int, BlockManRow] = {}
var _done: Array[Dictionary] = []
var _tick: int = 0
var _ticks: int = 0
var _in_mps: float = 0.0
var _slowest: float = 0.0
var _hp: float = 0.0
## The car as last seen, and what it had lost by then: a wreck is no longer driven.
var _car: VehicleBody = null


func see(tick: int, city: CitySystem, block: CityRoadblock, svc: VehicleService) -> void:
	var cops: Dictionary[int, PackedFloat64Array] = _cops(city.sim.snapshot())
	_new_block(cops, block)
	_keep_posts(cops)
	var car: VehicleBody = svc.driving
	if _open >= 0 and (car == null or car.pos.distance_to(_at[_open]) > AWAY_M):
		close(car)
	if car == null:
		return
	if _open < 0:
		_begin(tick, car)
	if _open < 0:
		return
	_ticks += 1
	_car = car
	_slowest = minf(_slowest, car.speed())
	for slot: int in cops:
		var r: PackedFloat64Array = cops[slot]
		var p: Vector2 = Vector2(r[4], r[5])
		if _men.has(slot) and p.distance_to(_men[slot].pos) > JUMP_M:
			_shut(slot)
		if not _men.has(slot) and p.distance_to(_at[_open]) <= ROUND_M:
			_men[slot] = BlockManRow.new(slot, _posts[_open].has(slot), p)
		if _men.has(slot):
			_men[slot].see(r, city.sim, car)
			_say(tick, slot, r, car)


## Ends the passage under way.
func close(car: VehicleBody) -> void:
	if _open < 0:
		return
	for slot: int in _men.keys():
		_shut(slot)
	var row: Dictionary = {"tick": _tick, "block": _open, "ticks": _ticks}
	row.merge({"at": [_at[_open].x, _at[_open].y], "v": snappedf(_in_mps, 0.1)})
	row["hp"] = snappedf(_car.hp_lost - _hp, 0.1)
	row["ended"] = car == null
	row["slowest"] = snappedf(_slowest, 0.1)
	row["men"] = _done
	passages.append(row)
	_done = []
	_open = -1


func _begin(tick: int, car: VehicleBody) -> void:
	for k: int in range(_at.size() - 1, -1, -1):
		if car.pos.distance_to(_at[k]) <= MET_M:
			_open = k
			_tick = tick
			_ticks = 0
			_hp = car.hp_lost
			_in_mps = car.speed()
			_slowest = _in_mps
			return


func _new_block(cops: Dictionary[int, PackedFloat64Array], block: CityRoadblock) -> void:
	if block.placed <= 0 or (blocks > 0 and _at[-1] == block.at):
		return
	blocks += 1
	_at.append(block.at)
	var men: Dictionary[int, Vector2] = {}
	for slot: int in cops:
		var p: Vector2 = Vector2(cops[slot][4], cops[slot][5])
		if p.distance_to(block.at) <= POSTED_M:
			men[slot] = p
	posted += men.size()
	_posts.append(men)


## Follows the posted officers, so that a slot used again is not one of them.
func _keep_posts(cops: Dictionary[int, PackedFloat64Array]) -> void:
	for men: Dictionary[int, Vector2] in _posts:
		for slot: int in men.keys():
			var p: Vector2 = Vector2.INF
			if cops.has(slot):
				p = Vector2(cops[slot][4], cops[slot][5])
			if p.distance_to(men[slot]) > JUMP_M:
				@warning_ignore("return_value_discarded")
				men.erase(slot)
			else:
				men[slot] = p


func _shut(slot: int) -> void:
	_done.append(_men[slot].to_dict())
	@warning_ignore("return_value_discarded")
	_men.erase(slot)


func _say(tick: int, slot: int, r: PackedFloat64Array, car: VehicleBody) -> void:
	if tick < watch.x or tick > watch.y:
		return
	var way: Array = [tick, slot, int(r[2]), r[4], r[5], r[6], r[7], r[8], r[10], r[11]]
	way.append_array([car.pos.x, car.pos.y, car.speed()])
	var line: String = "%d cop %d m%d %.2f,%.2f h %.2f,%.2f v %.1f t1 %.2f t2 %.2f | %.1f,%.1f %.1f"
	@warning_ignore("return_value_discarded")
	lines.append(line % way)


static func _cops(snap: PackedFloat64Array) -> Dictionary[int, PackedFloat64Array]:
	var out: Dictionary[int, PackedFloat64Array] = {}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) == SimConst.K_COP:
			out[int(snap[r])] = snap.slice(r, r + SimConst.SNAP_STRIDE)
	return out
