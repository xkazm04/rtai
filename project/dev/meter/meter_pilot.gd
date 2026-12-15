class_name MeterPilot
extends InputSource
## Scripted controls for the four takes. Collision, fuse, ejection and the walk all run live.

var meter: CabMeter
var take: String
var wait: int = 0


func _init(trip: CabMeter, mode: String) -> void:
	meter = trip
	take = mode


func sample(tick: int) -> TickInput:
	if meter.result != CabMeter.Result.LIVE or tick < 30:
		return TickInput.new()
	if meter.stage.service.driving == null:
		if take == "loss" or meter.depositing > 0:
			return TickInput.new()
		var to: Vector2 = meter.stop() - meter.stage.arena.rivet.pos
		var stick: Vector2 = to.normalized() * TickInput.AXIS_MAX
		return TickInput.new(
			1 << meter.stage.pilot.actions.bit(&"sprint"), roundi(stick.x), roundi(stick.y)
		)
	return _taxi(meter.cab)


func _taxi(cab: VehicleBody) -> TickInput:
	var wreck: bool = take in ["salvage", "loss"]
	if wreck and cab.fire_t >= 0.0:
		return TickInput.new(1 << VehicleService.BIT_HANDBRAKE)
	var dest: Vector2 = meter.second if take == "double" else meter.first
	var gap: float = cab.pos.x - dest.x
	var speed: float = cab.speed()
	if not wreck and gap <= 3.8 + speed * speed / (2.0 * cab.profile.brake):
		if speed > 0.4:
			return _drive(-1)
		wait += 1
		return TickInput.new((1 << VehicleService.BIT_USE) if wait == 28 else 0)
	return _drive(1)


func _drive(direction: int) -> TickInput:
	var throttle: int = -direction * TickInput.AXIS_MAX
	return (
		TickInput.new(0, throttle, 0)
		if VehicleControls.screen_on()
		else TickInput.new(0, 0, throttle)
	)
