class_name YardHud07
extends YardPaint

var f: YardRunner
var manual: bool
var _is_pad: bool
var _labels: Dictionary[StringName,String] = {}
var _font: Font
var _status: Vector4i
var _prompt: StringName
var _origin: Vector2


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_bind()


func _bind() -> void:
	_is_pad = InputDevice.shared().pad
	var keys: Array[StringName] = [
		&"YARD__SWING",
		&"YARD__WALK",
		&"YARD__JUMP",
		&"YARD__KICK",
		&"YARD__PRESS",
		&"YARD__DOWN",
		&"YARD__HOLD",
		&"YARD__LAST",
		&"YARD__WAVE",
		&"YARD__AIR",
		&"YARD__SEAL",
		&"YARD__REPAIR",
		&"YARD__CHARGE",
		&"YARD__GRAB"
	]
	for key: StringName in keys:
		var value := tr(key)
		if _is_pad:
			value = value.replace("[handbrake]", "[interact]")
		_labels[key] = ActionLabels.with_keys(value, _is_pad)


func update(left: float) -> void:
	var pad := InputDevice.shared().pad
	if _is_pad != pad:
		_bind()
	var prompt := _hint() if manual else &""
	var sec := ceili((f.LIMIT - f.tick) / 60.) if f.tick > f.LIMIT - 900 else 0
	var status := Vector4i(f.hearts, f.coins.charge, sec, int(pad))
	if f.tick == f.coins.last_stamp:
		_origin = f.last_pad - Vector2(left + 42., 28.)
	if status != _status or prompt != _prompt or f.tick - f.coins.last_stamp <= 34:
		_status = status
		_prompt = prompt
		queue_redraw()


func _draw() -> void:
	block(Rect2(24, 18, 172, 54), 12., LEMON)
	block(Rect2(35, 19, 151, 51), 9., NAVY)
	block(Rect2(40, 23, 141, 42), 8., INK)
	for x: float in [31., 189.]:
		bolt(Vector2(x, 45.), 3.)
	for i: int in 3:
		_heart(Vector2(71. + i * 39., 46.), f.hearts > i)
	if f.coins.total > 0:
		_bank()
	if manual:
		if not f.coins.sealed.is_empty():
			_stamps()
		_message()
	if _status.z > 0:
		_print(str(_status.z), Vector2(1212, 57), RED, 31)


func _heart(p: Vector2, lit: bool) -> void:
	var shape := PackedVector2Array()
	for i: int in 32:
		var t := TAU * i / 32.
		var x := sin(t)
		var y := 13. * cos(t) - 5. * cos(2. * t) - 2. * cos(3. * t) - cos(4. * t)
		@warning_ignore("return_value_discarded")
		shape.append(Vector2(13.45 * x * x * x, -.817 * y))
	if lit:
		draw_circle(p, 19., Color(JADE, .086))
		draw_circle(p, 15., Color(JADE, .14))
		draw_set_transform(p, 0., Vector2(1.16, 1.16))
		poly(shape, JADE)
	draw_set_transform(p)
	poly(shape, WHITE if lit else SIDE)
	draw_set_transform(Vector2.ZERO)


func _bank() -> void:
	block(Rect2(39., 63., 145., 19.), 5., INK)
	for i: int in 9:
		var x := 46. + i * 13.8 + floorf(i / 3.) * 4.
		var c := SIDE
		if i < f.coins.charge:
			c = JADE if i < f.coins.charge - f.coins.charge % 3 else LEMON
		draw_rect(Rect2(x, 69., 10., 7.), c)


func _hint() -> StringName:
	var deck := f.map.at(f.latest)
	if f.respawn > 0:
		return &"YARD__WAVE"
	if f.line.enabled:
		return &"YARD__HOLD"
	if f.tick - f.coins.last_stamp < 77:
		return f.coins.receipt
	if f.latest == 0 and f.p.x < 185.:
		return &"YARD__WALK"
	return _climb(deck)


func _climb(deck: YardPier) -> StringName:
	if deck.link == YardPier.Link.FORK:
		if f.floor_id >= 0 or f.grace > 0:
			return &"YARD__DOWN"
		return &""
	if f.line.available(f):
		return &"YARD__SWING" if not _is_pad else &"YARD__GRAB"
	if deck.link == YardPier.Link.HOP and f.latest < 4:
		return &"YARD__JUMP"
	return _other(deck)


func _other(deck: YardPier) -> StringName:
	if deck.drive == YardPier.Drive.PRESS and deck.press() > f.p.x - 22.:
		return &"YARD__PRESS"
	if (
		f.floor_id < 0
		and f.coins.charge >= 3
		and not f.boosted
		and f.v.y > 424.
		and f.p.y > deck.to_y - 20.
	):
		return &"YARD__AIR"
	if deck.link == YardPier.Link.FINISH:
		return &"YARD__LAST"
	if f.coins.charge >= 3 and f.latest in [5, 8, 14, 24]:
		return &"YARD__KICK"
	return &""


func _stamps() -> void:
	block(Rect2(41., 81., 140., 25.), 5., INK)
	for i: int in f.coins.trains:
		var target := Vector2(59. + i * 26., 94.)
		var t := minf(1., (f.tick - f.coins.last_stamp) / 34.)
		var flying := i == f.coins.sealed.size() - 1 and t < 1.
		flying = flying and not PlayerSettings.shared().reduced_motion
		seal(target, .75, i < f.coins.sealed.size() and not flying)
		if flying:
			_post(target, t)


func _post(target: Vector2, t: float) -> void:
	var a := _origin + Vector2(-185., 34.)
	var b := target + Vector2(-48., 143.)
	for j: int in 5:
		var u := clampf(t - j * .036, 0., 1.)
		var p := _origin.bezier_interpolate(a, b, target, u)
		var prev := _origin.bezier_interpolate(a, b, target, maxf(0., u - .034))
		rule(prev, p, Color(LEMON, (5. - j) * .17), 6. - j)
	var center := _origin.bezier_interpolate(a, b, target, t)
	seal(center, 1.22 + .45 * sin(t * PI) - .47 * t, true)


func _message() -> void:
	var key := _prompt
	if key == &"":
		return
	var copy := _labels[key]
	var w := _font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 51.
	block(Rect2(27., 731., w, 44.), 9., Color(INK, .916))
	draw_rect(Rect2(40., 740., 5., 27.), JADE)
	_print(copy, Vector2(56., 760.), WHITE, 18)


func _print(copy: String, p: Vector2, c: Color, px: int) -> void:
	draw_string_outline(_font, p, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, INK)
	draw_string(_font, p, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
