class_name VehicleControls
extends RefCounted
## The tick input decoded into one service car's controls (split out of VehicleService, w07 VC-01):
## car-relative, the stick's y is the throttle (up = forward), its x the steer, BIT_HANDBRAKE the
## handbrake. Every car but the one Rivet drives holds still on its handbrake. read() fills the
## three fields; after_step() runs per car after its step.
## w07 VC-10: under `--car-steer=screen` the stick is the wanted heading on screen: the steer from
## the cross and dot of the heading and the stick (no trig: replays stay bit-stable), the throttle
## from the stick's length, brake then reverse when the stick points more than 110 degrees behind.
## A `tight` handling preset bumps on kerbs in after_step (kerb-side asphalt onto the walk).

const STEER_FLAG: String = "--car-steer"
## Stick shorter than this (0..1) is released.
const DEAD_ZONE: float = 0.2
## cos(110 degrees): a stick further behind the nose brakes, then reverses.
const BACK_DOT: float = -0.342
const SCREEN_GAIN: float = 2.0

## A menu mode's `--car-steer` (the DamageResist.mode pattern); "" reads the flag.
static var override: String = ""

var throttle: float = 0.0
var steer: float = 0.0
var handbrake: bool = true
## Kerb bumps so far (the tight preset), and each car's last ground cell code.
var bumps: int = 0
var _ground: Dictionary[int, int] = {}


static func screen_on() -> bool:
	var v: String = override if override != "" else LaunchArgs.value(STEER_FLAG)
	return v == "screen"


## The controls of `car` this tick; `mine` = Rivet drives it (and no door animation holds it).
func read(input: TickInput, car: VehicleBody, _world: VehicleWorld, mine: bool) -> void:
	if not mine:
		throttle = 0.0
		steer = 0.0
		handbrake = true
		return
	var axis: Vector2 = Vector2(input.move_x, input.move_y) / TickInput.AXIS_MAX
	handbrake = input.is_pressed(VehicleService.BIT_HANDBRAKE)
	if screen_on():
		_screen(axis, car.head)
		return
	throttle = -axis.y
	steer = axis.x


## Screen steering: the stick is the heading wanted.
func _screen(axis: Vector2, head: Vector2) -> void:
	var length: float = axis.length()
	if length < DEAD_ZONE:
		throttle = 0.0
		steer = 0.0
		return
	var d: Vector2 = axis / length
	var dot: float = head.dot(d)
	var cross: float = head.cross(d)
	if dot < BACK_DOT:
		throttle = -minf(length, 1.0)
		steer = 0.0
		return
	throttle = minf(length, 1.0)
	steer = clampf(cross * SCREEN_GAIN, -1.0, 1.0) if dot > 0.0 else (1.0 if cross >= 0.0 else -1.0)


## After `car` stepped and collided this tick: the tight preset's kerb bump.
func after_step(car: VehicleBody, world: VehicleWorld) -> void:
	var tu: VehicleTuning = VehicleTuning.active()
	if not tu.kerb_bump:
		return
	var now: int = world.surface(car.pos.x, car.pos.y)
	var was: int = _ground.get(car.id, now)
	_ground[car.id] = now
	if was == SimConst.C_PARK and now == SimConst.C_WALK and car.speed() > tu.kerb_bump_mps:
		car.vel *= tu.kerb_bump_k
		bumps += 1
