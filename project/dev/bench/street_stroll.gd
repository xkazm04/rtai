class_name StreetStroll
extends InputSource
## On foot for dev/bench/city_frames: east, south, west and north by turns, four seconds each.
## On each tick of `strikes` everybody within 30 m is struck dead, two in three, as a car does it,
## or thrown into flight; then a crowd is set in his way and he sprints for the rest of the leg:
## those he runs into go down.

const LEGS: Array[Vector2i] = [
	Vector2i(127, 0), Vector2i(0, 127), Vector2i(-127, 0), Vector2i(0, -127)
]
const LEG_TICKS: int = 240
const REACH_M: float = 30.0
const BLOW: float = 9.0
const CROWD: int = 24

var strikes: Array[int] = []
var city: CitySystem = null
var _sprint: int = 1 << PlayerActions.shipped().bit(&"sprint")


func sample(tick: int) -> TickInput:
	var leg: Vector2i = LEGS[floori(tick / float(LEG_TICKS)) % LEGS.size()]
	var hit: bool = false
	for at: int in strikes:
		hit = hit or (tick >= at and tick - at < LEG_TICKS)
	if strikes.has(tick):
		_strike()
		_crowd(Vector2(leg).normalized())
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
