extends RefCounted
## A small, event-driven speech balloon. The driver card is the shipped 2D Rivet.
const RIVET := preload("res://features/characters/art/view/p55/rivet_bust_card.png")
const PAPER := Color("ffe9c4")
const INK := Color("230d1b")
const GOLD := Color("ffac21")
const MINT := Color("beff36")
var _line: String
var _remaining: int = 0
var _said: Dictionary[StringName, bool] = {}
var _quiet: int = 0
var _cooldown: int = 0


func sync(race: ExitChase04) -> void:
	_remaining = maxi(0, _remaining - 1)
	_quiet = maxi(0, _quiet - 1)
	_cooldown = maxi(0, _cooldown - 1)
	if race.impact == 34 and _quiet == 0:
		if race.contact == &"rival":
			_bump(race)
		elif race.contact == &"tug":
			var id: StringName = &"EXIT04__BACKUP" if race.smashed > 1 else &"EXIT04__HEAD"
			_speak(id)
		elif race.contact == &"gate":
			_speak(&"EXIT04__GATE")
		elif race.severity > .42:
			_speak(&"EXIT04__RAIL")
	if _cooldown > 0:
		return
	if race.crowd.burst == 44:
		_speak(&"EXIT04__HURT" if not _said.has(&"EXIT04__HURT") else &"EXIT04__WAIVER")
	elif race.jumps == 1 and race.airborne == 47:
		_speak(&"EXIT04__AIR")
	elif race.skim == 42:
		_speak(&"EXIT04__SKIM")
	elif race.route and race.s >= 1141. and race.s < 1142.:
		_speak(&"EXIT04__HIGH" if race.route < 0 else &"EXIT04__LOW")
	elif race.slides == 5 and race.burst == 28:
		_speak(&"EXIT04__RUBBER")
	elif race.collected == ExitChase04.PACKETS and race.caught == 32:
		_speak(&"EXIT04__BONUS")


func _bump(race: ExitChase04) -> void:
	var field := race.rivals
	for i: int in 2:
		if field.roll[i] == 85 and field.flipped[i]:
			_speak(&"EXIT04__SPIN" if not _said.has(&"EXIT04__SPIN") else &"EXIT04__RESALE")
			return
	_speak(&"EXIT04__DOOR" if not _said.has(&"EXIT04__DOOR") else &"EXIT04__CLOCK")


func _speak(key: StringName) -> void:
	if _said.has(key):
		return
	_said[key] = true
	_remaining = 151
	_quiet = 198
	_cooldown = 341
	_line = Loc.t(key)


func draw(screen: Control, font: Font) -> void:
	if _remaining < 1:
		return
	var p := Vector2(57, 680)
	var pt: int = 17
	var w: float = font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > 331.:
		pt = maxi(11, floori(331. * pt / w))
		w = font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	var span: float = w + 71.
	var points: PackedVector2Array = [
		p + Vector2(12, -23),
		p + Vector2(span - 3, -26),
		p + Vector2(span + 7, -16),
		p + Vector2(span - 3, 18),
		p + Vector2(26, 22)
	]
	screen.draw_colored_polygon(points, PAPER)
	@warning_ignore("return_value_discarded")
	points.append(points[0])
	screen.draw_polyline(points, INK, 4., true)
	screen.draw_circle(p, 36., INK, true, -1., true)
	screen.draw_circle(p, 32., GOLD, true, -1., true)
	screen.draw_arc(p, 32., 3.12, 5.67, 25, MINT, 3., true)
	screen.draw_texture_rect_region(
		RIVET, Rect2(p - Vector2(22, 35), Vector2(44, 68)), Rect2(0, 0, 120, 190)
	)
	screen.draw_string(font, p + Vector2(48, 4), _line, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, INK)
