class_name DuelThreat3D
extends RefCounted
## Predictions sample the same integer poses as contact. No paths interpolate through a miss.

const CLEAR: float = .56


static func lock_time(id: StringName) -> int:
	match id:
		&"shear":
			return 30
		&"mailshot", &"salvo":
			return 25
		&"sort":
			return 38
		&"vent":
			return 40
		&"sweep", &"clamp":
			return 34
	return 30


static func last(id: StringName) -> int:
	match id:
		&"rush":
			return DuelFighter3D.RUSH_TICKS
		&"sweep":
			return DuelPattern3D.SWING
		&"clamp", &"shear":
			return DuelPattern3D.CLOSE
		&"mailshot", &"salvo":
			return ServoReply3D.FLIGHT
		&"sort":
			return DuelPattern3D.INTERVAL * 2
		&"vent":
			return DuelPattern3D.FIRE
		&"pulse":
			return 74
	return 0


static func can_guard(id: StringName) -> bool:
	return id in [&"drop", &"rush", &"mailshot", &"salvo"]


static func can_jump(id: StringName) -> bool:
	return id in [&"pulse", &"sweep", &"shear"]


static func eta(d: DuelState3D) -> int:
	var id: StringName = d.move.id
	if id == &"vent" or id == &"drop":
		return maxi(1, d.left) if d.left > -last(id) and touches(d, 0) else -1
	if id == &"sort":
		for i: int in 3:
			var at: int = i * DuelPattern3D.INTERVAL
			if d.left + at > 0 and touches(d, at):
				return d.left + at
		return -1
	var first: int = maxi(0, 1 - d.left)
	if id == &"pulse":
		var gap: float = d.distance() - d.move.reach
		first = maxi(first, floori(gap / d.WAVE_SPEED) - 1)
	for at: int in range(first, last(id) + 1):
		if touches(d, at):
			return d.left + at
	return -1


static func touches(d: DuelState3D, at: int) -> bool:
	if at < 0 or at > last(d.move.id):
		return false
	var r: float = d.move.reach
	var p: DuelPattern3D = d.pattern
	match d.move.id:
		&"drop":
			return d.player.distance_to(d.target) <= r
		&"rush":
			return d.player.distance_to(d.rush_at(at)) <= r
		&"pulse":
			return absf(d.distance() - d.WAVE_SPEED * (1 + at)) <= r
		&"sort":
			@warning_ignore("integer_division")
			var index: int = at / p.INTERVAL
			return at % p.INTERVAL == 0 and d.player.distance_to(p.marks[index]) <= r
		&"sweep":
			return d.player.distance_to(p.sweep_at(at)) <= r
		&"mailshot", &"salvo":
			return ServoReply3D.touches(d, at)
		&"clamp", &"shear":
			return (
				d.player.distance_to(p.clamp_at(0, at)) <= r
				or d.player.distance_to(p.clamp_at(1, at)) <= r
			)
		&"vent":
			var to: Vector2 = d.player - p.origin
			var z: float = to.dot(p.forward)
			return z >= p.THROAT and z <= p.JET and absf(to.dot(p.right())) <= r
	return false
