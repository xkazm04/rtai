class_name VehicleControls
extends RefCounted
## The tick input decoded into one service car's controls (split out of VehicleService, w07 VC-01):
## car-relative, the stick's y is the throttle (up = forward), its x the steer, BIT_HANDBRAKE the
## handbrake. Every car but the one Rivet drives holds still on its handbrake. read() fills the
## three fields; after_step() runs per car after its step (lane B's kerb bump lands there).

var throttle: float = 0.0
var steer: float = 0.0
var handbrake: bool = true


## The controls of `car` this tick; `mine` = Rivet drives it (and no door animation holds it).
func read(input: TickInput, _car: VehicleBody, _world: VehicleWorld, mine: bool) -> void:
	if not mine:
		throttle = 0.0
		steer = 0.0
		handbrake = true
		return
	var axis: Vector2 = Vector2(input.move_x, input.move_y) / TickInput.AXIS_MAX
	throttle = -axis.y
	steer = axis.x
	handbrake = input.is_pressed(VehicleService.BIT_HANDBRAKE)


## After `car` stepped and collided this tick: nothing yet.
func after_step(_car: VehicleBody, _world: VehicleWorld) -> void:
	pass
