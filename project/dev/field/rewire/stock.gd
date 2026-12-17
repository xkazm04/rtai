class_name RewireStock09
extends RewirePrint09
## View the real pile order without affecting the hand or consuming an action.
var d: RewireClock09
var mouse: bool


func _draw() -> void:
	draw_rect(Rect2(-960, -600, 3200, 2000), Color(.021, .017, .089, .621))
	_rules()
	var field := Rect2(79, 106, 1122, 588)
	panel(field, INK, 26., PALE, 5.)
	var blue := Rect2(99, 123, 1082, 80)
	panel(blue, DARK, 18., SLATE, 3.)
	title(tr(&"REWIRE__DECK_TITLE"), Vector2(262, 162), 33, MINT, 275.)
	label(tr(&"REWIRE__DECK_DRAFT"), Vector2(701, 162), 18, PAPER, 557.)
	var count: int = d.shoe.STOCK.size() + d.shoe.additions.size() - d.pledge.removed.size()
	var tag := Rect2(1007, 144, 157, 38)
	panel(tag, INK, 13., GOLD, 2.)
	label(tr(&"REWIRE__DECK_CARD").format({"n": count}), tag.get_center(), 19, PALE)
	_line(d.shoe.pile, tr(&"REWIRE__DECK_NEXT"), 238, MINT)
	_line(d.shoe.tray, tr(&"REWIRE__DECK_USED"), 434, GOLD)
	label(tr(&"REWIRE__DECK_TIP"), Vector2(560, 643), 17, PAPER, 887.)
	var hint: StringName = &"REWIRE__DECK_CLICK" if mouse else &"REWIRE__DECK_CLOSE"
	label(tr(hint), Vector2(1072, 643), 18, MINT, 168.)
	if d.first_choice():
		_switch()


func _switch() -> void:
	var area: Rect2 = RewireInput09.SWITCH
	var night: bool = d.shoe.night
	var tint: Color = MINT if night else GOLD
	panel(area, DARK, 18., tint, 3.)
	var key: StringName = &"REWIRE__REDEYE_ON" if night else &"REWIRE__REDEYE_OFF"
	label(tr(key), Vector2(261, 737), 21, tint, 224.)
	var desc: StringName = &"REWIRE__TRIAL_ACTIVE" if night else &"REWIRE__TRADE"
	label(tr(desc), Vector2(752, 737), 17, PALE, 727.)


func _line(pile: Array[int], heading: String, y: int, col: Color) -> void:
	var area := Rect2(104, y + 25, 1072, 139)
	panel(area, DARK, 18., SLATE, 3.)
	title(heading, Vector2(199, y), 20, col, 174.)
	draw_line(Vector2(293, y), Vector2(1164, y), SLATE, 2., true)
	if pile.is_empty():
		label(tr(&"REWIRE__DECK_EMPTY"), area.get_center(), 23, GRAY)
		return
	var step: float = minf(117., 1036. / pile.size())
	for i: int in pile.size():
		var p := Vector2(125. + step * (.5 + i), y + 79)
		_entry(p, pile[i], minf(92., step - 8.), col)


func _entry(p: Vector2, id: int, width: float, col: Color) -> void:
	var pic := Rect2(p - Vector2.ONE * width * .5, Vector2.ONE * width)
	var tile: Vector2 = RewireCard09.PANELS.get_size() / Vector2(4, 3)
	var uv := Rect2(tile * Vector2(id % 4, id >> 2), tile)
	panel(pic.grow(3.), col, 5.)
	draw_texture_rect_region(RewireCard09.PANELS, pic, uv.grow(-3.))
	var spot: Vector2 = pic.position + Vector2(5., 6.)
	disc(spot, 16., INK)
	disc(spot, 13., HEAT)
	number(RewireShoe09.COST[id], spot, 16, PAPER, 2)
	title(tr(RewireShoe09.NAME[id]), p + Vector2.DOWN * 62., 15, PAPER, width + 7.)


# A field guide lives with the piles. Reading the board here never runs
# the timing clock of an attack or spends a movement point.
func _rules() -> void:
	var area := Rect2(79, 17, 1122, 73)
	panel(area, INK, 18., PALE, 3.)
	var labels: Array[StringName] = [
		&"REWIRE__RULE_MOVE", &"REWIRE__RULE_HIT", &"REWIRE__RULE_LANE", &"REWIRE__RULE_PORT"
	]
	var body: Array[StringName] = [
		&"REWIRE__RULE_COST", &"REWIRE__RULE_LEGAL", &"REWIRE__RULE_MISS", &"REWIRE__RULE_DAMAGE"
	]
	var colors: Array[Color] = [MINT, MINT, HEAT, GOLD]
	for i: int in 4:
		var x: float = area.position.x + area.size.x * .25 * i
		if i:
			draw_line(Vector2(x, 32), Vector2(x, 76), SLATE, 3., true)
		_key(Vector2(x + 43., 53.), i, colors[i])
		var pos := Vector2(x + 171., 41.)
		title(tr(labels[i]), pos, 19, colors[i], 196.)
		label(tr(body[i]), pos + Vector2(0, 23), 15, PALE, 197.)


func _key(point: Vector2, symbol: int, tint: Color) -> void:
	draw_set_transform(point)
	var rim := PackedVector2Array()
	for i: int in 7:
		var dir := Vector2.from_angle(PI * (float(i) / 3. + .5))
		@warning_ignore("return_value_discarded")
		rim.append(dir * Vector2(31, 24))
	draw_colored_polygon(rim.slice(0, 6), Color(tint, .16))
	draw_polyline(rim, tint, 2.5, true)
	if symbol <= 1:
		disc(Vector2.ZERO, 4., tint)
	if symbol == 1:
		for side: int in [-1, 1]:
			var p := Vector2(18 * side, 0)
			var v := Vector2(6 * side, 7)
			draw_polyline([p - v, p, p - v * Vector2(1, -1)], tint, 2.6, true)
	elif symbol == 2:
		for i: int in range(-2, 3):
			var p := Vector2(i * 7, 0)
			draw_line(p - Vector2(3, -6), p + Vector2(3, -6), GOLD, 3., true)
	elif symbol == 3:
		bolt(Vector2.ZERO, 17., tint)
	draw_set_transform(Vector2.ZERO)
