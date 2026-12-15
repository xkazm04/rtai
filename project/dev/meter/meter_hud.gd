class_name MeterHud
extends Node2D
## A chequered fare ticket over the city's own objective diamond and offscreen arrow.

var trip: CabMeter
var marks: WorldMarkers
var handle: int
var art: HudArt = HudArt.new()
var ink: Color = PaletteTokens.shared().color(&"ink")
var paper: Color = PaletteTokens.shared().color(&"paper")
var red: Color = PaletteTokens.shared().color(&"vermilion")


static func mount(scene: World, meter: CabMeter, markers: WorldMarkers) -> void:
	var hud: MeterHud = MeterHud.new()
	hud.trip = meter
	hud.marks = markers
	hud.handle = markers.add(&"objective", meter.target() * SimConst.PX_PER_M)
	markers.objective = hud.handle
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"hud")
	scene.add_child(layer)
	layer.add_child(hud)


func _process(_delta: float) -> void:
	queue_redraw()
	if trip.result != CabMeter.Result.LIVE:
		marks.remove(handle)
		set_process(false)
	else:
		marks.move(handle, trip.target() * SimConst.PX_PER_M)


func _draw() -> void:
	var screen: Vector2 = get_viewport_rect().size
	if trip.result != CabMeter.Result.LIVE:
		_receipt(screen)
		return
	var corner: Vector2 = Vector2(screen.x - 332, 26)
	_ticket(corner, 306, 134)
	var key: StringName = &"METER__LOOSE" if trip.loose else &"METER__FARE"
	_text(corner + Vector2(18, 42), Loc.t(key), 19, ink)
	HudCash.ink_digits(self, art, corner + Vector2(18, 91), "%03d" % trip.fare, 37.0)
	var sec: int = ceili(trip.left * SimClock.TICK_DT)
	_text(
		corner + Vector2(214, 87), Loc.t(&"METER__TIME", {"s": sec}), 28, red if sec <= 8 else ink
	)
	var dist: float = trip.stage.arena.rivet.pos.distance_to(trip.target())
	var args: Dictionary = {"n": 2 if trip.doubled else 1, "m": ceili(dist)}
	var label: String = Loc.t(&"METER__PHONE", args)
	if trip.target() == trip.cab.pos:
		label = Loc.t(&"METER__CAB", args)
	_text(corner + Vector2(18, 120), label, 18, ink)
	_prompt(screen)


func _prompt(screen: Vector2) -> void:
	var pad: bool = InputDevice.shared().pad
	var words: String = ActionLabels.with_keys(_hint(), pad)
	var size: int = 22
	var w: float = (
		ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	)
	var at: Vector2 = Vector2((screen.x - w) * 0.5, screen.y - 42)
	draw_rect(Rect2(at - Vector2(22, 32), Vector2(w + 44, 49)), ink)
	_text(at, words, size, paper)
	if trip.depositing > 0:
		var ratio: float = float(trip.depositing) / trip.bank_ticks
		draw_rect(Rect2(at + Vector2(-22, 13), Vector2((w + 44) * ratio, 5)), red)


func _hint() -> String:
	if trip.depositing > 0:
		return Loc.t(&"METER__BANK")
	if trip.loose:
		return Loc.t(&"METER__SALVAGE")
	if trip.stage.service.driving == null:
		return Loc.t(&"METER__WALK" if trip.reached else &"METER__RETURN")
	return _driving_hint()


func _driving_hint() -> String:
	if trip.reached:
		if trip.doubled:
			return Loc.t(&"METER__LAST")
		return Loc.t(&"METER__CHOICE", {"pts": trip.second_points})
	if trip.doubled:
		return Loc.t(&"METER__COMMIT", {"pts": trip.second_points})
	var screen_steer: bool = VehicleControls.screen_on() or InputDevice.shared().pad
	var key: StringName = &"METER__DRIVE" if screen_steer else &"METER__FORWARD"
	return Loc.t(key, {"pts": trip.first_points})


func _receipt(screen: Vector2) -> void:
	var key: StringName = &"METER__LOST"
	match trip.result:
		CabMeter.Result.BANKED:
			key = &"METER__PAID"
		CabMeter.Result.SALVAGED:
			key = &"METER__SAVED"
		CabMeter.Result.DOWN:
			key = &"METER__DOWN"
		CabMeter.Result.ABANDONED:
			key = &"METER__SWAP"
	var at: Vector2 = screen * 0.5 - Vector2(236, 142)
	draw_rect(Rect2(Vector2.ZERO, screen), Color(ink, 0.5))
	_ticket(at, 472, 284)
	_text(at + Vector2(26, 54), Loc.t(key), 28, ink)
	HudCash.ink_digits(self, art, at + Vector2(26, 137), "%03d" % trip.score, 56.0)
	_text(at + Vector2(202, 132), Loc.t(&"METER__POINTS"), 22, ink)
	draw_dashed_line(at + Vector2(24, 164), at + Vector2(448, 164), ink, 2, 8)
	var times: Dictionary = {
		"drive": _sec(trip.drive), "walk": _sec(trip.walk), "choice": _sec(trip.decide)
	}
	_text(at + Vector2(26, 199), Loc.t(&"METER__SPLIT", times), 18, ink)
	var again: String = ActionLabels.with_keys(Loc.t(&"METER__AGAIN"), InputDevice.shared().pad)
	_text(at + Vector2(26, 254), again, 22, ink)


func _ticket(at: Vector2, width: int, height: int) -> void:
	var box: Rect2 = Rect2(at, Vector2(width, height))
	draw_rect(box.grow(4), ink)
	draw_rect(box, paper)
	for x: int in range(0, width - 7, 8):
		draw_rect(Rect2(at + Vector2(x, x % 16), Vector2(8, 8)), ink)


func _text(at: Vector2, words: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _sec(ticks: int) -> String:
	return "%.1f" % (ticks * SimClock.TICK_DT)
