class_name RewireCounter09
extends RewirePrint09
## Show the dealer's price before an exchange and the deterministic reply
## before committing a card. Never peek into the draw pile or count a bonus.
var d: RewireClock09
var mouse: bool
var target := RewireGrid09.EMPTY
var _target := RewireGrid09.EMPTY
var _receipt := RewireForecast09.new()
var _pick: int = -2
var _night: bool
var _turn: int
var _plays: int
var _walked: int


func _draw() -> void:
	match d.stage:
		STAGE.HAND:
			_quote()
		STAGE.DRAFT, STAGE.TAKE:
			_sell()
		STAGE.END:
			_final()


func _quote() -> void:
	if d.pick < 0:
		return
	var end: bool = d.pick == d.END_TURN
	if not end:
		var card: int = d.shoe.hand[d.pick]
		var at: Vector2i = d.grid.hero if target == d.grid.EMPTY else target
		end = d.COST[card] > d.energy or not d.grid.legal(card, at)
	if (
		_target != target
		or _walked != d.grid.walked
		or _turn != d.turn
		or _pick != d.pick
		or _night != d.shoe.night
		or _plays != d.plays
	):
		_target = target
		_walked = d.grid.walked
		_pick = d.pick
		_turn = d.turn
		_night = d.shoe.night
		_plays = d.plays
		_receipt.quote(d, -1 if end else d.shoe.hand[d.pick], target)
	if not _receipt.valid:
		return
	var tint: Color = HEAT if not _receipt.rivet else MINT
	var screen := Rect2(468, 12, 364, 66)
	panel(screen, INK, 16., tint, 3.)
	var key: StringName = &"REWIRE__IF_END" if end else &"REWIRE__IF_PLAY"
	if target != d.grid.EMPTY:
		key = &"REWIRE__IF_MOVE_END" if end else &"REWIRE__IF_MOVE"
	if _receipt.locks >= 3 and _receipt.rivet:
		key = &"REWIRE__BANK"
	label(tr(key), Vector2(650, 31), 16, PALE, 343.)
	var row: Dictionary = {"hp": _receipt.rivet, "house": _receipt.house}
	title(tr(&"REWIRE__AFTER").format(row), Vector2(650, 58), 22, tint, 335.)


func _sell() -> void:
	var ticket: RewirePledge09 = d.pledge
	var taken: bool = d.stage == STAGE.TAKE
	if ticket.target < 0 or (taken and ticket.paid < 0):
		return
	var on: bool = ticket.armed or taken
	var allowed: bool = ticket.available(d.hp)
	var tint: Color = HEAT if on else GOLD if allowed else GRAY
	var box: Rect2 = RewireInput09.PAWN
	panel(box, INK, 15., tint, 4.)
	var center: Vector2 = box.get_center()
	var hand: String = Loc.t(&"REWIRE__FINGER" if not taken else &"REWIRE__OBTAINED")
	title(hand, center + Vector2.UP * 48, 20, tint, box.size.x - 20.)
	var text: String = tr(&"REWIRE__COST").format({"n": ticket.HULL, "bonus": ticket.BONUS})
	label(text, center + Vector2.UP * 16, 16, PAPER, box.size.x - 20.)
	var burned: String = tr(RewireShoe09.NAME[ticket.target])
	label(
		tr(&"REWIRE__BURN").format({"card": burned}),
		center + Vector2.DOWN * 9,
		16,
		PAPER,
		box.size.x - 20.
	)
	var key: StringName = &"REWIRE__UNSELL" if on else &"REWIRE__SELL"
	if taken:
		key = &"REWIRE__SOLD"
	elif not allowed:
		key = &"REWIRE__TOO_LOW"
	var hint: String = tr(key)
	if allowed and not taken:
		hint = tr(&"REWIRE__SELECT" if mouse else &"REWIRE__DOWN").format({"name": hint})
	title(hint, center + Vector2.DOWN * 45, 16, tint, box.size.x - 19.)
	if not taken:
		_bark(Loc.t(&"REWIRE__CUT" if on else &"REWIRE__OFFER"), tint)


func _bark(copy: String, tint: Color) -> void:
	var rect := Rect2(467., 12., 364., 66.)
	panel(rect, INK, 15., tint, 3.)
	var tail := Vector2(782., 74.)
	draw_colored_polygon(
		PackedVector2Array([tail, tail + Vector2(31, 16), tail + Vector2(23, 0)]), tint
	)
	label(copy, rect.get_center(), 18, PAPER, 341.)


func _final() -> void:
	if d.age < 18:
		return
	if d.vault >= 3 and d.hp > 0:
		return
	var text: String = Loc.t(&"REWIRE__REPO" if d.hp else &"REWIRE__HUMAN")
	var area := Rect2(394., 646., 492., 43.)
	panel(area, INK, 16., HEAT, 3.)
	label(text, area.get_center(), 20, PAPER, 458.)
