class_name RewireNotes09
extends RewirePrint09
var d: RewireClock09
var mouse: bool
var pad: bool
var aiming: bool
var destination := RewireGrid09.EMPTY


func _draw() -> void:
	match d.stage:
		STAGE.HAND:
			_hand()
		STAGE.DRAFT, STAGE.TAKE:
			_draft()
		STAGE.PLAY, STAGE.REPLY:
			_time()
		STAGE.DRAW:
			_label_turn()
		STAGE.END:
			_finish()


func _hand() -> void:
	if destination != d.grid.EMPTY:
		_move()
		return
	if aiming:
		var nav: String = tr(&"REWIRE__NAV").format({"key": ActionLabels.name_of(&"melee", pad)})
		_ribbon(nav, tr(&"REWIRE__PAD_A" if pad else &"REWIRE__CONFIRM"), MINT)
		return
	var copy: String = tr(&"REWIRE__END_MORE")
	var tint: Color = PAPER
	if d.pick != d.END_TURN:
		var id: int = d.shoe.hand[d.pick]
		copy = _tip(id)
		if not d.grid.legal(id, d.grid.hero):
			copy = tr(&"REWIRE__MOVE_CLOSER" if id != CARD.ROLL else &"REWIRE__MOVE_RANGE")
			tint = GOLD
		if d.COST[id] > d.energy:
			copy = tr(&"REWIRE__HELP")
			tint = GOLD
	var name_key: StringName = &"REWIRE__PAD" if pad else &"REWIRE__HAND"
	var tip: String = tr(&"REWIRE__HAND_CLICK" if mouse else name_key)
	_ribbon(copy, tip, tint)


func _move() -> void:
	var price: int = d.grid.costs[destination]
	var data: Dictionary = {"cost": price, "left": d.grid.left - price}
	var key: StringName = &"REWIRE__ROUTE"
	var tint: Color = MINT
	if d.pick != d.END_TURN:
		var card: int = d.shoe.hand[d.pick]
		if d.COST[card] > d.energy:
			key = &"REWIRE__NO_ENERGY"
			tint = GOLD
		elif not d.grid.legal(card, destination):
			key = &"REWIRE__UNREACHABLE"
			tint = GOLD
		elif RewireShoe09.attacks(card):
			data["n"] = d.preview(card, false, destination)
			data["card"] = tr(RewireShoe09.NAME[card])
			key = &"REWIRE__SET_UP"
	var hint: StringName = &"REWIRE__PAD_A" if pad else &"REWIRE__CONFIRM"
	_ribbon(tr(key).format(data), tr(&"REWIRE__WALK" if mouse else hint), tint)


func _tip(card: int) -> String:
	var low: int = d.preview(card)
	var high: int = d.preview(card, true)
	var message: StringName = RewireShoe09.HELP[card]
	if (
		card == CARD.BREAKER
		and d.grid.legal(card, d.grid.hero)
		and d.grid.displacement(card, d.grid.hero) == d.grid.house
	):
		message = &"REWIRE__JAM"
	return tr(message).format({"n": low, "high": high})


func _ribbon(copy: String, hint: String, tint: Color) -> void:
	var r := Rect2(267, 750, 766, 43)
	panel(r, INK, 16., PALE, 2.)
	var split := Vector2(812, 771)
	draw_line(split - Vector2.DOWN * 12, split + Vector2.DOWN * 12, SLATE, 3.)
	label(copy, Vector2(542, 771), 18, tint, 518.)
	label(hint, Vector2(917, 771), 15, MINT, 177.)


func _draft() -> void:
	var chosen: bool = d.stage == STAGE.TAKE
	var tag: StringName = &"REWIRE__ADDED" if chosen else &"REWIRE__DRAFT"
	var rect := Rect2(232, 12, 214, 66)
	panel(rect, INK, 16., GOLD, 3.)
	title(tr(tag), rect.get_center() - Vector2(0, 11), 22, GOLD, 193.)
	label(tr(&"REWIRE__DRAFT_TIP"), rect.get_center() + Vector2(0, 14), 16, PALE, 191.)
	var key: StringName = &"REWIRE__PAD_A" if pad else &"REWIRE__CONFIRM"
	if mouse:
		key = &"REWIRE__MOUSE"
	_ribbon(_tip(d.shoe.offers[d.pick]), tr(key), PAPER)


