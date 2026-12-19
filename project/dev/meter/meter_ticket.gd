class_name MeterTicket
extends RefCounted
## A paper stub cut from the same roll for the fare, and for the final receipt.

const SIZE: Vector2 = Vector2(320, 145)
const RECEIPT: Vector2 = Vector2(488, 346)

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
	var return_cab: bool = (
		not trip.loose and not trip.reached and trip.stage.service.driving == null
	)
	if trip.loose:
		key = &"METER__LOOSE"
	elif return_cab:
		key = &"METER__RETURN"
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
	if return_cab:
		var distance: int = ceili(trip.cab.pos.distance_to(trip.stop()))
		where = Loc.t(&"METER__CAB", {"m": distance})
	_right(Vector2(306, 85), where, 18)
	if return_cab:
		var goal: String = Loc.t(&"METER__LIMIT", {"gate": int(trip.gate_m)})
		_word(Vector2(15, 124), goal, 19)
	else:
		_route()


func _route() -> void:
	if _trip.depositing > 0:
		_bar(&"METER__STAMP", float(_trip.depositing) / _trip.bank_ticks)
		return
	if _trip.loose or (_trip.reached and _trip.stage.service.driving == null):
		_word(Vector2(15, 124), Loc.t(&"METER__UNPAID"), 20)
		return
	if _trip.doubled:
		_word(Vector2(16, 120), Loc.t(&"METER__SKIP"), 17)
	else:
		_leg(16, 0, _trip.first_points, &"METER__STOP")
	_leg(
		171,
		_trip.first_points,
		_trip.second_points,
		&"METER__STOP" if _trip.doubled else &"METER__PASS"
	)


func _leg(x: float, low: int, high: int, key: StringName) -> void:
	var ratio: float = clampf(float(_trip.fare - low) / (high - low), 0.0, 1.0)
	var a: Vector2 = _at + Vector2(x, 130)
	var b: Vector2 = a + Vector2(130, 0)
	_word(Vector2(x, 120), Loc.t(key, {"fare": high}), 19)
	_ci.draw_dashed_line(a, b, ink, 2, 6)
	if ratio > 0:
		_ci.draw_line(a, a.lerp(b, ratio), red, 6)


func _bar(key: StringName, ratio: float) -> void:
	_word(Vector2(16, 124), Loc.t(key), 18)
	var start: Vector2 = _at + Vector2(159, 109)
	for i: int in 8:
		var at: Vector2 = start + Vector2(i * 19, 0)
		var fill: float = clampf(8 * ratio - i, 0.0, 1.0)
		_ci.draw_rect(Rect2(at, Vector2(14, 17)), ink)
		if fill > 0:
			_ci.draw_rect(Rect2(at + Vector2.ONE * 2, Vector2(fill * 10, 13)), red)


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
