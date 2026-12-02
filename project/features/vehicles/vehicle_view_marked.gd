class_name VehicleViewMarked
extends RefCounted
## VehicleView's overlays for the marked sim traffic (split out of it, w07 VC-01): a sim car rammed
## to D1 or soul-hijacked keeps driving in the sim, and on a flat view (no card atlas) the D1 /
## hijacked cell is laid over it at the same transform. Render only.


## Lays the marked cars into `bodies` (one MultiMesh per VehicleBody.State) after the slots
## `counts` already holds, at most `cap` per state; counts is advanced in place.
static func lay(
	service: VehicleService, bodies: Array[MultiMesh], counts: PackedInt32Array, cap: int
) -> void:
	var book: VehicleTraffic = service.traffic
	if book == null or book.state.is_empty() or VehicleCards.atlas() != null:
		return
	var recs: PackedFloat64Array = service.world.cars_near(service.world.player_pos(), 1e6)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var st: int = book.state.get(int(recs[r]), VehicleBody.State.INTACT)
		if st != VehicleBody.State.D1 and st != VehicleBody.State.HIJACKED:
			continue
		if counts[st] >= cap:
			continue
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		var xf: Transform2D = VehicleView.car_xf(Vector2(recs[r + 2], recs[r + 3]), head)
		var mm: MultiMesh = bodies[st]
		mm.set_instance_transform_2d(counts[st], xf)
		mm.set_instance_color(counts[st], Color.WHITE)
		mm.set_instance_custom_data(counts[st], Color(recs[r + 7], float(st), 0.0, 0.0))
		counts[st] += 1