func _time() -> void:
	var player: bool = d.stage == STAGE.PLAY
	var age: float = d.age - d.contact
	var precise: bool = age >= -2 * d.tolerance() and age <= 0
	var key: StringName = &"REWIRE__PLAY_TAP" if player else &"REWIRE__DEFEND_TAP"
	if mouse:
		key = &"REWIRE__PLAY_CLICK" if player else &"REWIRE__DEFEND_CLICK"
	elif pad:
		key = &"REWIRE__PAD_TAP" if player else &"REWIRE__PAD_DEFEND"
	if d.tapped:
		key = &"REWIRE__PERFECT" if d.precise else &"REWIRE__EARLY"
	if d.flipped and not player:
		key = &"REWIRE__REVERSAL"
	var center := Vector2(683, 45)
	if not player:
		center.y = 549
	var color: Color = MINT if precise or d.precise or d.flipped else GOLD
	var spot: Vector2 = Vector2(545, 45) if player else center - Vector2(0, 54)
	if age < 0 and not d.tapped and not (d.flipped and not player):
		_pulse(spot, age, color)
	elif not player and not d.flipped:
		shield(spot, 28., MINT if d.precise else PALE)
	if age <= 0 or d.tapped or d.flipped:
		var tag := Rect2(center - Vector2(98, 18), Vector2(196, 36))
		panel(tag, INK, 15., color, 2.)
		title(tr(key), center, 18, color, 171.)
	if not player:
		_incoming()


func _pulse(p: Vector2, age: float, col: Color) -> void:
	var radius: float = 22. - (age + d.tolerance()) * .565
	disc(p, 31., Color(INK, .84))
	draw_arc(p, 22., 0, TAU, 45, Color(MINT, .76), 12., true)
	draw_arc(p, radius, 0, TAU, 64, INK, 8., true)
	draw_arc(p, radius, 0, TAU, 64, col, 4., true)
	bolt(p, 13., PAPER)


func _incoming() -> void:
	var col: Color = MINT if d.flipped else HEAT
	var p := Vector2(645, 631)
	var rect := Rect2(p - Vector2(84, 46), Vector2(168, 92))
	panel(rect, INK, 22., col, 5.)
	var name_key: StringName = d.INTENT[d.index()]
	title(tr(name_key).to_upper(), p - Vector2(0, 18), 23, PALE, 142.)
	var line: String = str(d.intent())
	if d.HITS[d.index()] > 1:
		line = tr(&"REWIRE__INTENT_HITS").format({"n": d.intent(), "count": d.HITS[d.index()]})
	label(line, p + Vector2(0, 13), 28, col)
	bolt(p + Vector2(-60, 11), 15., col)
	bolt(p + Vector2(60, 11), 15., col)


func _label_turn() -> void:
	var text: String = tr(&"REWIRE__POWER" if d.turn == 5 else &"REWIRE__DEAL")
	if d.turn >= 7 and d.turn % 3 == 1:
		text = tr(&"REWIRE__GROW").format({"n": d.stakes()})
	var area := Rect2(498, 26, 284, 53)
	panel(area, INK, 11., GOLD, 3.)
	title(text, area.get_center(), 24, PALE, 251.)


func _finish() -> void:
	var good: bool = d.hp > 0
	var tag: StringName = &"REWIRE__WIN" if good else &"REWIRE__LOSS"
	if d.vault >= 3 and good:
		tag = &"REWIRE__BANK"
	var data: Dictionary = {"turns": d.turn, "cards": d.plays, "perfect": d.boosts}
	var tint: Color = MINT if good else HEAT
	var rise: float = smoothstep(0., 26., d.age)
	var center := Vector2(640, 538 + 368 * (1. - rise))
	var rect := Rect2(center - Vector2(299, 74), Vector2(598, 148))
	halo(rect, tint, 24., 5.)
	panel(rect, INK, 24., PALE, 5.)
	title(tr(tag), center - Vector2(0, 17), 51, tint, 536.)
	var key: StringName = &"REWIRE__CLOSE_NIGHT" if d.shoe.night else &"REWIRE__CLOSE"
	label(tr(key).format(data), center + Vector2(0, 33), 20, PALE, 515.)
