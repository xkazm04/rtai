class_name RouteCard
extends Button
## One way on, on the HUD's memo paper: the block's plan from above, the foes that hold it, what
## is asked, what it pays and how risky it is.

const SIZE: Vector2 = Vector2(372, 452)
const INK: Color = HudArt.INK
const PAD: float = 34.0
## The memo's tape and torn head: everything on the card starts below them.
const HEAD: float = 26.0
const PLAN: Rect2 = Rect2(34, 66, 304, 84)
const FEET_Y: float = 236.0
const FIGURE_PX: float = 74.0
const FIGURES: int = 4
## Room for "x12" right of a figure.
const COUNT_PX: float = 34.0
## Pay and risk stand on a label of their own: the paper's hatching would run through the marks.
const LABEL: Rect2 = Rect2(PAD - 7, 356, 372 - PAD * 2 + 14, 36)
const LABEL_INK: Color = Color("#f4e9d4")

var block: RouteBlock
var roster: Array[StringName] = []
## The block's template at x = 0 (null: the street keeps the block it has laid).
var plan: GauntletSegment
var art: HudArt
var slot: int = 0
var _place: String
var _goal: String
var _ask: String
var _pay: String
var _crowd: String


func _ready() -> void:
	flat = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = SIZE
	_place = tr("ROUTE__PLACE__%s" % String(block.place).to_upper())
	_goal = tr("ROUTE__GOAL__%s" % String(block.goal.id).to_upper())
	_ask = ask_of(block)
	_pay = tr("ROUTE__PAY__%s" % String(block.reward_id()).to_upper())
	_crowd = tr("ROUTE__CROWD__%s" % String(block.crowd_id()).to_upper())
	if block.goal.group > 0 and not block.boss:
		_crowd = tr("ROUTE__MORE").format({"crowd": _crowd})
	accessibility_name = tr("ROUTE__CARD_NAME").format(
		{"place": _place, "crowd": _crowd, "goal": _goal, "pay": _pay, "risk": block.risk()}
	)


static func ask_of(p_block: RouteBlock) -> String:
	var key: String = "ROUTE__ASK__%s" % String(p_block.goal.id).to_upper()
	return TranslationServer.translate(key).format({"seconds": p_block.goal.seconds})


func _draw() -> void:
	if art == null:
		return
	var paper: Texture2D = art.texture(art.memo_art)
	HudView.nine(self, paper, Rect2(Vector2.ZERO, size), art.memo_margin_px, art.memo_scale)
	draw_set_transform(Vector2(0, HEAD))
	_say(Vector2(PAD, 54), _place, size.x - PAD * 2 - 40, 24)
	_draw_key()
	if plan != null:
		_draw_plan()
	_draw_figures()
	_say(Vector2(PAD, 262), _crowd, size.x - PAD * 2, 22)
	draw_line(Vector2(PAD, 273), Vector2(size.x - PAD, 273), Color(INK, 0.4), 1.0)
	RouteGlyph.goal(self, block.goal.id, Vector2(PAD + 15, 299), 15.0, INK)
	_say(Vector2(PAD + 42, 308), _goal, size.x - PAD * 2 - 42, 27)
	_say(Vector2(PAD, 338), _ask, size.x - PAD * 2, 22)
	draw_rect(LABEL.grow(1.5), INK)
	draw_rect(LABEL, LABEL_INK)
	RouteGlyph.pay(self, block.reward_id(), Vector2(PAD + 11, 374), 12.0, INK)
	_say(Vector2(PAD + 32, 382), _pay, 164, 23)
	RouteGlyph.risk(self, block.risk(), Vector2(size.x - PAD - 2, 374), 8.5, INK)
	draw_set_transform(Vector2.ZERO)
	if has_focus() or is_hovered():
		draw_rect(Rect2(Vector2(8, 9), size - Vector2(16, 17)), INK, false, 3.0)


func _say(at: Vector2, words: String, width: float, px: int) -> void:
	var font: Font = ThemeDB.fallback_font
	while px > 14 and font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		px -= 1
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, width, px, INK)


func _draw_key() -> void:
	var key: Rect2 = Rect2(size.x - PAD - 32, 29, 32, 31)
	draw_rect(key, INK)
	draw_string(
		ThemeDB.fallback_font,
		key.position + Vector2(0, 23),
		tr("GAUNTLET__SLOT").format({"slot": slot + 1}),
		HORIZONTAL_ALIGNMENT_CENTER,
		key.size.x,
		20,
		Color.WHITE
	)


## The block from above: the road between its kerbs, its cover as solid ink (high) or an open box
## (low), a crossing's bars. Rivet walks in from the left.
func _draw_plan() -> void:
	draw_rect(PLAN, Color(INK, 0.1))
	draw_line(PLAN.position, Vector2(PLAN.end.x, PLAN.position.y), INK, 3.0)
	draw_line(Vector2(PLAN.position.x, PLAN.end.y), PLAN.end, INK, 3.0)
	var road: Rect2 = plan.road_bounds(0.0)
	var k: Vector2 = PLAN.size / Vector2(plan.length_m, road.size.y)
	for x: float in range(2, int(plan.length_m) - 1, 4):
		var at: Vector2 = PLAN.position + Vector2(x * k.x, PLAN.size.y * 0.5)
		draw_line(at, at + Vector2(1.6 * k.x, 0), Color(INK, 0.4), 1.5)
	if plan.crossing.has_area():
		for bar: int in 7:
			var y: float = PLAN.position.y + PLAN.size.y * (bar + 0.5) / 7.0
			var left: float = PLAN.position.x + plan.crossing.position.x * k.x
			var bar_w: float = plan.crossing.size.x * k.x
			draw_rect(Rect2(left, y - 3, bar_w, 6), Color(INK, 0.35))
	for prop: ArenaStation.Prop in plan.station.props:
		if prop.kind == "wall_high" and prop.size.x >= plan.length_m:
			continue
		var from: Vector2 = prop.at - prop.size * 0.5 - road.position
		var box: Rect2 = Rect2(PLAN.position + from * k, prop.size * k).intersection(PLAN)
		draw_rect(box, INK if prop.kind != "cover_low" else Color(INK, 0.3))
		draw_rect(box, INK, false, 2.0)


func _draw_figures() -> void:
	var line: Array[StringName] = RouteFigures.line_up(roster, FIGURES)
	if line.is_empty():
		return
	var step: float = (size.x - PAD * 2) / line.size()
	var k: float = 10.0  # one scale for all of them, so a big man looks big
	for kind: StringName in line:
		var seen: Texture2D = RouteFigures.of(kind)
		if seen != null:
			k = minf(k, minf(FIGURE_PX / seen.get_height(), (step - COUNT_PX) / seen.get_width()))
	for i: int in line.size():
		var tex: Texture2D = RouteFigures.of(line[i])
		var x: float = PAD + step * i
		if tex != null:
			var box: Vector2 = tex.get_size() * k
			draw_texture_rect(tex, Rect2(Vector2(x, FEET_Y - box.y), box), false)
			x += box.x + 2.0
		var count: int = roster.count(line[i])
		_say(Vector2(x, FEET_Y), tr("ROUTE__TIMES").format({"count": count}), COUNT_PX, 22)
