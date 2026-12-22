class_name FinaleMarks
extends Node2D
## Short accents on an already complete body track. Borrow the street's existing ink,
## never an independent emitter, screen flash, light or clock. At most one node per fall.

const END: int = 48

var _cue: FinaleCue
var _art: RobotDeathArt
var _age: int
var _impact: int
var _at: Vector2
var _baked: bool


static func make(cue: FinaleCue, full: bool) -> FinaleMarks:
	if not full or not cue.machine and cue.family in [&"impact", &"blade", &"energy"]:
		return null
	var mark: FinaleMarks = FinaleMarks.new()
	mark._cue = cue
	mark._art = RobotDeathArt.on(mark, SimConst.PX_PER_M, cue.victim)
	mark._baked = cue.weapon == &"molotov" and FinaleBody.COPS.has(cue.actor)
	return mark


func set_frame(m: FinaleMotion, age: int, centre: Vector2) -> void:
	if age >= END:
		hide()
		return
	_age = age
	_impact = m.landed
	_at = centre
	modulate.a = 1.0 - smoothstep(32.0, float(END), float(age))
	queue_redraw()


func _draw() -> void:
	if _age < 1:
		return
	var angle: Vector2 = -_cue.forward
	match _cue.family:
		&"heavy":
			if _cue.machine:
				_art.sparks(_at, angle, _age - 1, 4)
			if not _cue.fixed:
				_art.dust(Vector2.ZERO, _age - _impact, 0.6)
		&"fire":
			var cool: float = 1.0 - smoothstep(11.0, 38.0, float(_age))
			if not _baked:
				_art.flames(_at, _age, 0.86, cool * 0.84, 0.32)
			_art.smoke(_at, _age, 3, 0.12, 32)
		&"electric":
			var light: float = 1.0 - smoothstep(3.0, 15.0, float(_age))
			if light > 0.0:
				RobotShutdownFx.crackle(self, _at, 24.0, _age, light * 0.5)
			if _cue.machine:
				_art.pale = 0.55
				_art.smoke(_at, _age - 9, 2, 0.10, 28)
		&"claw":
			if not _cue.fixed:
				if _cue.hold == null:
					_art.dust(Vector2.ZERO, _age - 15, 0.38)
				elif _cue.hold.landed >= 0:
					_art.dust(Vector2.ZERO, _age - _cue.hold.landed, 0.7)
		&"energy":
			_art.pale = 0.65
			_art.smoke(_at, _age, 3, 0.12, 29)
		_:
			_art.sparks(_at, angle, _age - 1, 3)


# A kill number can completely cover a head on the first frame. Keep the existing
# font, lifetime, side and throw. Pick a clear starting point once, in screen pixels.
static func lift_number(
	digits: DamageNumbers, n: DamageNumberFeed.Number, arena: CombatArena
) -> void:
	var xf: Transform2D = digits.figures.world_xf()
	var chest: Vector2 = xf * n.anchor
	var avoid: Array[Vector2] = []
	for h: Fighter in arena.hostiles:
		if h.alive():
			avoid.append(xf * (h.pos * SimConst.PX_PER_M) + Vector2.UP * 24)
	avoid.append(xf * (arena.rivet.pos * SimConst.PX_PER_M) + Vector2.UP * 31)
	for other: DamageNumberFeed.Number in digits.feed.live:
		if other != n:
			avoid.append(xf * other.anchor)
	var px: float = DamageNumberFeed.font_px(n.total, n.rate, true)
	var screen: Rect2 = digits.get_viewport_rect()
	var to: Vector2 = clear_point(chest, n.side, px, screen, avoid)
	n.anchor = xf.affine_inverse() * to


static func clear_point(
	chest: Vector2, side: float, px: float, screen: Rect2, avoid: Array[Vector2]
) -> Vector2:
	if not screen.has_point(chest):
		return chest
	var best: float = INF
	var to: Vector2 = chest
	for dx: float in [12.0, -12.0, 42.0, -42.0, 68.0, -68.0]:
		var up: float = 27.0 + px
		if absf(dx) > 60.0:
			up *= 0.63
		var at: Vector2 = chest + Vector2(side * dx, -up)
		if at.y < 85.0 and absf(dx) < 60.0:
			continue
		at.y = minf(chest.y, maxf(85.0, at.y))
		if at.x < 52.0 or at.x > screen.end.x - 52.0:
			continue
		var cost: float = absf(dx) * 0.14
		for point: Vector2 in avoid:
			cost += maxf(0.0, 51.0 - at.distance_to(point))
		if cost < best:
			best = cost
			to = at
	return to
