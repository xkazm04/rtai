class_name VehicleSirenBed
extends Node
## Night n39 (CarsN39.on()): the wanted level's siren bed (`siren_loop`, AudioHooks) follows the
## hunting cruisers instead of standing at one level: it swells as the nearest comes within
## NEAR_M of the listener, falls to FAR_DB beyond FAR_M (or with no cruiser hunting: the
## city's sirens somewhere), and rises and falls in pitch with how fast that cruiser closes (a
## Doppler of PITCH_PER_MPS, capped). Render only: reads the cars after the step, writes only
## the audio loops; with the flag off it is never mounted and the bed is the base's.

const BED: StringName = &"siren_loop"
const NEAR_M: float = 20.0
const FAR_M: float = 120.0
const FAR_DB: float = -10.0
const PITCH_PER_MPS: float = 0.004
const PITCH_CAP: float = 0.08
## Per-frame smoothing of the closing speed (the bed's level has its own fade in AudioLoops).
const SMOOTH: float = 0.15
## A closing speed above this is the nearest cruiser changing, not one driving: held to it.
const MAX_MPS: float = 40.0

var vehicles: VehicleService = null
var audio: AudioService = null
## The wanted level's own trim (AudioHooks: SIREN_TRIM_DB_PER_STAR a star from three).
var level: int = 0
var closing_mps: float = 0.0
var _was_d: float = -1.0


## Under the flag, a bed for `service`'s siren that follows `svc`'s hunting cruisers.
static func mount(service: AudioService, svc: VehicleService, events: EventBus) -> void:
	if not CarsN39.on() or service == null or svc == null:
		return
	var bed: VehicleSirenBed = VehicleSirenBed.new()
	bed.vehicles = svc
	bed.audio = service
	@warning_ignore("return_value_discarded")
	events.wanted_changed.connect(func(l: int) -> void: bed.level = l)
	service.add_child(bed)


## The bed's trim (dB) with the nearest hunting cruiser `d` m away (d < 0: none hunting).
static func trim_db(d: float) -> float:
	if d < 0.0:
		return FAR_DB
	return lerpf(0.0, FAR_DB, clampf((d - NEAR_M) / (FAR_M - NEAR_M), 0.0, 1.0))


## The bed's pitch while the nearest cruiser closes at `mps` (negative: it falls behind).
static func pitch_for(mps: float) -> float:
	return 1.0 + clampf(mps * PITCH_PER_MPS, -PITCH_CAP, PITCH_CAP)


## Metres from `at` to the nearest hunting (or crewed, strobing) cruiser of `svc`; -1: none.
static func nearest_m(svc: VehicleService, at: Vector2) -> float:
	var pu: VehiclePursuit = svc.night.pursuit if svc.night != null else null
	if pu == null:
		return -1.0
	var best: float = -1.0
	for b: VehicleBody in svc.cars:
		if b.state == VehicleBody.State.WRECK:
			continue
		if not (pu.cursor.has(b.id) or pu.crew.parked.has(b.id)):
			continue
		var d: float = b.pos.distance_to(at)
		if best < 0.0 or d < best:
			best = d
	return best


func _process(_delta: float) -> void:
	var frame_s: float = audio.frame_s
	if level <= 0 or frame_s <= 0.0 or not audio.listener_fn.is_valid():
		_was_d = -1.0
		closing_mps = 0.0
		return
	var at: Vector2 = audio.listener_fn.call()
	var d: float = nearest_m(vehicles, at)
	var mps: float = 0.0 if d < 0.0 or _was_d < 0.0 else (_was_d - d) / frame_s
	mps = clampf(mps, -MAX_MPS, MAX_MPS)
	_was_d = d
	closing_mps = lerpf(closing_mps, mps, SMOOTH)
	var star: float = float(level - 3) * AudioHooks.SIREN_TRIM_DB_PER_STAR
	audio.loops.set_on(BED, true, star + trim_db(d))
	audio.loops.set_pitch(BED, pitch_for(closing_mps))
