class_name RouteGlyph
extends RefCounted
## The route map's small signs, drawn with the pen: one per goal and one per pay. `r` is half the
## sign's size; everything is a flat ink stroke, so it reads at 640x360.


static func goal(ci: CanvasItem, id: StringName, at: Vector2, r: float, ink: Color) -> void:
	var w: float = maxf(2.0, r * 0.2)
	match id:
		RouteGoal.QUICK:
			ci.draw_arc(at, r * 0.86, 0.0, TAU, 28, ink, w, true)
			ci.draw_line(at, at + Vector2(0, -r * 0.56), ink, w, true)
			ci.draw_line(at, at + Vector2(r * 0.42, r * 0.12), ink, w, true)
		RouteGoal.CALLER:
			ci.draw_circle(at + Vector2(0, r * 0.1), r * 0.26, ink, true, -1.0, true)
			for k: float in [0.58, 0.95]:
				ci.draw_arc(at + Vector2(0, r * 0.1), r * k, -0.75, 0.75, 12, ink, w, true)
				ci.draw_arc(at + Vector2(0, r * 0.1), r * k, PI - 0.75, PI + 0.75, 12, ink, w, true)
		RouteGoal.HOLD:
			for side: float in [-1.0, 1.0]:
				var x: float = side * r * 0.95
				ci.draw_line(at + Vector2(x, 0), at + Vector2(side * r * 0.38, 0), ink, w, true)
				_head(ci, at + Vector2(side * r * 0.24, 0), Vector2(-side, 0), r * 0.42, ink)
			ci.draw_line(at + Vector2(0, -r * 0.8), at + Vector2(0, r * 0.8), ink, w * 1.2, true)
		RouteGoal.GUNS:
			ci.draw_arc(at + Vector2(0, r * 0.35), r * 0.7, PI, TAU, 16, ink, w * 1.3, true)
			ci.draw_line(at + Vector2(-r, r * 0.4), at + Vector2(r, r * 0.4), ink, w * 1.3, true)
			ci.draw_line(at + Vector2(0, -r * 0.1), at + Vector2(-r, -r * 0.55), ink, w * 1.6, true)
		RouteBlock.BOSS:
			_boss(ci, at, r, ink)
		_:
			var d: float = r * 0.68
			ci.draw_line(at + Vector2(-d, -d), at + Vector2(d, d), ink, w * 1.3, true)
			ci.draw_line(at + Vector2(-d, d), at + Vector2(d, -d), ink, w * 1.3, true)


static func _boss(ci: CanvasItem, at: Vector2, r: float, ink: Color) -> void:
	(
		ci
		. draw_colored_polygon(
			[
				at + Vector2(-r, r * 0.7),
				at + Vector2(-r, -r * 0.6),
				at + Vector2(-r * 0.45, 0),
				at + Vector2(0, -r * 0.95),
				at + Vector2(r * 0.45, 0),
				at + Vector2(r, -r * 0.6),
				at + Vector2(r, r * 0.7),
			],
			ink
		)
	)


static func _head(ci: CanvasItem, tip: Vector2, dir: Vector2, size: float, ink: Color) -> void:
	var side: Vector2 = dir.orthogonal() * size * 0.7
	ci.draw_colored_polygon([tip, tip - dir * size + side, tip - dir * size - side], ink)


static func pay(ci: CanvasItem, id: StringName, at: Vector2, r: float, ink: Color) -> void:
	var w: float = maxf(2.0, r * 0.2)
	match id:
		&"arms", &"arms_early":
			ci.draw_line(at + Vector2(-r, -r * 0.3), at + Vector2(r, -r * 0.3), ink, r * 0.5, true)
			ci.draw_line(
				at + Vector2(-r * 0.62, -r * 0.2), at + Vector2(-r * 0.8, r * 0.8), ink, r * 0.5
			)
		&"souls":
			var teal: Color = PaletteTokens.shared().color(&"teal")
			ci.draw_circle(at + Vector2(0, r * 0.24), r * 0.62, ink, true, -1.0, true)
			ci.draw_colored_polygon(
				[
					at + Vector2(-r * 0.56, r * 0.02),
					at + Vector2(r * 0.12, -r),
					at + Vector2(r * 0.6, r * 0.1)
				],
				ink
			)
			ci.draw_circle(at + Vector2(0, r * 0.3), r * 0.36, teal, true, -1.0, true)
		&"chassis":
			ci.draw_line(at + Vector2(0, -r * 0.85), at + Vector2(0, r * 0.85), ink, r * 0.5)
			ci.draw_line(at + Vector2(-r * 0.85, 0), at + Vector2(r * 0.85, 0), ink, r * 0.5)
		&"second_card":
			ci.draw_rect(
				Rect2(at + Vector2(-r * 0.2, -r * 0.9), Vector2(r, r * 1.4)), ink, false, w
			)
			ci.draw_rect(Rect2(at + Vector2(-r * 0.8, -r * 0.5), Vector2(r, r * 1.4)), ink)
		_:
			var ring: PackedVector2Array = []
			for k: int in 7:
				@warning_ignore("return_value_discarded")
				ring.append(at + Vector2.from_angle(TAU * k / 6.0) * r * 0.8)
			ci.draw_polyline(ring, ink, w * 1.6, true)


## `risk` of five diamonds inked in: vermilion is the danger ink.
static func risk(ci: CanvasItem, count: int, right: Vector2, r: float, ink: Color) -> void:
	for k: int in 5:
		var at: Vector2 = right - Vector2((4 - k) * r * 2.3 + r, 0)
		var ring: PackedVector2Array = [
			at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)
		]
		if k < count:
			ci.draw_colored_polygon(ring, PaletteTokens.shared().color(&"vermilion"))
		@warning_ignore("return_value_discarded")
		ring.append(ring[0])
		ci.draw_polyline(ring, Color(ink, 1.0 if k < count else 0.45), 2.0, true)
