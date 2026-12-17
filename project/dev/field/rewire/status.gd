extends RefCounted
## Board commands and the tactical consequences of the current play.
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
var d: RewireClock09
var mouse: bool
var aiming: bool


func draw(h: RewireReadout09) -> void:
	d = h.d
	if d.stage in [STAGE.TAKE, STAGE.DRAFT]:
		return
	mouse = h.mouse
	aiming = h.aiming
	var target: Vector2i = h.target
	var g: RewireGrid09 = d.grid
	var candidate: Vector2i = g.hero if g.order(target) < 0 else target
	var gap: int = g.distance(candidate, g.house)
	var info := Rect2(232, 12, 214, 66)
	h.panel(info, h.INK, 16., h.SKY, 2.)
	var p: Vector2 = info.get_center()
	var text: String = tr(&"REWIRE__STEPS").format({"n": g.left})
	h.title(text, p + Vector2(-51, -14), 19, h.MINT if g.left else h.GRAY, 96.)
	h.title(tr(&"REWIRE__RANGE").format({"n": gap}), p + Vector2(53, -14), 19, h.PALE, 86.)
	h.draw_line(p + Vector2(0, -24), p + Vector2(0, -6), h.SLATE, 3.)
	var key: StringName = _instruction(g)
	var tip: String = tr(key)
	if key == &"REWIRE__MAP":
		tip = tip.format({"key": ActionLabels.name_of(&"melee", h.pad)})
	h.label(tip, p + Vector2(0, 14), 16, h.PAPER, 186.)
	if d.stage not in [STAGE.HAND, STAGE.STEP]:
		return
	var danger: bool = g.exposed(candidate) and not d.flipped
	var bar := Rect2(16, 159, 154, 40)
	var text_key: StringName = &"REWIRE__EXPOSED" if danger else &"REWIRE__EVADE"
	if d.flipped:
		text_key = &"REWIRE__REVERSAL"
	h.panel(bar, h.INK, 10., h.HEAT if danger else h.MINT, 3.)
	h.title(tr(text_key), bar.get_center(), 17, h.PALE, 136.)
	var spot := Rect2(1115, 159, 143, 40)
	var bonus: bool = g.PORTS.has(candidate)
	h.panel(spot, h.GOLD if bonus else h.INK, 10., h.GOLD, 3.)
	h.bolt(spot.get_center() + Vector2(-48, 0), 14., h.INK if bonus else h.GOLD)
	h.title(
		tr(&"REWIRE__HOT"), spot.get_center() + Vector2(16, 0), 17, h.INK if bonus else h.GOLD, 94.
	)


func _instruction(g: RewireGrid09) -> StringName:
	match d.stage:
		STAGE.HAND:
			return _move_tip(g)
		STAGE.STEP:
			return &"REWIRE__SHIFT"
		STAGE.DRAW:
			return _draw_tip(g)
		STAGE.REPLY:
			return &"REWIRE__REVERSAL" if d.flipped else &"REWIRE__RETURN"
	return _play_tip(g)


func _move_tip(g: RewireGrid09) -> StringName:
	if not g.left:
		if d.shoe.hand.has(CARD.DASH) and d.energy >= d.COST[CARD.DASH]:
			return &"REWIRE__REACH"
		return &"REWIRE__SPENT"
	if aiming:
		return &"REWIRE__PICK_HEX"
	return &"REWIRE__CLICK_HEX" if mouse else &"REWIRE__MAP"


func _draw_tip(g: RewireGrid09) -> StringName:
	var change: int = g.distance(g.hero, g.house) - g.distance(g.hero, g.prior)
	if not change:
		return &"REWIRE__DEAL"
	return &"REWIRE__CLOSE_IN" if change < 0 else &"REWIRE__BACK_OFF"


func _play_tip(g: RewireGrid09) -> StringName:
	match d.card:
		CARD.PUNCH:
			return &"REWIRE__ADJACENT" if g.distance(g.hero, g.house) == 1 else &"REWIRE__STRIKE"
		CARD.ROLL:
			return &"REWIRE__GUN"
		CARD.BREAKER:
			var jam: bool = (
				g.contact == g.EMPTY
				if d.age >= d.contact
				else g.displacement(d.card, g.hero) == g.house
			)
			return &"REWIRE__CRUSH" if jam else &"REWIRE__SHOVE"
		CARD.MAGNET:
			return &"REWIRE__SNATCH"
	return RewireShoe09.NAME[d.card]
