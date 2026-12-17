extends RefCounted
## Detail pass on the customs plaza, then y-ordered units and their signals.
const R = DockPiece08.Role


func floor_marks(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	for idx: int in 2:
		var pump: Vector2 = DockLanes08.PUMPS[idx]
		_conduit(h, idx, pump)
		var col: Color = h.GOLD if not s.pumps[idx] else h.TEAL if s.pumps[idx] > 0 else h.CHERRY
		h.dot(pump, 88., Color(col, .12))
		h.draw_arc(pump, 88., 0, TAU, 60, Color(h.INK, .46), 4., true)
		h.draw_arc(pump, 88., 0, TAU, 60, Color(col, .85), 2., true)
		if absi(s.taken[idx]) > 0:
			var progress: float = absf(float(s.taken[idx])) / 132.
			h.draw_arc(
				pump,
				82.,
				-PI * .5,
				-PI * .5 + TAU * progress,
				48,
				h.TEAL if s.taken[idx] > 0 else h.CHERRY,
				3.,
				true
			)
	if s.ops.armed == DockOrders08.Card.GUN:
		h.draw_rect(Rect2(41, 196, 344, 360), Color(h.SKY, .12))
		h.draw_dashed_line(Vector2(385, 196), Vector2(385, 556), h.SKY, 2., 12.)
		for idx: int in 2:
			if s.pumps[idx] == 1:
				h.ring(DockLanes08.PUMPS[idx], 160., h.SKY, 2., 1.)


func _order(a: DockPiece08, b: DockPiece08) -> bool:
	return a.at.y < b.at.y


func _command_posts(h: DockCanvas08) -> void:
	for i: int in 2:
		var side: float = 1. if not i else -1.
		var origin := Vector2(91 if i == 0 else 1191, 382)
		h.sprites.decal(h, 15 - i, origin + Vector2(42 * side, -81.), 114.)
		for n: int in 2:
			var pos := origin + Vector2(-42. * side, 99. if n else -82.)
			h.sprites.decal(h, 13 if i == 0 else 12, pos, 83.)
			h.sprites.draw(h, 7, pos + Vector2(51. * side, 10.), 46.)
			var end: Vector2 = pos + Vector2(69. * side, -131. if n == 0 else 117.)
			h.sprites.decal(h, 12, end, 95.)
			h.sprites.draw(h, 6, end + Vector2(-85. * side, 9.), 54.)
	for x: int in [438, 879]:
		h.sprites.decal(h, 13, Vector2(x, 171), 45.)
		h.sprites.draw(h, 7, Vector2(x + 39, 168), 33.)
	for at: Vector2 in DockLanes08.JUNK:
		h.sprites.decal(h, 12, at + Vector2(13, 1), 66.)
	for at: Vector2 in DockLanes08.STONE:
		h.sprites.decal(h, 13, at + Vector2(-18, 10), 56.)


# Supply pipes point to the radio. Direction and lit bulbs indicate whether
# a pump still serves the enemy even while ownership is changing.
func _conduit(h: DockCanvas08, i: int, p: Vector2) -> void:
	var sign_y := -1. if i == 0 else 1.
	var on: bool = h.s.battery.live(h.s, i)
	var end := Vector2(1148, 385 + sign_y * 22)
	var path := PackedVector2Array(
		[
			p,
			Vector2(837, p.y),
			Vector2(901, 385 + sign_y * 92),
			Vector2(1085, 385 + sign_y * 92),
			end
		]
	)
	h.draw_polyline(path, Color("351e22", .52), 7., true)
	h.draw_polyline(path, Color("c67748", .83 if on else .52), 3., true)
	h.draw_polyline(path, Color("fec790", .539 if on else .216), 1., true)
	for j: int in range(1, path.size()):
		var from: Vector2 = path[j - 1]
		var to: Vector2 = path[j]
		var n := maxi(1, roundi(from.distance_to(to) / 47.))
		for k: int in n:
			h.dot(from.lerp(to, float(k) / n), 4., Color("714431"))
		if on:
			var pos := from.lerp(to, fposmod(h.s.tick / 68. + j * .44, 1.))
			var d := from.direction_to(to)
			h.draw_line(pos - d * 8., pos + d * 5., h.CHERRY, 4.)
			h.dot(pos, 2.45, h.CREAM)


func _track(h: DockCanvas08, p: DockPiece08) -> void:
	var spin: float = p.travel * .21
	for i: int in 2:
		var cloud: Vector2 = (
			p.at + Vector2(-p.facing * p.radius() * (1.9 + i * .65), -7. + sin(spin) * 3.)
		)
		h.sprites.decal(h, 10, cloud, p.radius() * (1.8 + .95 * i), Color("efc494", .49 - .19 * i))


func paint(h: DockCanvas08) -> void:
	_command_posts(h)
	for at: Vector2 in DockLanes08.JUNK:
		_scenery(h, 6, at, 61)
	for at: Vector2 in DockLanes08.STONE:
		_scenery(h, 7, at, 59)
	for at: Vector2 in DockLanes08.PUMPS:
		_scenery(h, 8, at, 55)
	var active: Array[DockPiece08] = []
	for p: DockPiece08 in h.s.units:
		if p.hp > 0:
			active.append(p)
	active.sort_custom(_order)
	for p: DockPiece08 in active:
		_shadow(h, p)
	for p: DockPiece08 in active:
		_body(h, p)


func _scenery(h: DockCanvas08, id: int, base: Vector2, size: float) -> void:
	h.base_shadow(base + Vector2(9, 8), Vector2(size * .66, size * .29), .43)
	h.sprites.draw(h, id, base, size)


func _shadow(h: DockCanvas08, p: DockPiece08) -> void:
	var dims := Vector2(p.radius() * 1.25, p.radius() * .51)
	var ground := p.at + Vector2(p.radius() * .27, 1.)
	if p.role == R.WALL:
		dims = Vector2(18, 34)
	h.base_shadow(ground + Vector2(7, 4), dims * 1.1, .31)
	h.base_shadow(ground, dims, .43)
	if p.selected:
		h.ring(p.at, p.radius() + 6, h.INK, 5.)
		h.ring(p.at, p.radius() + 6, h.TEAL, 2.7)


func _body(h: DockCanvas08, p: DockPiece08) -> void:
	var age: int = h.s.tick - p.fire_tick
	var motion: bool = h.s.tick - p.last_move < 2
	var stride: int = 0
	var tilt: float = 0.
	var slide := Vector2.ZERO
	if age < 18:
		stride = 3
		var pulse: float = maxf(0., 1. - age / 12.)
		slide.x -= p.facing * pulse * (6. if p.artillery() else 3.)
		tilt = -.10 * p.facing * pulse
	elif motion:
		_track(h, p)
		stride = 1 + floori(p.travel / 11.) % 2
		slide.y = -2.6 * absf(sin(p.travel * .285))
		tilt = sin(p.travel * .285) * .05
	var base: Vector2 = p.at + slide
	var mirror: int = -p.facing if p.role in [R.TANK, R.TRUCK] else p.facing
	if p.role in [R.FORGE, R.WALL, R.RADIO]:
		mirror = 1
	var dye := Color.WHITE
	if p.stun > h.s.tick:
		dye = Color(.5, .91, 1.33)
	if h.s.tick - p.hurt_tick < 5:
		dye = Color(1.85, 1.45, 1.35)
	h.reset(base, tilt, mirror)
	h.sprites.unit(h, p, p.height(), stride, dye)
	h.reset()
