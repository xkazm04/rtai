class_name CarEscapeDriver
extends InputSource
## A test driver that escapes like a person (dev; a seeded stick for dev/n39_vehicles/
## chase_probe): it drives the streets it finds on the tile map (CarEscapeNav), flat out on the
## straights, brakes late for a corner (its own late metres, and a misjudged corner now and
## then), cuts the corner across the centre line, takes some corners on the handbrake, floors
## it through others (a slide), pulls round traffic it reads late, backs out when it is stuck,
## and answers the police cars on its tail (CarEscapeThreat: brake-check, dodge, ram). Every
## draw comes from its own seeded generator; nothing here is sim state. careful() turns it into
## the careful profile (round 4): a person on BotHand's `average` hand who keeps to 20 m/s.

const HOLD_TICKS: int = 45
const VMAX: float = 29.0
## The careful profile (careful()): its top speed, braking estimate and corner habits.
const CAREFUL_VMAX: float = 20.0
const CAREFUL_BRAKE_G: float = 7.5
const TURN_IN_M: float = 7.5
const V_RIGHT: float = 10.0
const V_LEFT: float = 13.0
const V_HANDBRAKE: float = 17.0
const EXIT_TICKS: int = 50
const STUCK_TICKS: int = 50
const BACK_TICKS: int = 45
const LOOK_EVERY: int = 9
const END_BRAKE_M: float = 26.0
const V_STRIP: float = 11.0

var service: VehicleService = null
var nav: CarEscapeNav = null
var threat: CarEscapeThreat = null
var tally: CarChaseTally = null
## Called once at its tick (the probe raises the heat with it).
var at_tick: Dictionary[int, Callable] = {}
## The driver's habits, drawn once from the seed.
var late_m: float = 2.0
var brake_g: float = 11.0
var mistake: float = 0.12
var handbrake_share: float = 0.35
var floor_share: float = 0.3
var vmax: float = VMAX
var last_tick: int = 0
## Logs the road sense and the stick every quarter second (--chase-trace=on).
var trace: bool = false
var _rng: RandomNumberGenerator = null
var _corner_late: float = 0.0
var _corner_hb: bool = false
var _corner_floor: bool = false
var _drawn_for: Vector2 = Vector2.INF
var _exit: int = 0
var _hb_turn: bool = false
var _lanes: CarEscapeLanes = null
var _slow: int = 0
var _back: int = 0
var _last_steer: float = 0.0


## `rng`: the driver's own stream of the world's registry (the master seed draws its habits).
func _init(svc: VehicleService, sim: CitySimBackend, rng: RandomNumberGenerator) -> void:
	service = svc
	_rng = rng
	nav = CarEscapeNav.new(sim, _rng)
	_lanes = CarEscapeLanes.new(svc, nav)
	threat = CarEscapeThreat.new(_rng)
	threat.react = _rng.randi_range(9, 16)
	late_m = _rng.randf_range(0.0, 4.0)
	brake_g = _rng.randf_range(9.5, 13.0)
	handbrake_share = _rng.randf_range(0.15, 0.6)
	floor_share = _rng.randf_range(0.1, 0.45)


## The careful profile: no late braking, a gentle braking estimate (it brakes early), almost no
## handbrake or flat-out corners, few misjudged ones, a 20 m/s cap; it reads the police on its
## tail as `hand` does (BotHand: its reaction plus half its spread, and its read chance).
func careful(hand: BotHand) -> void:
	vmax = CAREFUL_VMAX
	late_m = 0.0
	brake_g = CAREFUL_BRAKE_G
	handbrake_share = 0.05
	floor_share = 0.0
	mistake = 0.04
	threat.react = hand.reaction_ticks + floori(hand.reaction_spread_ticks / 2.0)
	threat.miss = 1.0 - hand.read_chance


func sample(tick: int) -> TickInput:
	last_tick = tick
	if at_tick.has(tick):
		at_tick[tick].call()
	var car: VehicleBody = service.driving
	if tally != null:
		tally.observe(tick, service, threat)
	if car == null or tick < HOLD_TICKS:
		return TickInput.new()
	if tick == HOLD_TICKS:
		nav.start(car.pos, car.head)
	threat.see(car, service, tick)
	var stick: Vector2 = threat.apply(_drive(car, tick))
	if tally != null:
		var did: Array = [_lanes.free, _lanes.off, nav.dir, stick.x, stick.y]
		tally.note = "free %.1f off %.1f dir %d st %.1f gas %.1f" % did
	if trace and tick % 15 == 0:
		var j: Vector2 = nav.junction.round() if nav.junction != Vector2.INF else Vector2.ZERO
		var seen: Array = [tick, car.pos.round(), car.speed(), nav.dir, nav.next_dir, j]
		Log.info("escape", "t %d at %s v %.1f dir %d->%d j %s | " % seen + tally.note)
	_last_steer = stick.x if absf(stick.x) > 0.3 else _last_steer
	var buttons: int = (1 << VehicleService.BIT_HANDBRAKE) if _hb_turn else 0
	return TickInput.new(buttons, _axis(stick.x), _axis(-stick.y))


