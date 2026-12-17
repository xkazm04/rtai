class_name DockPilot08
extends RefCounted
## Split the initial patrol to take both wells. Deploy a sentry in front of
## the forge, then move the guns into range before committing to the siege.
const C = DockOrders08.Card


func play(s: DockFront08) -> void:
	match s.tick:
		0:
			if not s.ops.cost(s, C.CANNON):
				s.ops.action(s, C.CANNON)
		242:
			_send(s, Rect2(100, 164, 258, 112), Vector2(608, 228))
		377:
			_send(s, Rect2(100, 455, 258, 130), Vector2(615, 526))
		510:
			s.ops.action(s, C.GUN)
			s.ops.place(s, Vector2(194, 227))
		640:
			_send(s, Rect2(110, 279, 250, 184), Vector2(452, 381))
		715, 1820, 3040, 4090:
			s.ops.action(s, C.EMP)
			s.ops.place(s, _cluster(s))
		930, 1670, 2280, 3120, 3510, 3940, 4490:
			if not s.ops.cost(s, C.PAIR):
				s.ops.action(s, C.PAIR)
		1350, 1910, 2480, 2710, 3230, 3680, 4210:
			if not s.ops.cost(s, C.CANNON):
				s.ops.action(s, C.CANNON)
		1090:
			_send(s, Rect2(105, 168, 264, 415), Vector2(579, 492))
		1510:
			_send(s, Rect2(102, 169, 266, 421), Vector2(562, 223))
		1915:
			_send(s, Rect2(103, 173, 268, 419), Vector2(628, 383))
		2350:
			s.ops.all(s)
			s.ops.issue(s, Vector2(773, 364))
		2832:
			s.ops.all(s)
			s.ops.issue(s, Vector2(881, 389))
		3420, 3800, 4100, 4550, 5150:
			s.ops.all(s)
			s.ops.issue(s, s.units[1].at, 1)


func _send(s: DockFront08, bounds: Rect2, target: Vector2) -> void:
	if s.ops.choose(s, bounds) > 0:
		s.ops.issue(s, target)


func _cluster(s: DockFront08) -> Vector2:
	var where := Vector2(963, 380)
	var near: float = INF
	for p: DockPiece08 in s.units:
		if p.hp > 0 and p.hostile() and p.mobile():
			var weight: float = p.at.x - (168 if p.artillery() else 0)
			if weight < near:
				near = weight
				where = p.at
	return where
