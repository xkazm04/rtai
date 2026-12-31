class_name FootHunt
extends RefCounted
## n45 (--foot-hunt-n45, sim, free roam only): the officers who hunt Rivet on foot come for him.
## An officer fires at him from 20 m, but the police only counted him as seen within 10 m
## (heat.json sight_m). So whoever stood between the two had him in sight, shot at him and still
## walked to and fro where he was last seen, five and six in a heap, and the wanted level fell.
## Now an officer who fires at him tells the others where he is, as long as one of them keeps him
## in sight within that reach: they come, and the level holds. Out of their sight nothing is new.
## And those the fight has no room for (RoamPocket takes six) stood wherever they had stopped, in
## one another and in the fighters: each steps to a free place of his own on the ring round Rivet.
## Deterministic: no draws.

const FLAG: String = "--foot-hunt-n45"
## An engaged officer fires within this (CitySimCops).
const FIRE_M: float = 20.0
## The longest an officer waits between two rounds is 2.4 s.
const TOLD_TICKS: int = 150
## SimConst's muzzle clock on the tick a round leaves.
const JUST_FIRED_S: float = 0.24
const PLACES_EVERY: int = 10
## An engaged officer stands once he is within 7 m; the ring he steps along.
const STAND_M: float = 7.3
const RING_M: Array[float] = [6.5, 5.4]
const STAND_MPS: float = 0.1
## Nearer than this to another officer he looks for a place, and takes one this clear.
const TIGHT_M: float = 0.9
const CLEAR_M: float = 1.6
const TURN_RAD: float = PI / 12.0
const TURNS: int = 9

## Where the fight's own officers stand (boot wires it; unset = there are none).
var fighters: Callable = Callable()
## Places given (probe and hash).
var placed: int = 0
var _told: int = 0


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## Once a tick after the sim's step: true while officers who fire at Rivet, wanted at `level` and on
## foot, know where he is.
func step(city: CitySystem, level: int, tick: int) -> bool:
	if level < 1 or city.body == null or not city.body.on:
		_told = 0
		return false
	var sim: CitySimBackend = city.sim
	var at: Vector2 = city.target
	var men: Array[PackedFloat64Array] = _men(sim.snapshot(), at)
	for m: PackedFloat64Array in men:
		if m[10] >= JUST_FIRED_S and sim.sight(m[4], m[5], at.x, at.y):
			_told = TOLD_TICKS
	if tick % PLACES_EVERY == 0:
		_place_one(sim, men, at)
	_told = maxi(0, _told - 1)
	return _told > 0 and sim.cop_sees(at.x, at.y, FIRE_M)


## The snapshot records of the officers on their feet within FIRE_M of `at`.
static func _men(snap: PackedFloat64Array, at: Vector2) -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) != SimConst.K_COP:
			continue
		if int(snap[r + 2]) in [SimConst.M_DEAD, SimConst.M_DOWN]:
			continue
		if Vector2(snap[r + 4], snap[r + 5]).distance_to(at) <= FIRE_M:
			out.append(snap.slice(r, r + SimConst.SNAP_STRIDE))
	return out


## The first officer who stands in another gets a place of his own.
func _place_one(sim: CitySimBackend, men: Array[PackedFloat64Array], at: Vector2) -> void:
	var taken: PackedVector2Array = PackedVector2Array()
	if fighters.is_valid():
		taken = fighters.call()
	for m: PackedFloat64Array in men:
		@warning_ignore("return_value_discarded")
		taken.append(Vector2(m[4], m[5]))
	for m: PackedFloat64Array in men:
		var p: Vector2 = Vector2(m[4], m[5])
		var stands: bool = m[8] < STAND_MPS and int(m[2]) == SimConst.M_WALK
		if not stands or p.distance_to(at) > STAND_M or _room(taken, p, true) >= TIGHT_M:
			continue
		var to: Vector2 = _free(sim, taken, p, at)
		if to != Vector2.INF:
			sim.get_out(int(m[0]), to.x, to.y, 0.0)
			placed += 1
			return


## The nearest free place to `p` on the ring round `at`, with `at` in sight; INF when there is none.
static func _free(
	sim: CitySimBackend, taken: PackedVector2Array, p: Vector2, at: Vector2
) -> Vector2:
	var from: float = (p - at).angle()
	for k: int in range(1, TURNS):
		for side: float in [1.0, -1.0]:
			for ring: float in RING_M:
				var to: Vector2 = at + Vector2.from_angle(from + side * k * TURN_RAD) * ring
				if _room(taken, to, false) >= CLEAR_M and _open(sim, p, to, at):
					return to
	return Vector2.INF


static func _open(sim: CitySimBackend, p: Vector2, to: Vector2, at: Vector2) -> bool:
	var cell: int = sim.cell_at(to.x, to.y)
	if cell == SimConst.C_VOID or cell >= SimConst.C_BUILD:
		return false
	return sim.sight(p.x, p.y, to.x, to.y) and sim.sight(to.x, to.y, at.x, at.y)


## Metres from `p` to the nearest of `taken`; `own`: `p` itself is one of them.
static func _room(taken: PackedVector2Array, p: Vector2, own: bool) -> float:
	var best: float = INF
	var skip: bool = own
	for q: Vector2 in taken:
		if skip and q.is_equal_approx(p):
			skip = false
			continue
		best = minf(best, p.distance_to(q))
	return best


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_told)
	out.put_32(placed)
