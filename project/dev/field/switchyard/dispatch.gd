extends RefCounted
## Compact first-person captions follow the crossing. A miss can interrupt
## one, but walking back to a checkpoint never rewinds the account.

const PAPER := Color("fff3d4")
const INK := Color("0d0e11")
const OJ := Color("ff5a20")
var _line: String
var _remaining: int
var _seen: Array[StringName] = []


func sync(f: YardRunner) -> bool:
	var old := _remaining
	var cut := f.rescue.relay >= 0 and f.tick == f.rescue.relay + f.rescue.CUT_DELAY
	_remaining = maxi(0, _remaining - 1)
	if f.hurt == 23:
		_say(&"YARD__FLAT" if f.last_drop.y < f.SEAS else &"YARD__SALT")
	elif cut:
		_say(&"YARD__BREAKER")
	elif f.tick == f.rescue.key:
		_say(&"YARD__CARGO")
	elif _remaining == 0:
		_follow(f)
	return old == 1 or old < _remaining or cut


func _follow(f: YardRunner) -> void:
	match f.latest:
		3:
			_say(&"YARD__MAIL")
		7:
			_say(&"YARD__SPARE")
		12:
			_say(&"YARD__SKATE")
		16:
			_say(&"YARD__PUNCH")
		22:
			_say(&"YARD__DESK")
		26:
			_say(&"YARD__ROLL")
		31:
			_say(&"YARD__USER")
		33:
			var clean := f.rescue.count() == f.coins.trains + 1
			_say(&"YARD__HOURS" if clean else &"YARD__ALONE")


func _say(key: StringName) -> void:
	if _seen.has(key):
		return
	_seen.append(key)
	_remaining = 158
	_line = Loc.t(key)


func draw(screen: YardPaint, font: Font) -> void:
	if _remaining < 1:
		return
	var pt := 18
	var w := font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > 414.:
		pt = maxi(12, floori(414. * pt / w))
		w = font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	var left := floorf(1251. - w) - 25.
	var p := Vector2(left, 48.)
	var plate := PackedVector2Array(
		[p, Vector2(1256., 48.), Vector2(1256., 89.), p + Vector2(-12., 41.)]
	)
	screen.poly(plate, INK)
	var heading := Loc.t(&"YARD__TITLE") if _seen.size() == 1 else Loc.t(&"YARD__OPERATOR")
	var width := font.get_string_size(heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 25.
	var a := Vector2(1256. - width, 20.)
	screen.poly([a, Vector2(1256., 20.), Vector2(1256., 48.), a + Vector2(-8., 28.)], OJ)
	screen.draw_string(font, a + Vector2(9., 19.), heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	screen.rule(p, p + Vector2(-12., 41.), OJ, 5.)
	screen.draw_string(font, p + Vector2(13., 27.), _line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, PAPER)
