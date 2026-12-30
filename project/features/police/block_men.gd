class_name BlockMen
extends RefCounted
## n45 (--block-men-n45, sim, free roam only): the officers of a roadblock set against Rivet's car.
## Before, they were posted on the pavement with no order at all and strolled off along it, their
## backs to him, while he drove past. Now they wait in the two cruisers. When he is OUT_S away, or
## within OUT_M, one gets out of each on the side away from him, as every police crew does (M_OUT),
## stands behind his car, holds his pistol at him (M_AIM, heat.json city.cop_tell_s) and fires; he,
## and any other officer by then on foot there, leaps out of the way of Rivet's car (`BlockSteps`),
## and once it is past he runs after it, as an engaged officer does. As many officers as before,
## their rounds as far apart as before.
## Deterministic: no draws.

const FLAG: String = "--block-men-n45"
const ART_COP: int = 7
const COP_MPS: float = 3.4
const OUT_S: float = 1.5
const OUT_M: float = 14.0
const SEE_M: float = 40.0
## Where he stands: this far off his cruiser's middle line (it is 2.1 m wide).
const PLACE_M: float = 2.4
## The part of a new officer's second before his first round that he spends getting out: he aims
## when he stands there, and the round leaves a second after the door opened, as any crew's.
const LATE_S: float = 0.5
const BLOCK_M: float = 6.0
const SAME_M: float = 1.5
const REST_MPS: float = 0.3
const FASTEST_MPS: float = 60.0

## Officers let out so far, and the leaps out of his way (probe and hash).
var out: int = 0
var leaps: int = 0
## The city's police tune as it is while nobody is out, and as it is while they aim.
var _tune: PackedFloat64Array
var _aim_tune: PackedFloat64Array
var _waiting: Array[Vector2] = []
## Slot -> where he was.
var _men: Dictionary[int, Vector2] = {}
## Slot -> the way he is leaping: he does not turn round in the middle of it.
var _leaping: Dictionary[int, Vector2] = {}
var _was: Vector2 = Vector2.INF
var _aiming: bool = false


## `tune`: the sim's police tune in force; `aim`: seconds an officer aims, and holds still, before
## a round.
func _init(tune: PackedFloat64Array, aim: Vector2) -> void:
	_tune = tune.duplicate()
	_aim_tune = tune.duplicate()
	if tune.size() > SimConst.PT_LOCK_S and tune[SimConst.PT_TELL_S] <= 0.0:
		_aim_tune[SimConst.PT_TELL_S] = aim.x
		_aim_tune[SimConst.PT_LOCK_S] = aim.y


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## A block stands at `at`: its cruisers keep their officers.
func wait_in(sim: CitySimBackend, at: Vector2) -> void:
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in BlockSteps.cars(snap):
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if int(snap[r + 1]) == SimConst.K_PCAR and _rests(snap, r) and p.distance_to(at) < BLOCK_M:
			_waiting.append(p)


## Once a tick, before the sim's step: Rivet is at `rivet`, at wanted `level`.
func step(sim: CitySimBackend, level: int, rivet: Vector2) -> void:
	var vel: Vector2 = Vector2.ZERO if _was == Vector2.INF else (rivet - _was) / SimClock.TICK_DT
	_was = rivet
	if vel.length() > FASTEST_MPS:
		vel = Vector2.ZERO  # he woke somewhere else
	if level <= 0:
		_waiting.clear()
		_let_go(sim)
		return
	for k: int in range(_waiting.size() - 1, -1, -1):
		if _comes(sim, _waiting[k], rivet, vel):
			_get_out(sim, _waiting[k], rivet)
			_waiting.remove_at(k)
	if not _men.is_empty():
		_mind(sim, rivet, vel)


## The police tune this holds the sim to now.
func tune_now() -> PackedFloat64Array:
	return _aim_tune if _aiming else _tune


func men() -> Array[int]:
	return _men.keys()


## True when Rivet will be at the cruiser at `car` in OUT_S as he goes now, or is near it, in sight.
static func _comes(sim: CitySimBackend, car: Vector2, rivet: Vector2, vel: Vector2) -> bool:
	var to: Vector2 = car - rivet
	var d: float = to.length()
	if d > SEE_M:
		return false
	var closing: float = vel.dot(to / maxf(d, 0.01))
	return (d < OUT_M or d < closing * OUT_S) and sim.sight(car.x, car.y, rivet.x, rivet.y)


## The officer of the cruiser at `car` gets out on the side away from Rivet. Nobody does when the
## car has gone, or Rivet's has moved it.
func _get_out(sim: CitySimBackend, car: Vector2, rivet: Vector2) -> void:
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in BlockSteps.cars(snap):
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if int(snap[r + 1]) != SimConst.K_PCAR or p.distance_to(car) > 0.5 or not _rests(snap, r):
			continue
		var head: Vector2 = Vector2(snap[r + 6], snap[r + 7])
		var side: Vector2 = head.orthogonal()
		side = -side if side.dot(rivet - p) > 0.0 else side
		var door: Vector2 = p + head * SimConst.CREW_FRONT_M
		var from: Vector2 = door + side * SimConst.CREW_SEAT_M
		var to: Vector2 = door + side * PLACE_M
		var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED | SimConst.F_CREW
		var spec: Array = [SimConst.K_COP, from.x, from.y, side.x, side.y, ART_COP, fl, COP_MPS]
		var slot: int = sim.spawn(PackedFloat64Array(spec + [0.0, 0.0]))
		if slot < 0:
			return
		sim.get_out(slot, to.x, to.y, LATE_S)
		if not _aiming:
			sim.set_police(_aim_tune)
			_aiming = true
		_men[slot] = from
		out += 1
		return


## While somebody is out: every officer Rivet is about to run over leaps aside. The block's own men
## whom he has left, or who fell, are the city's again.
func _mind(sim: CitySimBackend, rivet: Vector2, vel: Vector2) -> void:
	var snap: PackedFloat64Array = sim.snapshot()
	var still: Dictionary[int, Vector2] = {}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var slot: int = int(snap[r])
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		var fell: bool = int(snap[r + 2]) in [SimConst.M_DEAD, SimConst.M_DOWN]
		if int(snap[r + 1]) != SimConst.K_COP or fell or p.distance_to(rivet) > SEE_M:
			continue
		if _men.has(slot) and p.distance_to(_men[slot]) <= SAME_M:
			still[slot] = p
		var to: Vector2 = BlockSteps.way_out(
			sim, snap, [p, rivet, vel, _leaping.get(slot, Vector2.ZERO)]
		)
		if to != Vector2.INF:
			sim.get_out(slot, to.x, to.y, 0.0)
			leaps += 0 if _leaping.has(slot) else 1
			_leaping[slot] = to - p
			continue
		@warning_ignore("return_value_discarded")
		_leaping.erase(slot)
		to = BlockSteps.after(sim, snap, r, [p, rivet, vel]) if still.has(slot) else Vector2.INF
		if to != Vector2.INF:
			sim.get_out(slot, to.x, to.y, 0.0)
	_men = still
	if _men.is_empty():
		_let_go(sim)


func _let_go(sim: CitySimBackend) -> void:
	if _aiming:
		sim.set_police(_tune)
		_aiming = false
	_men.clear()
	_leaping.clear()


static func _rests(snap: PackedFloat64Array, r: int) -> bool:
	return snap[r + 8] < REST_MPS


func write_state(to: StreamPeerBuffer) -> void:
	for n: int in [out, leaps, _waiting.size(), _men.size()]:
		to.put_32(n)
