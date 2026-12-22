class_name StreetPropArt
extends RefCounted
## The small things of the street in brush ink (n43 street): umbrellas, awnings, a newspaper, a
## broom, a cigarette's wisp, a shout. All called from a _draw, world px, flat fills under an ink
## line; no accent hue, so nothing here reads as a danger cue.

const INK: Color = Color("#1B1517")
const PAPER: Color = Color("#E9DFCB")
const STONE: Color = Color("#A89C8E")
const CLOTHS: Array[Color] = [Color("#4A4346"), Color("#7C6A55"), Color("#5B6152")]
## Half of them pale: a dark one is lost under a night sky.
const UMBRELLAS: Array[Color] = [
	Color("#C9BBA2"), Color("#5B6152"), Color("#D8CBB4"), Color("#8E8577"), Color("#4A4346")
]
const RIBS: int = 8


static func umbrella(ci: CanvasItem, at: Vector2, k: float, salt: float) -> void:
	var pop: float = k + 0.18 * sin(k * PI)
	var r: Vector2 = Vector2(18.0 * maxf(pop, 0.12), 14.5 * maxf(pop, 0.3))
	var cloth: Color = UMBRELLAS[int(salt * 97.0) % UMBRELLAS.size()]
	var rim: PackedVector2Array = PackedVector2Array()
	var turn: float = salt * TAU
	for i: int in RIBS * 2:  # points at the ribs, the cloth sagging in between
		var a: float = turn + TAU * i / float(RIBS * 2)
		var sag: float = 1.0 if i % 2 == 0 else 0.9
		@warning_ignore("return_value_discarded")
		rim.append(at + Vector2(cos(a) * r.x, sin(a) * r.y) * sag)
	ci.draw_colored_polygon(rim, cloth)
	var tip: Vector2 = at - Vector2(0.0, 3.0 * k)
	for i: int in range(0, RIBS * 2, 4):  # every other panel catches the light
		var j: int = (i + 2) % rim.size()
		ci.draw_colored_polygon([tip, rim[i], rim[i + 1], rim[j]], cloth.lightened(0.16))
	for i: int in range(0, RIBS * 2, 2):
		ci.draw_line(tip, rim[i], INK, 0.8, true)
	@warning_ignore("return_value_discarded")
	rim.append(rim[0])
	ci.draw_polyline(rim, INK, 1.6, true)
	ci.draw_circle(tip, 1.3, INK)


## A striped canvas out over the pavement; k rolls it in against the wall.
static func awning(ci: CanvasItem, r: Rect2, k: float, key: int) -> void:
	var drop: float = r.size.y * maxf(k, 0.16)
	var flare: float = 4.0 * k
	var cloth: Color = CLOTHS[absi(key) % CLOTHS.size()]
	var n: int = maxi(4, roundi(r.size.x / 9.0))
	var y0: float = r.position.y
	for i: int in n:
		var a: float = float(i) / n
		var b: float = float(i + 1) / n
		var quad: PackedVector2Array = [
			Vector2(lerpf(r.position.x, r.end.x, a), y0),
			Vector2(lerpf(r.position.x, r.end.x, b), y0),
			Vector2(lerpf(r.position.x - flare, r.end.x + flare, b), y0 + drop),
			Vector2(lerpf(r.position.x - flare, r.end.x + flare, a), y0 + drop)
		]
		ci.draw_colored_polygon(quad, cloth if i % 2 == 0 else PAPER)
		var mid: Vector2 = (quad[2] + quad[3]) * 0.5
		var w: float = (quad[2].x - quad[3].x) * 0.5
		if k > 0.4:  # the valance
			ci.draw_circle(mid, w, cloth.darkened(0.2) if i % 2 == 0 else PAPER.darkened(0.12))
			ci.draw_arc(mid, w, 0.0, PI, 7, INK, 1.2, true)
	var left: Vector2 = Vector2(r.position.x - flare, y0 + drop)
	var right: Vector2 = Vector2(r.end.x + flare, y0 + drop)
	ci.draw_polyline([r.position, left, right, Vector2(r.end.x, y0), r.position], INK, 1.8, true)


