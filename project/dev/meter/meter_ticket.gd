class_name MeterTicket
extends RefCounted
## A paper stub cut from the same roll for the fare, and for the final receipt.

const SIZE: Vector2 = Vector2(320, 145)
const RECEIPT: Vector2 = Vector2(488, 346)
const PIP: float = 6.0

var art: HudArt = HudArt.new()
var ink: Color = PaletteTokens.shared().color(&"ink")
var paper: Color = PaletteTokens.shared().color(&"paper")
var red: Color = PaletteTokens.shared().color(&"vermilion")
var _ci: CanvasItem
var _at: Vector2
var _trip: CabMeter


func stub(ci: CanvasItem, screen: Vector2, trip: CabMeter) -> void:
	_ci = ci
	_at = Vector2(screen.x - SIZE.x - 26, 26)
	_trip = trip
	_ticket(SIZE)
	var key: StringName = &"METER__FARE"
	if trip.loose:
		key = &"METER__LOOSE"
	elif trip.doubled and not trip.reached:
		key = &"METER__SECOND"
	_word(Vector2(15, 42), Loc.t(key), 18)
	HudCash.ink_digits(ci, art, _at + Vector2(15, 90), "%03d" % trip.fare, 40.0)
	var sec: int = ceili(trip.left * SimClock.TICK_DT)
	var time: String = Loc.t(&"METER__TIME", {"s": sec})
	_right(Vector2(306, 47), time, 27, sec <= 8)
	var dist: float = trip.stage.arena.rivet.pos.distance_to(trip.target())
	var args: Dictionary = {"n": 2 if trip.doubled else 1, "m": ceili(dist)}
	var where: String = Loc.t(&"METER__PHONE", args)
	if trip.target() == trip.cab.pos:
		where = Loc.t(&"METER__CAB", args)
	_right(Vector2(306, 85), where, 18)
	_route()


func _route() -> void:
	var end: Vector2 = _at + Vector2(255, 118)
	var first: Vector2 = _at + Vector2(104, 118)
	var base: Vector2 = _at + Vector2(16, 118)
	_leg(base, first, 0, _trip.first_points)
	_leg(first + Vector2(61, 0), end, _trip.first_points, _trip.second_points)


func _leg(a: Vector2, b: Vector2, low: int, high: int) -> void:
	var ratio: float = clampf(float(_trip.fare - low) / (high - low), 0.0, 1.0)
	var now: Vector2 = a.lerp(b, ratio)
	_ci.draw_dashed_line(a, b, ink, 2, 6)
	_ci.draw_line(a, now, ink, 5)
	_ci.draw_circle(b, PIP, ink)
	_ci.draw_circle(b, PIP - 2, paper)
	var p: Vector2 = b - _at + Vector2(11, 7)
	_word(p, str(high), 19)
	if low == 0 and _trip.doubled:
		_ci.draw_line(b + Vector2(10, 4), b + Vector2(49, -4), ink, 3)
		return
	if low == 0 or _trip.doubled:
		_ci.draw_circle(now, PIP + 2, ink)
		_ci.draw_circle(now, PIP, red)


func receipt(ci: CanvasItem, screen: Vector2, trip: CabMeter) -> void:
	_ci = ci
	_at = ((screen - RECEIPT) * 0.5).round()
	_trip = trip
	ci.draw_rect(Rect2(Vector2.ZERO, screen), Color(ink, 0.5))
	_ticket(RECEIPT)
	_word(Vector2(26, 57), Loc.t(_status()), 27)
	HudCash.ink_digits(ci, art, _at + Vector2(26, 146), "%03d" % trip.score, 70.0)
	if trip.score == 0:
		_right(Vector2(460, 136), Loc.t(&"METER__MISSED_POINTS", {"fare": trip.fare}), 21, true)
	else:
		_word(Vector2(178, 140), Loc.t(&"METER__BANKED_POINTS"), 21)
		var total: String = "%.2f" % ((trip.drive + trip.decide + trip.walk) * SimClock.TICK_DT)
		_right(Vector2(460, 140), Loc.t(&"METER__SECONDS", {"s": total}), 28)
	_divider(177)
	_split(26, &"METER__DRIVING", trip.drive)
	_split(178, &"METER__DECISION", trip.decide)
	_split(346, &"METER__ON_FOOT", trip.walk)
	_divider(268)
	var again: String = ActionLabels.with_keys(Loc.t(&"METER__AGAIN"), InputDevice.shared().pad)
	_word(Vector2(26, 318), again, 22)


func _status() -> StringName:
	match _trip.result:
		CabMeter.Result.BANKED:
			return &"METER__PAID"
		CabMeter.Result.SALVAGED:
			return &"METER__SAVED"
		CabMeter.Result.DOWN:
			return &"METER__DOWN"
		CabMeter.Result.ABANDONED:
			return &"METER__SWAP"
	return &"METER__EXPIRED" if _trip.loose else &"METER__LOST"


func _divider(y: float) -> void:
	_ci.draw_dashed_line(_at + Vector2(6, y), _at + Vector2(RECEIPT.x - 6, y), ink, 2, 9)
	for x: float in [0.0, RECEIPT.x]:
		_ci.draw_circle(_at + Vector2(x, y), 8, ink)


func _split(x: float, key: StringName, ticks: int) -> void:
	_word(Vector2(x, 207), Loc.t(key), 17)
	var sec: String = "%.1f" % (ticks * SimClock.TICK_DT)
	_word(Vector2(x, 244), Loc.t(&"METER__SECONDS", {"s": sec}), 26)


func _ticket(size: Vector2) -> void:
	var box: Rect2 = Rect2(_at, size)
	_ci.draw_rect(box.grow(4), ink)
	_ci.draw_rect(box, paper)
	for x: int in range(0, int(size.x) - 7, 8):
		_ci.draw_rect(Rect2(_at + Vector2(x, x % 16), Vector2(8, 8)), ink)


func _word(p: Vector2, words: String, size: int) -> void:
	_ci.draw_string(ThemeDB.fallback_font, _at + p, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)


func _right(p: Vector2, words: String, size: int, danger: bool = false) -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var start: Vector2 = p - Vector2(w, 0)
	if danger:
		_ci.draw_rect(Rect2(_at + start + Vector2(0, 5), Vector2(w, 4)), red)
	_word(start, words, size)
