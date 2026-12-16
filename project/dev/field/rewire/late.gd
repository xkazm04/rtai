class_name RewireLate09
extends RewirePrint09
## Optional Red-eye rule. Hold the leftmost unplayed card over the deal.
var d: RewireClock09
var hand: RewireHand09


func _draw() -> void:
	if d.stage == STAGE.END:
		return
	if d.vault and d.stage == STAGE.HAND:
		_message()
	if not d.shoe.night:
		return
	var x: float = 203. if d.vault else 23.
	var badge := Rect2(x, 25, 163, 39)
	panel(badge, INK, 13., Color("abacff"), 3.)
	disc(Vector2(x + 28, 44), 12., PALE)
	disc(Vector2(x + 33, 38), 11., INK)
	title(tr(&"REWIRE__REDEYE"), Vector2(x + 93, 44), 21, PAPER, 103.)
	if d.stage == STAGE.HAND and not d.shoe.hand.is_empty():
		var card: RewireCard09 = hand.faces[0]
		var point: Vector2 = card.transform * Vector2(38, -100)
		if d.pick == 0:
			point = card.transform * Vector2(27, 122)
		_mark(point, tr(&"REWIRE__CARRY"), 69.)
	elif d.shoe.carried >= 0:
		_mark(Vector2(99, 438), tr(&"REWIRE__CARRIED"), 102.)
		var id: int = d.shoe.carried
		label(tr(RewireShoe09.NAME[id]), Vector2(99, 466), 16, PALE, 114.)


func _mark(point: Vector2, text: String, w: float) -> void:
	var tag := Rect2(point - Vector2(w * .5, 12), Vector2(w, 24))
	panel(tag, INK, 7., GOLD, 2.)
	title(text, point, 14, GOLD, w - 12.)


func _message() -> void:
	var rect := Rect2(22, 72, 345, 32)
	panel(rect, INK, 7., GOLD, 1.8)
	label(tr(&"REWIRE__LOCK_TIP"), rect.get_center(), 16, PALE, 327.)
