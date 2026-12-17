extends RewirePrint09
## Show persistent attack charges on Rivet's hands. Blocks release a visible
## ripple on the particular dealer hit that spent them, even on a full break.
var d: RewireClock09
var board: RewireTheatre09
var _dir: float
var _point: Vector2
var _other: Vector2


func _benefits() -> void:
	if d.stage == STAGE.END:
		return
	if d.block or (d.stage == STAGE.REPLY and d.absorbed):
		_protect()
	if (
		d.stage == STAGE.PLAY
		and d.card in [CARD.REPAIR, CARD.GUARD, CARD.PRISM, CARD.DASH, CARD.TURBO]
	):
		_activate()
	elif d.stage == STAGE.REPLY and d.MEND[d.index()]:
		_mend(_point if d.flipped else _other, d.age - d.contact)
	if (d.boost or d.multiply > 1) and d.stage not in [STAGE.REPLY, STAGE.DRAW]:
		_charge()


func _protect() -> void:
	var impact: float = 0.
	if d.stage == STAGE.REPLY and d.absorbed:
		var dt: int = d.age - d.contact
		dt -= mini(floori(float(dt) / d.AGAIN), d.HITS[d.index()] - 1) * d.AGAIN
		impact = 1. - smoothstep(0., 14., dt)
	if d.block <= 0 and impact < .02:
		return
	var plate: Vector2 = _point + Vector2(33 * _dir, 4)
	var color: Color = MINT if d.thorn else SKY
	var alpha: float = .32 if d.block > 0 else .0
	alpha += impact * .59
	var width: float = .48 + .2 * impact
	draw_set_transform(plate, 0., Vector2(width * _dir, .763))
	shield(Vector2.ZERO, 56., Color(color, alpha), Color(INK, alpha * .65))
	for i: int in 3:
		var tint := Color(color, minf(1., alpha * (2.03 - i * .61)))
		draw_arc(Vector2.ZERO, 67. + i * 8., -.94, .94, 26, tint, 4., true)
	if not board.calm and impact > .01:
		var r: float = 154. - 85. * impact
		draw_arc(Vector2.ZERO, r, -.98, .98, 26, Color(PAPER, impact), 8., true)
		draw_arc(Vector2.ZERO, r + 7., -.88, .88, 26, Color(color, impact), 7., true)
	draw_set_transform(Vector2.ZERO)


func _charge() -> void:
	var turbo: bool = d.multiply > 1
	var tick: float = 0. if board.calm else .093 * d.tick
	for i: int in 2:
		if i == 0 and not turbo:
			continue
		var point: Vector2 = board.project(
			board.courier.gloves[i].to_global(Vector3(0, -.39, .061))
		)
		var color: Color = GOLD if turbo else MINT
		var radius: float = 23. + 2. * sin(tick * 1.426 + PI * i)
		disc(point, radius + 5., Color(color, .13))
		for j: int in 3:
			var start: float = tick + TAU * j / 3.
			draw_arc(point, radius, start, start + 1.21, 12, Color(color, .7), 5., true)
			draw_arc(point, radius, start, start + .941, 12, PAPER, 1.8, true)


func _activate() -> void:
	var dt: int = d.age - d.contact
	if d.card == CARD.REPAIR:
		_mend(_point, dt)
		return
	var u: float = clampf((dt + 31.) / 51., 0., 1.)
	var alpha: float = sin(PI * u)
	if board.calm or alpha < .02:
		return
	var tint: Color = GOLD if d.card == CARD.TURBO else MINT
	var pos: Vector2 = board.project(board.courier.position)
	for i: int in 2:
		var ring: float = fposmod(u + i * .5, 1.)
		var arc: float = TAU * ring
		var size: float = 61. + sin(ring * PI) * 23.
		var point: Vector2 = pos + Vector2.UP * (5. + 93. * ring)
		var strength: float = alpha * sin(PI * ring)
		if strength < .002:
			continue
		draw_set_transform(point, 0., Vector2(1., .42))
		for j: int in 3:
			var start: float = arc + j * 2.094
			draw_arc(
				Vector2.ZERO, size, start, start + 1.85, 23, Color(tint, .46 * strength), 16., true
			)
			draw_arc(Vector2.ZERO, size, start, start + 1.85, 23, Color(tint, strength), 7., true)
			draw_arc(Vector2.ZERO, size, start, start + 1.85, 23, Color(PAPER, strength), 3., true)
		draw_set_transform(Vector2.ZERO)


func _mend(point: Vector2, tick: int) -> void:
	var count: int = 2 if board.calm else 7
	for i: int in count:
		var t: float = (tick + 4. - 2.71 * i) / 26.
		if t < .01 or t >= .99:
			continue
		var side: float = 1. if i % 2 else -1.
		var p := point + Vector2(side * (45. + 18. * sin(i * 3.852)), 39. - t * 126.)
		var radius: float = 9. * sin(PI * t)
		plus(p, radius + 2., Color(INK, sin(t * PI)))
		plus(p, radius, MINT)
