class_name CameraRigEvents
extends RefCounted
## CameraRig's F-04 event follow (split out of it, w07 VC-09): entering a vehicle eases to `car`,
## leaving it to `on_foot`; a boss engaging eases to `arena` (64 px/m, where the `auto` look
## reaches D5) and the contract completing back to `on_foot`, at the tick `clock` reads.

var rig: CameraRig = null
var clock: SimClock = null


func _init(p_rig: CameraRig, p_clock: SimClock) -> void:
	rig = p_rig
	clock = p_clock


func connect_to(bus: EventBus) -> void:
	@warning_ignore("return_value_discarded")
	bus.vehicle_entered.connect(_on_vehicle.bind(&"car"))
	@warning_ignore("return_value_discarded")
	bus.vehicle_exited.connect(_on_vehicle.bind(&"on_foot"))
	@warning_ignore("return_value_discarded")
	bus.boss_engaged.connect(_on_named.bind(&"arena"))
	@warning_ignore("return_value_discarded")
	bus.contract_completed.connect(_on_named.bind(&"on_foot"))


func _on_vehicle(_vehicle_id: int, id: StringName) -> void:
	rig.set_mode(id, clock.tick() if clock != null else 0)


func _on_named(_what: StringName, id: StringName) -> void:
	rig.set_mode(id, clock.tick() if clock != null else 0)
