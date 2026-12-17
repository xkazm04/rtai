extends RefCounted
## Analytic trails, debris and soot are reconstructed from the same contacts
## that deal damage. Samples can skip draws without skipping marks.
const R = DockPiece08.Role


func kick(s: DockFront08) -> Vector2:
	for shot: DockFire08.Volley in s.fire.traces:
		var age: int = s.tick - shot.start - shot.flight
		if shot.blast > 0. and age >= 0 and age < 12:
			return Vector2(cos(age * 2.7), sin(age * 4.)) * 3. * (1. - age / 12.)
	return Vector2.ZERO


func stains(h: DockCanvas08) -> void:
	for p: DockPiece08 in h.s.units:
		if p.dead_tick < 0:
			continue
		var ago: int = h.s.tick - p.dead_tick
		var face: float = -1. if p.id % 2 else 1.
		var size: float = p.height() * .87
		var fade := Color("bdad97", maxf(.54, 1. - ago / 880.))
		h.reset(p.at, p.id * .5, face)
		if p.role == R.MARINE:
			h.sprites.decal(h, 7, Vector2.ZERO, 62. + p.id % 27, fade)
		else:
			h.sprites.decal(h, 4, Vector2.ZERO, size * 1.35, fade)
		h.reset()
		if p.role == R.MARINE:
			var blade: float = 1.44 + sin(p.id * 4.8) * .67
			h.reset(p.at - Vector2.from_angle(blade - PI * .5) * 16., blade, -p.facing)
			h.sprites.unit(h, p, p.height() * .88, 1, Color("94766e", fade.a))
			h.reset()
		elif p.role in [R.TANK, R.TRUCK]:
			h.sprites.decal(h, 6, p.at - Vector2(0, 12), 95., fade)
		else:
			h.sprites.decal(h, 5, p.at, size, fade)
		if ago < 420 and p.role != R.MARINE:
			_cloud(h, p.at, ago, p.id)


func _cloud(h: DockCanvas08, pos: Vector2, age: int, id: int) -> void:
	var high: float = 82. + sin(id * 1.5) * 19.
	var t: float = age / 420.
	var flutter := Vector2(sin(age * .11 + id) * 4., cos(age * .06) * 1.8)
	h.sprites.decal(
		h, 11, pos + flutter - Vector2(-7, high * .38), high, Color(Color.WHITE, 1. - t)
	)
	for i: int in 3:
		var life: float = fposmod(age + i * 49., 136.) / 136.
		var point: Vector2 = pos + Vector2(52. * life, -22. - life * 81.)
		h.sprites.decal(
			h, 3, point, 28. + life * 32., Color(Color.WHITE, .43 * sin(life * PI) * (1. - t))
		)


func _jet(id: int, r: float) -> Vector2:
	return Vector2.from_angle(id * 2.39996) * r * Vector2(1., .72)


func barrage(h: DockCanvas08) -> void:
	for shot: DockFire08.Volley in h.s.fire.traces:
		var age: int = h.s.tick - shot.start
		if age < shot.flight:
			_round(h, shot, age)
		elif shot.impact:
			_contact(h, shot, age - shot.flight)
	for p: DockPiece08 in h.s.units:
		var time: int = h.s.tick - p.dead_tick
		if p.dead_tick >= 0 and time < 32:
			_fall(h, p, time)
	if h.s.tick - h.s.ops.discharge < 53:
		_pulse(h, h.s.ops.emp, float(h.s.tick - h.s.ops.discharge) / 53.)


func _point(shot: DockFire08.Volley, fraction: float, stop: Vector2) -> Vector2:
	var high: float = 103. if shot.flight > 33 else 62.
	var offset: float = 0. if shot.blast == 0 else sin(PI * fraction) * high
	return shot.source.lerp(stop, fraction) - Vector2(0, offset)


