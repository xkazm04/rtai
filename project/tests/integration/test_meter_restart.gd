extends GutTest

const Trip = preload("res://dev/meter/meter.gd")

var _actions: Array[StringName]


class RetryProbe:
	extends Trip
	var restarts: int = 0

	func _restart() -> void:
		restarts += 1


func test_accept_is_ignored_mid_ride_then_multiple_accepts_queue_one_restart() -> void:
	var ride: RetryProbe = autofree(RetryProbe.new())
	ride._trip = CabMeter.new()
	var press: InputEventAction = InputEventAction.new()
	press.action = &"ui_accept"
	press.pressed = true
	ride._unhandled_input(press)
	await get_tree().process_frame
	assert_eq(ride.restarts, 0)
	ride._trip.result = CabMeter.Result.EXPIRED
	for i: int in 3:
		ride._unhandled_input(press)
	await get_tree().process_frame
	assert_eq(ride.restarts, 1)


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)
	LaunchArgs.parse()


func test_switch_off_keeps_the_callers_bus() -> void:
	LaunchArgs.parse(["--n41=on", "--meter-n41=off"])
	var bus: EventBus = autofree(EventBus.new())
	var world: Trip = autofree(Trip.new())
	world.start(bus, Data, 2)
	assert_same(world.context().events, bus)


func test_two_fresh_rides_release_prior_stage_and_keep_the_same_tape() -> void:
	LaunchArgs.parse(["--n41=on"])
	var outer: EventBus = autofree(EventBus.new())
	var first: Trip = _attempt(outer)
	var stage: WeakRef = weakref(first._trip.stage)
	var arena: WeakRef = weakref(first._trip.stage.arena)
	var heat: WeakRef = weakref(first._trip.stage.pocket.heat)
	var bus: WeakRef = weakref(first.context().events)
	first.loop().start_recording()
	for i: int in 60:
		first.loop().step()
	var tape: ReplayLog = first.loop().finish_recording()
	first.free()
	assert_true(stage.get_ref() == null)
	assert_true(arena.get_ref() == null)
	assert_true(heat.get_ref() == null)
	assert_true(bus.get_ref() == null)
	var next: Trip = _attempt(outer)
	assert_eq(next._trip.score, 0)
	assert_eq(next.context().clock.tick(), 0)
	assert_eq(next.verify_replay(tape), "")
	next.free()


func _attempt(outer: EventBus) -> Trip:
	var ride: Trip = Trip.new()
	ride.start(outer, Data, 2)
	add_child(ride)
	ride._register_features(false)
	assert_ne(ride.context().events, outer)
	assert_same(ride.context().data, Data)
	return ride
