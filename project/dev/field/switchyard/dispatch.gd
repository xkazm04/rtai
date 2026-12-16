extends RefCounted
## The Rivet portrait uses the exact campaign art. Keep a quiet opening
## and leave the sight line from Rivet to the next landing completely clear.

const RIVET := preload("res://features/characters/art/view/p55/rivet_bust_card.png")
const PAPER := Color("fff5d6")
const INK := Color("151932")
const OJ := Color("ff711d")
const GOLD := Color("ffbe28")
var _line: String
var _remaining: int
var _cooldown: int
var _seen: Array[StringName] = []
var _repairs: int


func sync(f: YardRunner) -> bool:
	var old := _remaining
	_remaining = maxi(0, _remaining - 1)
	_cooldown = maxi(0, _cooldown - 1)
	if f.hurt == 23:
		_say(&"YARD__FLAT" if f.last_drop.y < f.SEAS else &"YARD__SALT")
	elif f.coins.repaired > _repairs:
		_repairs = f.coins.repaired
		_say(&"YARD__SPARE")
	elif _cooldown == 0:
		_callout(f)
	return old == 1 or old < _remaining


func _callout(f: YardRunner) -> void:
	if f.latest > 29 and f.pogo == 30:
		_say(&"YARD__HOURS")
	elif f.motor.power == 25:
		_say(&"YARD__MAIL")
	elif f.pogo == 30 and f.springs == 1:
		_say(&"YARD__CARGO")
	elif f.line.release == f.tick:
		_say(&"YARD__SKATE")
	elif f.boosted and f.thrust == 24:
		_say(&"YARD__DESK")
	elif f.land == 10:
		var deck := f.map.at(f.latest)
		if deck.drive == YardPier.Drive.PRESS and f.p.x > deck.press():
			_say(&"YARD__PUNCH")


func _say(key: StringName) -> void:
	if _seen.has(key):
		return
	_seen.append(key)
	_remaining = 151
	_cooldown = 352
	_line = Loc.t(key)


func draw(screen: YardPaint, font: Font) -> void:
	if _remaining < 1:
		return
	var pt := 18
	var w := font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > 338.:
		pt = maxi(11, floori(338. * pt / w))
		w = font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	var p := Vector2(1214., 53.)
	var left := floorf(-w) - 71.
	var points := PackedVector2Array(
		[
			Vector2(left - 9., -21.),
			Vector2(-13., -23.),
			Vector2(-11., 18.),
			Vector2(-36., 16.),
			Vector2(-49., 27.),
			Vector2(-50., 16.),
			Vector2(left, 20.)
		]
	)
	screen.draw_set_transform(p)
	screen.poly(points, PAPER)
	@warning_ignore("return_value_discarded")
	points.append(points[0])
	screen.draw_polyline(points, INK, 4., true)
	screen.draw_circle(Vector2.ZERO, 36., INK)
	screen.draw_circle(Vector2.ZERO, 32.5, OJ)
	screen.draw_arc(Vector2.ZERO, 31., PI * .94, PI * 1.84, 20, GOLD, 4.)
	screen.draw_texture_rect_region(RIVET, Rect2(-23., -36., 46., 71.), Rect2(0, 0, 120, 190))
	screen.draw_string(font, Vector2(left + 13., 4.), _line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, INK)
	screen.draw_set_transform(Vector2.ZERO)