func _round(h: DockCanvas08, shot: DockFire08.Volley, age: int) -> void:
	var progress: float = minf(1., float(age + 1) / shot.flight)
	var tint: Color = h.GOLD if shot.enemy else h.SKY
	var dest: Vector2 = shot.dest if shot.blast else h.s.units[shot.victim].center()
	var pos: Vector2 = _point(shot, progress, dest)
	var back: Vector2 = _point(shot, maxf(0., progress - .23), dest)
	if shot.blast > 0.:
		h.ring(
			shot.dest,
			shot.blast * (1. - progress * .4),
			Color(h.CHERRY if shot.enemy else h.SKY, .85),
			2.
		)
		for i: int in 7:
			var puff: Vector2 = _point(shot, maxf(0., progress - .042 * i), dest)
			h.dot(puff, 2.4 + i, Color(h.INK, .46 - .054 * i))
		h.draw_circle(pos, 7., h.INK)
		h.draw_circle(pos, 5., tint)
	h.draw_line(back, pos, Color(tint, .44), 7., true)
	h.draw_line(back, pos, tint, 3.8, true)
	h.draw_line(back, pos, Color.WHITE, 1.55, true)
	h.draw_circle(pos, 2.8, h.CREAM)
	if age < 6:
		var direction: float = signf(shot.dest.x - shot.source.x)
		h.reset(shot.source, 0., direction if direction else 1.)
		h.sprites.decal(h, 8, Vector2(13., 0), (59. if shot.blast else 39.) - age * 3., tint)
		h.reset()


func _burst(h: DockCanvas08, pos: Vector2, tint: Color, rad: float) -> void:
	var rays := PackedVector2Array()
	for i: int in 16:
		var reach: float = 1.4 + sin(i * 41.) * .56 if i % 2 else .48
		@warning_ignore("return_value_discarded")
		rays.append(pos + Vector2.from_angle(i * PI * .125) * rad * reach)
	h.dot(pos, rad * 2., Color(tint, .22))
	h.draw_colored_polygon(rays, tint)
	h.draw_circle(pos, rad * .48, Color.WHITE)


func _contact(h: DockCanvas08, shot: DockFire08.Volley, age: int) -> void:
	var t: float = age / 38.
	var pos: Vector2 = shot.dest - Vector2(0, 15.)
	var scale: float = 13. if not shot.blast else shot.blast * .76
	var tint: Color = h.GOLD if shot.enemy or shot.blast else h.TEAL
	if shot.blast > 0:
		h.ring(shot.dest, scale * (.44 + t), Color(h.CREAM, (1. - t) * .85), 4. - t * 3.)
		var sprite: int = mini(3, floori(t * 4.3))
		var lit: float = minf(1., (1. - t) * 3.3)
		var fire: Vector2 = shot.dest + Vector2(0, 8. - scale * .78)
		h.sprites.decal(h, sprite, fire, scale * 2.35, Color(Color.WHITE, lit))
	elif t < .55:
		h.sprites.decal(h, 9, shot.dest - Vector2(0, 9), 31., Color(Color.WHITE, 1. - t * 1.8))
	if t < .32:
		_burst(h, pos, tint, scale * (1. - t * 2.9))
	for i: int in 7:
		var tip := _jet(i + shot.start, scale * 1.64)
		var a := pos + tip * t + Vector2(0, t * (t - .6) * 52.)
		h.draw_line(a - tip * .12, a, Color(tint, 1. - t), 2., true)


func _fall(h: DockCanvas08, p: DockPiece08, age: int) -> void:
	var t: float = age / 32.
	var col: Color = Color("ac2131") if p.role == R.MARINE else h.GOLD
	if not p.mobile() or p.role in [R.TANK, R.TRUCK]:
		var radius: float = p.height() * 1.34
		var pos: Vector2 = p.at - Vector2(0, radius * .37)
		var idx: int = mini(3, 1 + floori(t * 3))
		h.sprites.decal(h, idx, pos, radius, Color(Color.WHITE, minf(1., (1. - t) * 3.)))
		h.ring(p.at, radius * .74 * (.5 + t), Color(h.SAND, 1. - t), 5. - 3. * t)
	for i: int in 15:
		var diff := (
			_jet(i + p.id, (i % 7) * 7. + 12.) * t - Vector2(0, sin(t * PI) * float(i % 5 + 1) * 8.)
		)
		var point := p.at + diff
		h.draw_line(point, point - diff * .2, Color(col, 1. - t), 3., true)
		h.dot(point, 1. + i % 3, col)


func _pulse(h: DockCanvas08, site: Vector2, t: float) -> void:
	var tone := Color(h.SKY, 1. - t)
	h.dot(site, 124., Color(h.SKY, .31 * (1. - t)))
	for i: int in 3:
		h.draw_arc(
			site, 124. * minf(1., t * 1.5 + i * .19), 0., TAU, 55, tone, 4. * (1. - t) + 1., true
		)
	for i: int in 10:
		var end: Vector2 = _jet(i, 125.)
		var mid: Vector2 = site + end * .47 + _jet(i + h.s.tick, 22.)
		h.draw_line(site, mid, tone, 2.4, true)
		h.draw_line(mid, site + end, tone, 2.4, true)
