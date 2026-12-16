class_name YardHud07
extends "panel.gd"

var f: YardRunner
var manual: bool
var _is_pad: bool
var _labels: Dictionary[StringName,String] = {}
var _font := FontVariation.new()
var _radio := preload("dispatch.gd").new()
var _status: Vector4i
var _prompt: StringName
var _gold: bool
var _origin: Vector2


func _ready() -> void:
	_font.base_font = ThemeDB.fallback_font
	_font.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.112, 1.), Vector2.ZERO)
	_font.variation_embolden = .55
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
		&"YARD__DIVE",
		&"YARD__TRAIN",
		&"YARD__PLUS",
		&"YARD__SPRINT",
		&"YARD__LATE",
		&"YARD__GRAB"
	]
	for key: StringName in keys:
		var value := tr(key)
		if _is_pad:
			value = value.replace("[handbrake]", "[interact]")
		_labels[key] = ActionLabels.with_keys(value, _is_pad)


func update(left: float) -> void:
	var spoken := _radio.sync(f)
	var pad := InputDevice.shared().pad
	if _is_pad != pad:
		_bind()
	var prompt := _hint() if manual else &""
	var sec := ceili((f.LIMIT - f.tick) / 60.) if f.tick > f.LIMIT - 900 else 0
	var status := Vector4i(f.hearts, f.coins.charge, sec, int(pad))
	var gold := f.line.enabled and f.line.angle >= f.line.SNAP
	if gold != _gold:
		_gold = gold
		queue_redraw()
	if f.tick == f.coins.last_stamp:
		_origin = f.last_pad - Vector2(left + 42., 28.)
	if spoken or status != _status or prompt != _prompt or f.tick - f.coins.last_stamp <= 34:
		_status = status
		_prompt = prompt
		queue_redraw()


func _draw() -> void:
	health(f)
	if not f.coins.sealed.is_empty():
		_stamps()
	if manual:
		_message()
	if _status.z > 0:
		_print(str(_status.z), Vector2(1212, 57), RED, 31)
	else:
		_radio.draw(self, _font)


func _hint() -> StringName:
	var deck := f.map.at(f.latest)
	if f.respawn > 0:
		return &"YARD__WAVE"
	if f.line.enabled:
		if f.latest > 0 and f.line.snaps > 0:
			return &"YARD__SPRINT"
		return &"YARD__HOLD" if f.latest == 0 else &"YARD__LATE"
	if f.tick - f.coins.last_stamp < 77:
		return f.coins.receipt
	if f.latest == 0 and f.p.x < 185.:
		return &"YARD__WALK"
	return _climb(deck)


func _climb(deck: YardPier) -> StringName:
	if deck.link == YardPier.Link.FORK:
		if f.floor_id >= 0 or f.grace > 0:
			return &"YARD__TRAIN" if f.recoveries > 0 else &"YARD__DOWN"
		if f.pogo == 0 and not f.motor.diving and f.p.x < deck.lower().x + 90.:
			return &"YARD__DIVE"
		return &""
	if f.line.available(f):
		var grab := &"YARD__SWING" if not _is_pad else &"YARD__GRAB"
		return &"YARD__LATE" if f.latest > 0 and f.line.swings > 1 else grab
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
	if f.coins.charge >= 3 and f.latest == 5 and f.floor_id >= 0:
		return &"YARD__KICK"
	if f.coins.charge >= 3 and f.latest in [5, 8, 14, 24]:
		return &"YARD__PLUS"
	return &""


func _stamps() -> void:
	block(Rect2(41., 86., 140., 25.), 5., INK)
	for i: int in f.coins.trains:
		var target := Vector2(59. + i * 26., 99.)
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
	var w := ceilf(_font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x) + 61.
	block(Rect2(24., 730., w, 47.), 10., OJ)
	block(Rect2(32., 730., w - 6., 47.), 10., NAVY)
	block(Rect2(36., 734., w - 14., 39.), 8., Color(INK, .93))
	var c := LEMON if _gold else JADE
	rule(Vector2(44., 765.), Vector2(50., 743.), c, 5.)
	_print(copy, Vector2(61., 760.), WHITE, 18)


func _print(copy: String, p: Vector2, c: Color, px: int) -> void:
	draw_string_outline(_font, p, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, INK)
	draw_string(_font, p, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
