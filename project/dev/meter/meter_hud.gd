class_name MeterHud
extends Node2D
## A chequered fare ticket over the city's own objective diamond and offscreen arrow.

var trip: CabMeter
var guide: MeterGuide = MeterGuide.new()
var marks: Pin
var handle: int
var ink: Color = PaletteTokens.shared().color(&"ink")
var paper: Color = PaletteTokens.shared().color(&"paper")
var red: Color = PaletteTokens.shared().color(&"vermilion")
var _ticket: MeterTicket = MeterTicket.new()


static func mount(scene: World, meter: CabMeter, markers: WorldMarkers) -> void:
	var hud: MeterHud = MeterHud.new()
	hud.trip = meter
	hud.marks = Pin.new()
	hud.marks.z_index = 0
	hud.marks.reduced_motion = markers.reduced_motion
	markers.add_child(hud.marks)
	hud.handle = hud.marks.add(&"objective", meter.target() * SimConst.PX_PER_M)
	hud.marks.objective = hud.handle
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"hud")
	scene.add_child(layer)
	layer.add_child(hud)


func _process(_delta: float) -> void:
	queue_redraw()
	if trip.result != CabMeter.Result.LIVE:
		marks.hide()
		set_process(false)
	else:
		guide.update(trip, trip.stage.service.driving != null)
		marks.move(handle, trip.target() * SimConst.PX_PER_M)
		marks.step(trip.drive + trip.decide + trip.walk)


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
	# Leave the wheel next to its ticket, including the opening readout on 16:10.
	var room: float = screen.x - 884
	var w: float = (
		ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	)
	while size > 17 and w > room:
		size -= 1
		w = ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var y: float = screen.y - 42 if w <= room else screen.y - 175
	var at: Vector2 = Vector2((screen.x - w) * 0.5, y)
	var bar: Rect2 = Rect2(at - Vector2(22, 32), Vector2(w + 44, 49))
	draw_rect(bar, ink)
	if guide.cue in [MeterGuide.Cue.BRAKE, MeterGuide.Cue.FUSE, MeterGuide.Cue.MISSED]:
		draw_rect(bar, red, false, 4)
	_text(at, words, size, paper)


func _hint() -> String:
	var fare: Dictionary = {"fare": trip.fare}
	if trip.depositing > 0:
		return Loc.t(&"METER__DEPOSIT", fare)
	if trip.loose:
		return Loc.t(&"METER__RUN" if trip.fare > 0 else &"METER__EMPTY")
	if trip.stage.service.driving == null:
		if trip.reached:
			return Loc.t(&"METER__WALK_TIP", fare)
		var here: Vector2 = trip.stage.arena.rivet.pos
		if here.distance_to(trip.cab.pos) < VehicleService.ENTER_R:
			return Loc.t(&"METER__RETURN_CAB", {"gate": int(trip.gate_m)})
		return Loc.t(&"METER__RETURN_FAR")
	return _driving_hint()


func _driving_hint() -> String:
	var pad: bool = InputDevice.shared().pad
	var screen: bool = VehicleControls.screen_on()
	var args: Dictionary = {"one": trip.first_points, "two": trip.second_points}
	var key: StringName = &"METER__RISK"
	if not trip.doubled:
		key = &"METER__PAD" if pad else &"METER__START"
		if screen:
			key = &"METER__STICK" if pad else &"METER__WEST"
	match guide.cue:
		MeterGuide.Cue.BRAKE:
			if not pad:
				args["brake"] = MeterGuide.screen_brake(trip.cab.head) if screen else &"move_down"
				key = &"METER__BRAKE_LAST" if trip.doubled else &"METER__BRAKE"
			elif screen:
				var action: StringName = MeterGuide.screen_brake(trip.cab.head)
				args["brake"] = ActionLabels.action_name(action)
				key = &"METER__PAD_BACK_LAST" if trip.doubled else &"METER__PAD_BACK"
			else:
				key = &"METER__BRAKE_PAD_LAST" if trip.doubled else &"METER__BRAKE_PAD"
		MeterGuide.Cue.WIDE:
			args["gate"] = int(trip.gate_m)
			key = &"METER__WIDE"
		MeterGuide.Cue.JAM:
			key = &"METER__JAM"
		MeterGuide.Cue.MISSED:
			key = &"METER__OVERSHOT"
		MeterGuide.Cue.FUSE:
			key = &"METER__FUSE_EXIT" if trip.reached else &"METER__FUSE"
		MeterGuide.Cue.EXIT:
			key = &"METER__LAST" if trip.doubled else &"METER__ARRIVE"
	return Loc.t(key, args)


func _text(at: Vector2, words: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Aiming at the taxi or phone, use the normal diamond unless the HUD hides it.
## Keep the arrow on the ray to the actual objective, clear of the upper ticket,
## lower prompt and the loadout. The city outside this challenge is unaffected.
class Pin:
	extends WorldMarkers

	func _draw() -> void:
		if not _pos.has(objective):
			return
		var xf: Transform2D = get_global_transform_with_canvas()
		var screen: Vector2 = get_viewport_rect().size
		var goal: Vector2 = xf * _pos[objective]
		var actual: Vector2 = pointer_at(xf, screen)
		if actual == Vector2.INF:
			actual = goal
		var pin: Vector2 = fit(screen, actual)
		if pin == actual:
			super._draw()
			return
		var dir: Vector2 = (goal - screen * 0.5).normalized()
		var size: float = pointer["size_px"]
		var rim: float = pointer["rim_px"]
		var dims: Vector2 = Vector2(size, rim)
		var tint: Color = pointer["color"]
		var px: float = 1.0 / maxf(xf.get_scale().x, 0.001)
		MarkerShapes.arrow(self, xf.affine_inverse() * pin, dir, dims * px, tint)

	static func fit(screen: Vector2, pin: Vector2) -> Vector2:
		var c: Vector2 = screen * 0.5
		var ray: Vector2 = pin - c
		var upper: Vector2 = Vector2(screen.x - MeterTicket.SIZE.x - 56, MeterTicket.SIZE.y + 56)
		var lower: Vector2 = Vector2(356, screen.y - 206)
		var t: float = 1.0
		if pin.y > screen.y - 120 and ray.y > 0.0:
			t = (c.y - 120) / ray.y
		# Bevel the two far corners. A square corner magnifies tiny changes
		# in heading at the outer edge, especially on wider screens.
		if ray.x * ray.y < 0:
			var corner: Vector2 = upper if ray.x > 0 else lower
			var edge: Vector2 = (corner - c).abs()
			var slope: Vector2 = Vector2(0.2, 1.0)
			var bevel: float = edge.dot(slope) / ray.abs().dot(slope)
			t = minf(t, maxf(edge.x / absf(ray.x), bevel))
		return pin if t >= 1.0 else c + ray * maxf(t, 0.0)
