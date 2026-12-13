class_name CarPinInput
extends InputSource
## n39 vehicles round 4 (dev): the stick of pin_probe. The car reel's `pit` take (a steady 16 m/s
## west at wanted level 2, then the handbrake: the PIT, the pin, the crew), and once a crew has been
## out for a second, the player's answer (`then`):
##   stay     sit in the pinned car (the before of the answer: what happens if he does nothing)
##   out      key 1 (get out), then run at the nearest standing officer: the tackle knocks him down
##   reverse  drive out: with the cruisers ahead of the nose, full reverse for 1.5 s first; then
##            drive off away from them (straight on along the nose when they are behind)

const ACT_AFTER: int = 60
const REVERSE_TICKS: int = 90
const AWAY_M: float = 60.0
const PICK_M: float = 25.0

var then: String = "stay"
var reel: CarReelInput
var service: VehicleService
var sim: CitySimBackend
## Tick the answer began (-1 before), the tick Rivet stood on foot (-1 while seated).
var acted_at: int = -1
var out_at: int = -1
var last_tick: int = 0
var _crew_tick: int = -1
var _away: Vector2 = Vector2.ZERO
var _back: bool = false


## `stop_x`: where the stick brakes to a stop (the reel's pit take: 800, after the PIT has thrown
## the car into the kerb; further east it stops on open road and the cruisers come to it).
func _init(p_service: VehicleService, p_sim: CitySimBackend, p_then: String, stop_x: float) -> void:
	service = p_service
	sim = p_sim
	then = p_then
	var steps: Array = CarReel.TAKES["pit"].duplicate(true)
	steps[0]["until"] = ["x_lt", stop_x]
	reel = CarReelInput.new(p_service, steps)


func sample(tick: int) -> TickInput:
	last_tick = tick
	var night: VehicleNight = service.night
	if _crew_tick < 0 and night != null and night.pursuit.crew.out > 0:
		_crew_tick = tick
	if _crew_tick < 0 or tick < _crew_tick + ACT_AFTER or then == "stay":
		return reel.sample(tick)
	if acted_at < 0:
		acted_at = tick
		_away = _escape_point()
	return _on_foot(tick) if then == "out" else _reverse(tick)


func _on_foot(tick: int) -> TickInput:
	if service.driving != null:
		var press: bool = tick == acted_at
		return TickInput.new((1 << VehicleService.BIT_USE) if press else 0)
	if out_at < 0:
		out_at = tick
	var me: Vector2 = service.world.player_pos()
	var cop: Vector2 = nearest_cop(sim.snapshot(), me, PICK_M)
	if cop == Vector2.INF:
		return TickInput.new()
	var dir: Vector2 = (cop - me).normalized()
	return TickInput.new(0, _axis(dir.x), _axis(dir.y))


func _reverse(tick: int) -> TickInput:
	var car: VehicleBody = service.driving
	if car == null:
		return TickInput.new()
	if _back and tick < acted_at + REVERSE_TICKS:
		return TickInput.new(0, 0, TickInput.AXIS_MAX)
	var pilot: VehicleAutopilot = VehicleAutopilot.new()
	var st: Vector2 = pilot.steer_throttle(car, _away - car.pos, 99.0)
	return TickInput.new(0, _axis(st.x), _axis(-1.0))


## A point AWAY_M from the car, away from the parked cruisers' middle.
func _escape_point() -> Vector2:
	var car: VehicleBody = service.driving
	if car == null:
		return Vector2.ZERO
	var mid: Vector2 = Vector2.ZERO
	var n: int = 0
	for id: int in service.night.pursuit.crew.parked.keys():
		var b: VehicleBody = VehiclePursuit.body(service, id)
		if b != null:
			mid += b.pos
			n += 1
	var from: Vector2 = mid / float(n) if n > 0 else car.pos - car.head
	_back = (from - car.pos).dot(car.head) > 0.0  # the cruisers are ahead: back out first
	var away: Vector2 = (car.pos - from).normalized()
	return car.pos + (away if _back else car.head) * AWAY_M


## The nearest standing (not down, not dead) foot cop within `radius` of `at` in a sim snapshot.
static func nearest_cop(snap: PackedFloat64Array, at: Vector2, radius: float) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_d: float = radius
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var mode: int = int(snap[r + 2])
		if int(snap[r + 1]) != SimConst.K_COP or mode == SimConst.M_DOWN or mode == SimConst.M_DEAD:
			continue
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if p.distance_to(at) < best_d:
			best_d = p.distance_to(at)
			best = p
	return best


static func _axis(v: float) -> int:
	return clampi(roundi(v * TickInput.AXIS_MAX), -TickInput.AXIS_MAX, TickInput.AXIS_MAX)