## (steer, gas) for this tick; sets _hb_turn.
func _drive(car: VehicleBody, tick: int) -> Vector2:
	_hb_turn = false
	if _back > 0:  # backing out of a stop: the wheel the other way
		_back -= 1
		return Vector2(-signf(_last_steer), -1.0)
	_slow = _slow + 1 if car.speed() < 0.8 else 0
	if _slow > STUCK_TICKS:
		_slow = 0
		_back = BACK_TICKS
	var v: float = car.vel.dot(car.head)
	nav.look(car.pos, threat.pressed())
	var d: float = nav.to_turn(car.pos)
	if nav.junction != Vector2.INF and nav.junction != _drawn_for:
		_draw_corner()
	if d < TURN_IN_M and nav.junction != Vector2.INF:
		var was: int = nav.dir
		nav.take_turn()
		if nav.dir != was:
			_exit = EXIT_TICKS
			_lanes.pick(car)
			_hb_turn = _corner_hb and v > V_LEFT
	elif nav.end_m < END_BRAKE_M:
		nav.turn_back()
		_exit = EXIT_TICKS
	_exit = maxi(0, _exit - 1)
	var facing: float = car.head.dot(CarEscapeNav.DIRS[nav.dir])
	if facing < 0.72 and car.speed() > 9.0 and (_corner_hb or facing < 0.0) and _exit > 0:
		_hb_turn = true  # the handbrake corner: held until the nose is round
	if tick % LOOK_EVERY == 0:
		_lanes.pick(car)
	var lookahead: float = clampf(5.0 + 0.45 * absf(v), 6.0, 16.0)
	var to: Vector2 = nav.lane_point(car.pos, lookahead, _lanes.off) - car.pos
	var cross: float = car.head.cross(to.normalized())
	var steer: float = clampf(cross * 3.0, -1.0, 1.0)
	if car.head.dot(to) < 0.0:
		steer = 1.0 if cross >= 0.0 else -1.0
	if _hb_turn:
		return Vector2(1.0 if cross >= 0.0 else -1.0, 0.0)
	return Vector2(steer, _gas(v, d, steer))


func _gas(v: float, d: float, steer: float) -> float:
	var want: float = vmax
	if nav.turning():
		var v_turn: float = V_RIGHT if nav.next_dir == (nav.dir + 1) % 4 else V_LEFT
		v_turn = V_HANDBRAKE if _corner_hb else v_turn
		var room: float = maxf(d - TURN_IN_M - _corner_late, 0.0)
		want = minf(want, sqrt(v_turn * v_turn + 2.0 * brake_g * room))
	if nav.end_m < 60.0:
		want = minf(want, sqrt(2.0 * brake_g * maxf(nav.end_m - END_BRAKE_M, 0.0)) + 9.0)
	if _lanes.blocked:
		want = minf(want, 6.0)
	elif _lanes.free < CarEscapeLanes.FREE_CAP:  # something ahead: no faster than it can stop for
		want = minf(want, 8.0 + (_lanes.free - CarEscapeLanes.BLOCKED_S) * brake_g)
	if _lanes.strip:
		want = minf(want, V_STRIP)
	var gas: float = clampf((want - v) * 0.6, -1.0, 1.0)
	if absf(steer) > 0.6 and v > 11.0 and not _corner_floor:
		gas = minf(gas, 0.4)
	return gas


## The habits of this corner: how late the brake comes, the handbrake, the floored exit.
func _draw_corner() -> void:
	_drawn_for = nav.junction
	_corner_late = late_m + (6.0 if _rng.randf() < mistake else 0.0)
	_corner_hb = _rng.randf() < handbrake_share
	_corner_floor = _rng.randf() < floor_share


static func _axis(v: float) -> int:
	return clampi(roundi(v * TickInput.AXIS_MAX), -TickInput.AXIS_MAX, TickInput.AXIS_MAX)
