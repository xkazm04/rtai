class_name DeliveryPilot
extends RefCounted


## Repeatable input decisions for renders and the end-to-end combat test.
static func step(duel: DeliveryDuel) -> void:
	var buttons: int = DeliveryDuel.STRIKE if duel.tick > 270 else 0
	var stick: Vector2 = Vector2.ZERO
	if duel.tick >= 270 and duel.distance() > 2.8:
		stick = duel.player.direction_to(duel.boss)
	if duel.approach == 8:
		buttons |= DeliveryDuel.GUARD
	elif duel.move.id == &"pulse" and duel.eta() == 12:
		buttons |= DeliveryDuel.JUMP
	elif duel.move.id != &"pulse" and duel.eta() == 7:
		buttons |= DeliveryDuel.GUARD
	elif duel.charge == 100:
		if duel.phase == 2 and duel.distance() < 4 and duel.air == 0:
			buttons |= DeliveryDuel.JUMP
		elif duel.air == 0 or duel.air <= duel.AIR_TIME - 14:
			buttons |= DeliveryDuel.OHM
	duel.step(stick, buttons)
