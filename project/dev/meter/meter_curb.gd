class_name MeterCurb
extends Node2D
## Ground paint. The broken white arc follows the actual drive-in radius near the road.
## The two chequered lines span the lane at the exact westbound commitment threshold.

var _trip: CabMeter
var _deposit: bool
var _ink: Color = PaletteTokens.shared().color(&"ink")
var _paper: Color = PaletteTokens.shared().color(&"paper")
var _red: Color = PaletteTokens.shared().color(&"vermilion")


static func mount(view: CityView, trip: CabMeter) -> void:
	var paint: MeterCurb = MeterCurb.new()
	paint._trip = trip
	paint.z_index = RenderLayers.z(&"ground_decals")
	view.add_child(paint)
	# Above the paper grade so the progress stays red, below the feet and moving cars.
	var ring: MeterCurb = MeterCurb.new()
	ring._trip = trip
	ring._deposit = true
	ring.z_index = RenderLayers.z(&"actor_shadows")
	view.actor_layer().add_child(ring)


func _process(_delta: float) -> void:
	queue_redraw()
	if _trip.result != CabMeter.Result.LIVE:
		set_process(false)


func _draw() -> void:
	if _trip.result != CabMeter.Result.LIVE:
		return
	var xf: Transform2D = get_global_transform_with_canvas()
	var px: float = 1.0 / maxf(xf.get_scale().x, 0.001)
	var c: Vector2 = _trip.stop() * SimConst.PX_PER_M
	if not get_viewport_rect().grow(_trip.gate_m * SimConst.PX_PER_M / px).has_point(xf * c):
		return
	var driving: bool = _trip.stage.service.driving != null and not _trip.loose
	if _deposit == driving:
		return
	if driving:
		if not _trip.reached:
			_entry(c, px)
		elif not _trip.doubled:
			_commit()
	elif (_trip.reached or _trip.loose) and _trip.fare > 0:
		_drop(c, px)


func _entry(c: Vector2, px: float) -> void:
	var radius: float = _trip.gate_m * SimConst.PX_PER_M
	var spacing: float = TAU / 72.0
	var front: int = roundi((_trip.cab.pos - _trip.stop()).angle() / spacing)
	for i: int in range(front - 6, front + 7):
		var angle: float = i * spacing
		var p: Vector2 = c + Vector2.from_angle(angle) * radius
		var q: Vector2 = c + Vector2.from_angle(angle + spacing * 0.62) * radius
		draw_line(p, q, Color(_ink, 0.86), 11 * px, true)
		draw_line(p, q, _paper, 6 * px, true)


func _commit() -> void:
	var pos: Vector2 = Vector2(_trip.first.x - _trip.gate_m, _trip.origin.y) * SimConst.PX_PER_M
	var side: float = 0.41 * SimConst.PX_PER_M
	draw_rect(Rect2(pos - Vector2(side, 10 * side), Vector2(side * 2, side * 20)).grow(2), _ink)
	for i: int in 20:
		var at: Vector2 = pos + Vector2((i % 2 - 1) * side, (i - 10) * side)
		draw_rect(Rect2(at, Vector2.ONE * side), _paper)


func _drop(c: Vector2, px: float) -> void:
	var radius: float = _trip.drop_m * SimConst.PX_PER_M
	var fill: float = float(_trip.depositing) / _trip.bank_ticks
	for i: int in 32:
		var angle: float = TAU * float(i) / 32.0 - PI * 0.5
		var active: bool = i < 32 * fill
		var b: float = angle + TAU / 32.0 * (1.0 if active else 0.62)
		var p: Vector2 = c + Vector2.from_angle(angle) * radius
		var q: Vector2 = c + Vector2.from_angle(b) * radius
		draw_line(p, q, Color(_ink, 0.86), (8 if active else 5) * px, true)
		draw_line(p, q, _red if active else _paper, (4 if active else 2) * px, true)