## What a person holds; the caller's transform stands at the feet, mirrored with the figure.
static func held(ci: CanvasItem, p: StreetPerson, tick: int, flip: float) -> void:
	match p.item:
		&"paper":
			var high: bool = p.pose == &"fling"
			var wave: float = sin(tick * 0.22) * 2.0 if high else 0.0
			var at: Vector2 = Vector2(17.0, -44.0 + wave) if high else Vector2(11.0, -21.0)
			sheet(ci, at, 5.5, 0.25 * flip + wave * 0.05)
		&"read":
			var top: float = -31.0 + 0.6 * sin(tick * 0.03)
			for side: float in [-1.0, 1.0]:
				var page: PackedVector2Array = [
					Vector2(0.0, top + 1.0),
					Vector2(side * 9.5, top - 1.5),
					Vector2(side * 9.5, top + 11.0),
					Vector2(0.0, top + 12.5)
				]
				ci.draw_colored_polygon(page, PAPER if side < 0.0 else PAPER.darkened(0.1))
				for l: int in 3:
					var y: float = top + 3.0 + l * 2.6
					ci.draw_line(Vector2(side * 2.0, y), Vector2(side * 8.0, y - 0.8), STONE, 1.0)
				@warning_ignore("return_value_discarded")
				page.append(page[0])
				ci.draw_polyline(page, INK, 1.2, true)
		&"broom":
			var sweep: float = sin(tick * 0.16) * 5.0
			var head: Vector2 = Vector2(15.0 + sweep, -1.0)
			ci.draw_line(Vector2(5.0, -28.0), head, INK, 3.0, true)
			ci.draw_line(Vector2(5.0, -28.0), head, Color("#8A6B47"), 1.4, true)
			ci.draw_line(head - Vector2(5.0, 0.0), head + Vector2(5.0, 1.0), INK, 4.5, true)
			ci.draw_line(head - Vector2(4.0, 0.0), head + Vector2(4.0, 1.0), STONE, 2.4, true)
		&"smoke":
			for i: int in 3:
				var t: float = fposmod(tick * 0.011 + i / 3.0 + p.salt, 1.0)
				var c: Vector2 = Vector2(9.0 + sin(t * 7.0 + i) * 3.0 + t * 5.0, -38.0 - t * 26.0)
				var a: Color = Color(INK, 0.5 * (1.0 - t))
				ci.draw_arc(c, 1.6 + t * 4.0, t * 5.0, t * 5.0 + 4.2, 9, a, 1.2, true)


## A folded page.
static func sheet(ci: CanvasItem, at: Vector2, half: float, turn: float) -> void:
	var a: Vector2 = Vector2(half, 0.0).rotated(turn)
	var b: Vector2 = Vector2(0.0, half * 0.72).rotated(turn)
	var page: PackedVector2Array = [at - a - b, at + a - b, at + a + b, at - a + b]
	ci.draw_colored_polygon(page, PAPER)
	ci.draw_line(at - a * 0.6 - b * 0.3, at + a * 0.6 - b * 0.3, STONE, 1.0)
	ci.draw_line(at - a * 0.6 + b * 0.3, at + a * 0.3 + b * 0.3, STONE, 1.0)
	@warning_ignore("return_value_discarded")
	page.append(page[0])
	ci.draw_polyline(page, INK, 1.2, true)


## Raised voices without words: a scribble over a quarrel, three strokes for a vendor's call.
static func mark(ci: CanvasItem, p: StreetPerson, h: float, flip: float) -> void:
	if p.mark == &"" or p.mark_k <= 0.0:
		return
	var grow: float = minf(p.mark_k * 5.0, 1.0)
	var at: Vector2 = Vector2(9.0 * flip, -h - 3.0)
	if p.mark == &"call":
		for i: int in 3:
			var d: Vector2 = Vector2.from_angle(-PI * 0.5 + flip * (0.35 + i * 0.5))
			ci.draw_line(at + d * 4.0, at + d * (4.0 + 7.0 * grow), INK, 1.8, true)
		return
	var line: PackedVector2Array = PackedVector2Array()
	var n: int = 4 + int(14.0 * grow)
	for i: int in n:
		var t: float = i / 17.0
		var r: float = 5.5 + 1.6 * sin(i * 2.3 + p.salt * 20.0)
		@warning_ignore("return_value_discarded")
		line.append(
			at + Vector2((t - 0.5) * 13.0 + cos(i * 1.9) * r, sin(i * 1.9) * r * 0.75 - 5.0)
		)
	ci.draw_polyline(line, INK, 1.4, true)
