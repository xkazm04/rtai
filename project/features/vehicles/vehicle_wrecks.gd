class_name VehicleWrecks
extends RefCounted
## Wreck aging of a VehicleService (split out of it, w07 VC-01): a wreck nobody sits in counts
## wreck_t up and is removed past `wreck_s` (the before). w07 VC-05: with a `ledger` (car combat
## sets one from vehicle_combat.json `wrecks`) a wreck instead lingers as cover, fades and is
## released by the DecayLedger rule (linger 90 s, fade 2 s, at most 6, the oldest fading early past
## cap - room), the corpse rule; its write_state slot then hashes the ledger. No ledger = nothing
## written, so the before stays byte-identical.

var ledger: DecayLedger = null
var _tick: int = 0


## Ages every wreck but the driven car and drops the ones past wreck_s, or the ledger's released.
func age(cars: Array[VehicleBody], driving: VehicleBody, wreck_s: float) -> void:
	if ledger != null:
		_decay(cars, driving)
		return
	for k: int in range(cars.size() - 1, -1, -1):
		var b: VehicleBody = cars[k]
		if b.state == VehicleBody.State.WRECK and b != driving:
			b.wreck_t += SimClock.TICK_DT
			if b.wreck_t > wreck_s:
				cars.remove_at(k)


func _decay(cars: Array[VehicleBody], driving: VehicleBody) -> void:
	for b: VehicleBody in cars:
		if b.state == VehicleBody.State.WRECK and b != driving:
			b.wreck_t += SimClock.TICK_DT
			ledger.add(b.id, _tick)
	ledger.step(_tick)
	_tick += 1
	if ledger.released.is_empty():
		return
	for k: int in range(cars.size() - 1, -1, -1):
		if ledger.released.has(cars[k].id) and cars[k] != driving:
			cars.remove_at(k)


## 1 while wreck `id` lingers, easing to 0 over its fade (the view's ink-out); 1 without a ledger.
func alpha(id: int) -> float:
	return ledger.alpha(id) if ledger != null else 1.0


## The wreck state for the replay digest: the ledger when car combat set one, else nothing.
func write_state(out: StreamPeerBuffer) -> void:
	if ledger != null:
		out.put_32(_tick)
		ledger.write_state(out)
