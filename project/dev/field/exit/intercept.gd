extends RefCounted
## Gates are swept on the longitudinal clock. A shoulder scrape deflects the
## buggy. A square hit costs speed and sends the other machine over the rail.


func rails(car: ExitChase04) -> void:
	var scale: float = 1.
	if car.route != 0:
		scale = ExitRoad04.EDGE / ExitRoad04.width(car.s)
	var limit: float = minf(car.RAIL, ExitRoad04.EDGE - 1.695 * scale)
	if absf(car.x) < limit:
		return
	var edge: float = signf(car.x)
	car.x = edge * (limit - .027)
	var closing: float = car.slide * edge
	if closing <= 0.:
		return
	if car.impact > 0:
		car.grip.slide = -edge * .41
		car.grip.speed = maxf(ExitGrip04.MIN_SPEED, car.speed - .072)
		return
	var normal: float = smoothstep(.47, 10.1, closing)
	var penalty: float = 1.72 + normal * 6.37
	car.crash(&"rail", -edge, penalty, 1.7 + closing * .61)


func check(car: ExitChase04) -> void:
	var route: ExitFreight04 = car.freight
	while route.next < route.items.size():
		var d: ExitFreight04.Drop = route.items[route.next]
		if car.s + 1. < d.s:
			break
		route.next += 1
		if car.route != d.side:
			continue
		var distance: float = absf(d.x - car.x)
		match d.kind:
			ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG:
				_gate(car, d, distance)
			ExitFreight04.Kind.RAMP:
				if distance < 2.37:
					car.airborne = 58
					car.jumps += 1
					car.boost(91)
			ExitFreight04.Kind.PAD:
				if distance < 2.6:
					car.boost(84)
			ExitFreight04.Kind.PARCEL:
				if distance < 2.05:
					car.collected += 1
					car.caught = 32
					car.last_packet = d.x - car.x
					car.grip.speed = minf(car.speed + 2.18, ExitGrip04.MAX_SPEED)


func _gate(car: ExitChase04, drop: ExitFreight04.Drop, distance: float) -> void:
	var tug: bool = drop.kind == ExitFreight04.Kind.TUG
	var span: float = 3.12 if tug else 3.3
	if distance >= span or car.lift >= 1.46:
		car.dodged += 1
		if distance < span + .687 and car.lift < .3:
			car.skim = 42
			car.passes += 1
			car.boost(28)
		return
	car.knocked = car.freight.next - 1
	car.knock_side = 1. if drop.x >= car.x else -1.
	var square: float = 1. - smoothstep(.51, span, distance)
	var loss: float = (4.72 + square * (11.4 if tug else 9.16)) * clampf(car.speed / 37., .58, 1.2)
	var push: float = (1. - square) * 4.1 + 2.83
	car.crash(&"tug" if tug else &"gate", -car.knock_side, loss, push)
