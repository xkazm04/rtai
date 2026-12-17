extends RefCounted
## Deterministic line selection for the optional driver along both main roads.
## Predict lateral momentum so the driver eases off before overshooting a crown.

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


## Reserve the horn for a committed crossing. Sounding it at maximum
## range clears only the first runner, leaving the rest of the group behind.
func horn(car: ExitChase04) -> bool:
	return car.collected >= ExitChase04.PACKETS and car.crowd.horn_window(car, 23.)
