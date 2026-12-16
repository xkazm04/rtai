class_name MeterHud
extends Node2D
## A chequered fare ticket over the city's own objective diamond and offscreen arrow.

var trip: CabMeter
var guide: MeterGuide = MeterGuide.new()
var marks: WorldMarkers
var handle: int
var ink: Color = PaletteTokens.shared().color(&"ink")
var paper: Color = PaletteTokens.shared().color(&"paper")
var red: Color = PaletteTokens.shared().color(&"vermilion")
var _ticket: MeterTicket = MeterTicket.new()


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
		guide.update(trip, trip.stage.service.driving != null)
		marks.move(handle, trip.target() * SimConst.PX_PER_M)


func _draw() -> void:
	var screen: Vector2 = get_viewport_rect().size
	if trip.result != CabMeter.Result.LIVE:
		_ticket.receipt(self, screen, trip)
		return
	_ticket.stub(self, screen, trip)
	_prompt(screen)


func _prompt(screen: Vector2) -> void:
	var pad: bool = InputDevice.shared().pad
	var words: String = ActionLabels.with_keys(_hint(), pad)
	var size: int = 22
	var w: float = (
		ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	)
	while size > 17 and w > screen.x - 730:
		size -= 1
		w = ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var y: float = screen.y - 42 if w <= screen.x - 730 else screen.y - 175
	var at: Vector2 = Vector2((screen.x - w) * 0.5, y)
	var bar: Rect2 = Rect2(at - Vector2(22, 32), Vector2(w + 44, 49))
	draw_rect(bar, ink)
	if guide.cue in [MeterGuide.Cue.BRAKE, MeterGuide.Cue.FUSE, MeterGuide.Cue.MISSED]:
		draw_rect(bar, red, false, 4)
	_text(at, words, size, paper)
	if trip.depositing > 0:
		var ratio: float = float(trip.depositing) / trip.bank_ticks
		draw_rect(Rect2(at + Vector2(-22, 13), Vector2((w + 44) * ratio, 5)), red)


func _hint() -> String:
	var fare: Dictionary = {"fare": trip.fare}
	if trip.depositing > 0:
		return Loc.t(&"METER__DEPOSIT", fare)
	if trip.loose:
		return Loc.t(&"METER__RUN")
	if trip.stage.service.driving == null:
		if trip.reached:
			return Loc.t(&"METER__WALK_TIP", fare)
		var here: Vector2 = trip.stage.arena.rivet.pos
		if here.distance_to(trip.cab.pos) < VehicleService.ENTER_R:
			return Loc.t(&"METER__RETURN_CAB", {"gate": int(trip.gate_m)})
		return Loc.t(&"METER__RETURN_FAR", {"gate": int(trip.gate_m)})
	return _driving_hint()


func _driving_hint() -> String:
	var pad: bool = InputDevice.shared().pad
	var screen: bool = VehicleControls.screen_on()
	var stick: bool = screen or pad
	var args: Dictionary = {"one": trip.first_points, "two": trip.second_points}
	var key: StringName = &"METER__RISK"
	if not trip.doubled:
		key = &"METER__STICK" if screen else (&"METER__PAD" if pad else &"METER__START")
	match guide.cue:
		MeterGuide.Cue.BRAKE:
			if trip.doubled:
				key = &"METER__BRAKE_PAD_LAST" if stick else &"METER__BRAKE_LAST"
			else:
				key = &"METER__BRAKE_PAD" if stick else &"METER__BRAKE"
		MeterGuide.Cue.WIDE:
			args["gate"] = int(trip.gate_m)
			key = &"METER__WIDE"
		MeterGuide.Cue.JAM:
			key = &"METER__JAM"
		MeterGuide.Cue.MISSED:
			key = &"METER__OVERSHOT"
		MeterGuide.Cue.FUSE:
			key = &"METER__FUSE"
		MeterGuide.Cue.EXIT:
			key = &"METER__LAST" if trip.doubled else &"METER__ARRIVE"
	return Loc.t(key, args)


func _text(at: Vector2, words: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
