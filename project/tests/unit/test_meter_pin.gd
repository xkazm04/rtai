extends GutTest
## The cab or phone can sit behind the prompt after a missed stop. A clamped marker
## stays on the ray to the actual objective and leaves room for the pointer's rim.


func test_the_prompt_cannot_hide_a_taxi_behind_rivet() -> void:
	var screen: Vector2 = Vector2(1280, 720)
	var taxi: Vector2 = Vector2(720, 690)
	var pin: Vector2 = MeterHud.Pin.fit(screen, taxi)
	assert_lt(pin.y, screen.y - 100)
	assert_gt(pin.x, screen.x * 0.5)
	assert_eq(MeterHud.Pin.fit(screen, Vector2(655, 447)), Vector2(655, 447))


func test_pin_stays_inside_hud_clearances_across_bearings() -> void:
	for screen: Vector2 in [Vector2(1280, 720), Vector2(1280, 800), Vector2(1680, 720)]:
		var margin: float = 28.0
		var c: Vector2 = screen * 0.5
		var previous: Vector2 = c
		var jump: float = 0.0
		var drift: float = 0.0
		var bad: int = 0
		for i: int in 1441:
			var dir: Vector2 = Vector2.from_angle(TAU * i / 1440)
			var r: float = minf(
				(c.x - margin) / maxf(absf(dir.x), 0.0001),
				(c.y - margin) / maxf(absf(dir.y), 0.0001)
			)
			var pin: Vector2 = MeterHud.Pin.fit(screen, c + dir * r)
			if i > 0:
				jump = maxf(jump, previous.distance_to(pin))
			previous = pin
			drift = maxf(drift, absf(dir.cross(pin - c)))
			if _hidden(pin, screen) or dir.dot(pin - c) <= 0.0:
				bad += 1
		assert_eq(bad, 0)
		assert_lt(drift, 0.01)
		assert_lt(jump, 18.0)


func _hidden(p: Vector2, screen: Vector2) -> bool:
	return (
		p.y > screen.y - 114
		or (p.x > screen.x - MeterTicket.SIZE.x - 50 and p.y < MeterTicket.SIZE.y + 50)
		or (p.x < 349 and p.y > screen.y - 183)
	)
