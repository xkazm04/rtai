extends RefCounted
## Deterministic line selection for the optional driver and the fleeing courier.
## Predict lateral momentum so the driver eases off before overshooting a parcel.

var _freight: ExitFreight04


func _init(schedule: ExitFreight04) -> void:
	_freight = schedule


func pilot(car: ExitChase04) -> Vector3:
	var target: float = -car.bend * 1.3
	for i: int in range(_freight.next, _freight.items.size()):
		var d: ExitFreight04.Drop = _freight.items[i]
		if d.s - car.s > 75.:
			break
		if d.kind not in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG] and d.side == car.route:
			target = d.x
			break
	if car.s > ExitRoad04.FORK - 82. and car.s < ExitRoad04.FORK:
		target = 3.2
	var offset: float = target - car.x - car.slide * .176 - car.grip.yaw * 1.83
	var turn: float = clampf(offset * .335 + car.bend * .311, -1., 1.)
	var drift: bool = absf(car.bend) > .42 and car.dash < 1 and car.charge < .837
	return Vector3(turn, 1., float(drift))


func next_distance(truck: float, s: float, dt: float) -> float:
	var pace: float = 37.6 + 2.2 * sin(truck * .008) + 1.6 * sin(truck * .021)
	if s > ExitRoad04.FINISH - 300.:
		pace += 1.1
	# The courier speeds up as Rivet closes the gap.
	var draft: float = 1. - smoothstep(12., 27., truck - s)
	return truck + maxf(31., lerpf(pace, 45., draft)) * dt


func truck_lane(at: float) -> float:
	var lane: float = 2.6 * sin(at * .032) - .8 * cos(at * .073)
	lane = _avoid_work(lane, at)
	if ExitRoad04.split(at):
		var end: float = minf(at - ExitRoad04.FORK, ExitRoad04.JOIN - at)
		return lane * smoothstep(0., 39., end)
	var d: float = minf(absf(at - ExitRoad04.FORK), absf(at - ExitRoad04.JOIN))
	return lerpf(-4., lane, smoothstep(0., 52., d))


func _avoid_work(lane: float, at: float) -> float:
	for i: int in range(maxi(0, _freight.next - 5), _freight.items.size()):
		var d: ExitFreight04.Drop = _freight.items[i]
		var ahead: float = d.s - at
		if ahead > 42.:
			break
		if d.side == 1 or d.kind in [ExitFreight04.Kind.PARCEL, ExitFreight04.Kind.PAD]:
			continue
		var amount: float = 1. - smoothstep(8., 42., absf(ahead))
		lane = lerpf(lane, -signf(d.x) * 2.21, amount)
	return lane
