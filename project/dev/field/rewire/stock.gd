class_name RewireStock09
extends RewirePrint09
## View the real pile order without affecting the hand or consuming an action.
var d: RewireClock09
var mouse: bool


func _draw() -> void:
	draw_rect(Rect2(-960, -600, 3200, 2000), Color(.021, .017, .089, .621))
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
