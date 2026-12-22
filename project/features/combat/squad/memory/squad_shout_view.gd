class_name SquadShoutView
extends RefCounted
## n43 hunters: a cop's line lettered over his head (SquadShout): cream capitals with a heavy ink
## edge, leaning like a shout, popping in and dropping away. Painted by SquadMarksView in the
## fight's world, so it rides the camera and belongs to a man.

const SIZE_PX: int = 22
const EDGE_PX: int = 9
const RISE_PX: float = 34.0
const POP_TICKS: float = 7.0
const FADE_TICKS: float = 14.0
const LEAN: float = -0.07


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
			_letter(view, head, Loc.t(shout.key), arena.tick - shout.since)


static func _letter(view: Node2D, head: Vector2, words: String, age: int) -> void:
	var font: Font = ThemeDB.fallback_font
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	var wide: float = font.get_string_size(words, left, -1, SIZE_PX).x
	var pop: float = 1.0 + 0.35 * (1.0 - clampf(age / POP_TICKS, 0.0, 1.0))
	var alpha: float = clampf((SquadShout.SHOW_TICKS - age) / FADE_TICKS, 0.0, 1.0)
	view.draw_set_transform(head + Vector2.UP * RISE_PX, LEAN, Vector2.ONE * pop)
	var at: Vector2 = Vector2(-wide * 0.5, 0.0)
	var pal: PaletteTokens = PaletteTokens.shared()
	var ink: Color = Color(pal.color(&"ink"), alpha)
	var fill: Color = Color(pal.color(&"paper"), alpha)
	view.draw_string_outline(font, at, words, left, -1, SIZE_PX, EDGE_PX, ink)
	view.draw_string(font, at, words, left, -1, SIZE_PX, fill)
	view.draw_set_transform(Vector2.ZERO)
