class_name StreetStroll
extends InputSource
## On foot for dev/bench/city_frames: east, south, west and north by turns, four seconds each.
## On each tick of `strikes` everybody within 30 m is struck dead, two in three, as a car does it,
## or thrown into flight; then a crowd is set in his way and he sprints for the rest of the leg:
## those he runs into go down. On each tick of `bodies` five people round him and five a leg's walk
## ahead are struck dead at a walking pace: he goes away from the ones and up to the others.

const LEGS: Array[Vector2i] = [
	Vector2i(127, 0), Vector2i(0, 127), Vector2i(-127, 0), Vector2i(0, -127)
]
const LEG_TICKS: int = 240
const REACH_M: float = 30.0
const BLOW: float = 9.0
const CROWD: int = 24
const SET: int = 5
const SET_BEFORE: int = 40

var strikes: Array[int] = []
var bodies: Array[int] = []
## Turns the places and the blows of `bodies`, so that walks differ (the seed).
var turn: float = 0.0
var city: CitySystem = null
var _set: Array[int] = []
var _sprint: int = 1 << PlayerActions.shipped().bit(&"sprint")


func sample(tick: int) -> TickInput:
	var leg: Vector2i = LEGS[floori(tick / float(LEG_TICKS)) % LEGS.size()]
	var hit: bool = false
	for at: int in strikes:
		hit = hit or (tick >= at and tick - at < LEG_TICKS)
	if strikes.has(tick):
		_strike()
		_crowd(Vector2(leg).normalized())
	if bodies.has(tick + SET_BEFORE):
		_place(
			Vector2(LEGS[floori((tick + SET_BEFORE) / float(LEG_TICKS)) % LEGS.size()]).normalized()
		)
	if bodies.has(tick):
		for i: int in _set.size():
			var blow: Vector2 = Vector2.from_angle(turn + i * 2.4) * BLOW
			city.sim.strike(_set[i], blow.x, blow.y, true)
	return TickInput.new(_sprint if hit else 0, leg.x, leg.y)


func _strike() -> void:
	var snap: PackedFloat64Array = city.sim.snapshot()
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var away: Vector2 = Vector2(snap[r + 4], snap[r + 5]) - city.target
		var person: bool = int(snap[r + 1]) == SimConst.K_PED
		if person and int(snap[r + 2]) != SimConst.M_DEAD and away.length() < REACH_M:
			var blow: Vector2 = away.normalized() * BLOW
			city.sim.strike(int(snap[r]), blow.x, blow.y, int(snap[r]) % 3 != 0)
		r += SimConst.SNAP_STRIDE


## Rows of four across his way, from 5 m on.
func _crowd(way: Vector2) -> void:
	for i: int in CROWD:
		var side: float = (i % 4 - 1.5) * 0.8
		var at: Vector2 = (
			city.target + way * (5.0 + floorf(i / 4.0) * 1.2) + way.orthogonal() * side
		)
		var spec: Array = [SimConst.K_PED, at.x, at.y, way.y, way.x, i % 6, 0, 1.0, 0, 0]
		@warning_ignore("return_value_discarded")
		city.sim.spawn(PackedFloat64Array(spec))


## The people who die on the next tick of `bodies`: near ones first, so they are drawn as rigs.
func _place(way: Vector2) -> void:
	_set.clear()
	for i: int in SET * 2:
		var at: Vector2 = city.target + Vector2.from_angle(turn + i * TAU / SET) * (3.0 + i * 0.6)
		if i >= SET:
			at = (
				city.target
				+ way * (18.0 + (i - SET) * 1.5)
				+ way.orthogonal() * ((i % 3 - 1) * 2.0)
			)
		var spec: Array = [SimConst.K_PED, at.x, at.y, way.x, way.y, i % 6, 0, 0.1, 0, 0]
		_set.append(city.sim.spawn(PackedFloat64Array(spec)))
