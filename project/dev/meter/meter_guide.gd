class_name MeterGuide
extends RefCounted
## View-only braking advice. Show the choice with both fares from the start.
## Hold the brake cue through deceleration until the cab reaches the stop.

enum Cue { DRIVE, BRAKE, EXIT, WIDE, MISSED, JAM, FUSE, FOOT }

## At full acceleration, allow a little under four tenths between seeing and braking.
const NOTICE_S: float = 0.38
const STALLED_TICKS: int = 75
const SLOW: float = 0.8

var cue: Cue = Cue.DRIVE
var _leg: bool = false
var _last: int = -1
var _stalled: int = 0
var _stuck_at: Vector2


## Screen steering brakes against the current heading. At least one cardinal key
## is more than 110 degrees behind the nose, even for an oblique approach.
static func screen_brake(heading: Vector2) -> StringName:
	if absf(heading.x) >= absf(heading.y):
		return &"move_right" if heading.x < 0 else &"move_left"
	return &"move_down" if heading.y < 0 else &"move_up"


## Project a brief continued acceleration and then a full brake along the approach.
## The driver's real speed and the handling profile decide the warning distance.
static func stopping_m(car: VehicleBody) -> float:
	var p: VehicleProfile = car.profile
	var v: float = car.speed()
	var accel: float = p.accel * (1.0 - 0.5 * v / p.vmax)
	var end: float = minf(p.vmax, v + accel * NOTICE_S)
	return (v + end) * 0.5 * NOTICE_S + end * end / (2.0 * p.brake)


func update(trip: CabMeter, seated: bool) -> void:
	if _last == trip.left:
		return
	var elapsed: int = 1 if _last < 0 else maxi(1, _last - trip.left)
	_last = trip.left
	if trip.doubled != _leg:
		_leg = trip.doubled
		cue = Cue.DRIVE
	var cab: VehicleBody = trip.cab
	var slow: bool = cab.speed() <= SLOW
	var stuck: bool = (
		seated and not trip.reached and slow and (cab.hp_lost > 0.0 or cab.speed() > 0.02)
	)
	if cue == Cue.JAM and cab.speed() < 3.5 and cab.pos.distance_to(_stuck_at) < 2.0:
		stuck = true  # A single rebound is not a departure.
	_stalled = _stalled + elapsed if stuck else 0
	if not seated or trip.loose:
		cue = Cue.FOOT
	elif cab.fire_t >= 0.0:
		cue = Cue.FUSE
	elif trip.reached:
		cue = Cue.EXIT
	elif _stalled >= STALLED_TICKS:
		if cue != Cue.JAM:
			_stuck_at = cab.pos
		cue = Cue.JAM
	else:
		cue = _approach(trip, slow)


func _approach(trip: CabMeter, slow: bool) -> Cue:
	var car: VehicleBody = trip.cab
	var offset: Vector2 = trip.stop() - car.pos
	var closing: bool = car.vel.dot(offset) > 0
	if not closing and car.pos.x < trip.stop().x:
		return Cue.MISSED
	# A queue can bounce across zero closing speed or the crawl threshold.
	# Keep a near miss visible until the cab leaves or earns a stronger prompt.
	var near: bool = offset.length() <= trip.gate_m * 1.65
	var resume: Cue = Cue.WIDE if near and cue == Cue.WIDE else Cue.DRIVE
	if not slow and (not closing or car.vel.dot(car.head) <= 0.0):
		return resume
	if slow:
		return Cue.WIDE if near else Cue.DRIVE
	var along: float = car.vel.normalized().dot(offset)
	var across: float = absf(car.vel.normalized().cross(offset))
	if across > trip.gate_m:
		return Cue.WIDE if offset.length() <= trip.gate_m * 1.65 + stopping_m(car) else Cue.DRIVE
	return Cue.BRAKE if cue == Cue.BRAKE or along <= stopping_m(car) else resume
