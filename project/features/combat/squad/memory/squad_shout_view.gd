class_name SquadShoutView
extends RefCounted
## n43 hunters: a cop's line on a scrap of cream paper over his head (SquadShout), inked like the
## HUD's plates, with a tail down to the man who says it. It pops in, leans a little and is gone in
## a second and a half. Painted by SquadMarksView in the fight's world, so it rides the camera.

const SIZE_PX: int = 24
const RISE_PX: float = 52.0
const PAD: Vector2 = Vector2(11, 6)
const EDGE_PX: float = 4.0
const POP_TICKS: float = 7.0
const FADE_TICKS: float = 12.0
const LEAN: float = -0.06


static func paint(view: Node2D, arena: CombatArena) -> void:
	var tactics: SquadTactics = arena.squad_ai.pit.tactics if arena.squad_ai != null else null
	if tactics == null or tactics.playbook == null:
		return
	var shout: SquadShout = tactics.playbook.shout
	if not shout.live(arena.tick):
		return
	for h: Fighter in arena.hostiles:
		if h.id == shout.who and h.alive():
			var head: Vector2 = FoeStunView.px(h.pos + Vector2.UP * SquadMarksView.HEAD_M)
			_plate(view, head, Loc.t(shout.key), arena.tick - shout.since)


static func _plate(view: Node2D, head: Vector2, words: String, age: int) -> void:
	var font: Font = ThemeDB.fallback_font
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	var wide: float = font.get_string_size(words, left, -1, SIZE_PX).x
	var pop: float = 1.0 + 0.3 * (1.0 - clampf(age / POP_TICKS, 0.0, 1.0))
	var alpha: float = clampf((SquadShout.SHOW_TICKS - age) / FADE_TICKS, 0.0, 1.0)
	var pal: PaletteTokens = PaletteTokens.shared()
	var ink: Color = Color(pal.color(&"ink"), alpha)
	var half: Vector2 = Vector2(wide * 0.5, SIZE_PX * 0.5) + PAD
	# The side edges are cut unevenly, and the tail leaves the bottom edge toward the head.
	var shape: PackedVector2Array = PackedVector2Array(
		[
			Vector2(-half.x + 3, -half.y),
			Vector2(half.x, -half.y + 2),
			Vector2(half.x - 4, half.y),
			Vector2(9, half.y),
			Vector2(-2, half.y + 14),
			Vector2(-5, half.y),
			Vector2(-half.x, half.y - 2),
			Vector2(-half.x + 3, -half.y)
		]
	)
	view.draw_set_transform(head + Vector2.UP * RISE_PX, LEAN, Vector2.ONE * pop)
	view.draw_colored_polygon(shape, Color(pal.color(&"paper"), alpha))
	view.draw_polyline(shape, ink, EDGE_PX, true)
	var base: Vector2 = Vector2(-wide * 0.5, SIZE_PX * 0.36)
	# The fallback face has no bold cut: a thin ink edge in the ink colour makes one.
	view.draw_string_outline(font, base, words, left, -1, SIZE_PX, 2, ink)
	view.draw_string(font, base, words, left, -1, SIZE_PX, ink)
	view.draw_set_transform(Vector2.ZERO)
