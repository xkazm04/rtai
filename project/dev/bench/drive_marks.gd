class_name DriveMarks
extends RefCounted
## What happens for the first time in a drive, one log line each with its tick (dev; city_frames'
## --say-ticks): a car entered, a wanted level, a cruiser sent, a car blown up or wrecked, a death
## of each kind. tools/perf/long_frames.mjs lays the long frames beside them.

var _world: World = null
var _said: Dictionary[String, bool] = {}


func _init(world: World) -> void:
	_world = world
	var events: EventBus = world.context().events
	@warning_ignore_start("return_value_discarded")
	events.vehicle_entered.connect(func(_id: int) -> void: first("car entered"))
	events.wanted_changed.connect(func(level: int) -> void: first("wanted %d" % level))
	events.vehicle_wrecked.connect(
		func(_id: int, cause: StringName) -> void: first("wrecked by %s" % cause)
	)
	events.actor_killed.connect(
		func(_by: int, _id: int, kind: StringName) -> void: first("death of %s" % kind)
	)
	events.pedestrian_struck.connect(
		func(_id: int, killed: bool) -> void: first("struck dead" if killed else "struck")
	)
	@warning_ignore_restore("return_value_discarded")


## At the start of a frame on tick `now`: the frame's line, and what has no signal of its own.
func look(now: int) -> void:
	Log.info("bench", "tick %d" % now)
	var night: VehicleNight = _world.vehicles.night
	if night != null and night.pursuit.sent > 0:
		first("cruiser sent")
	if night != null and night.fuse.blown > 0:
		first("car blown up")


func first(what: String) -> void:
	if _said.has(what):
		return
	_said[what] = true
	Log.info("bench", "first %s, tick %d" % [what, _world.context().clock.tick()])
