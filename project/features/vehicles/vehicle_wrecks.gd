class_name VehicleWrecks
extends RefCounted
## Wreck aging of a VehicleService (split out of it, w07 VC-01): a wreck nobody sits in counts
## wreck_t up and is removed past `wreck_s`. Its own write_state slot (called from
## VehicleService.write_state) writes nothing yet: the car-combat burn and decay state lands here.


## Ages every wreck but the driven car and drops the ones past wreck_s (newest first, in place).
func age(cars: Array[VehicleBody], driving: VehicleBody, wreck_s: float) -> void:
	for k: int in range(cars.size() - 1, -1, -1):
		var b: VehicleBody = cars[k]
		if b.state == VehicleBody.State.WRECK and b != driving:
			b.wreck_t += SimClock.TICK_DT
			if b.wreck_t > wreck_s:
				cars.remove_at(k)


## The wreck state for the replay digest: nothing yet (the before stays byte-identical).
func write_state(_out: StreamPeerBuffer) -> void:
	pass
