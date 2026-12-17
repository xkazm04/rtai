class_name MailHud
extends Control
## Thin fire-control brackets live on the selected aircraft. The small
## cross stays under the player's gun even if aim assistance engages.

var flight: MailFlight
var camera: Camera3D
var controls: MailControls
var compact: bool
var coach: bool
var g := MailGauges.new()
var _pad: bool
var _tips: Dictionary[StringName,String] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.setup(self)
	_bind()


func _bind() -> void:
	_pad = InputDevice.shared().pad
	for key: StringName in [
		&"MAIL__INTRO", &"MAIL__AIM", &"MAIL__EVADE", &"MAIL__MISSILE", &"MAIL__HUD"
	]:
		_tips[key] = ActionLabels.with_keys(tr(key), _pad)


func _draw() -> void:
	if InputDevice.shared().pad != _pad:
		_bind()
	var f := flight
	g.compass(f)
	if not compact:
		g.status(f)
		g.weapons(f)
	if not compact or f.hull < 3:
		g.hull(f)
	if f.cleared():
		g.text(tr(&"MAIL__CLEAR"), Vector2(size.x * .5, 131.), 24, g.AMBER)
		return
	_sight(f)
	for jet: MailInterceptor in f.squad:
		if jet.attacking or (jet.ace and not jet.down):
			_threat(jet)
	if f.salvo:
		_warning(f)
	elif f.captain and f.tick - f.ace_tick < 105:
		g.text(tr(&"MAIL__AMBUSH"), Vector2(size.x * .5, 93.), 17, g.AMBER)
	if coach and not compact:
		_coaching(f)


func _sight(f: MailFlight) -> void:
	if f.tick == 0:
		return
	var point := controls.pointer if controls.independent else camera.unproject_position(f.sight)
	for i: int in 4:
		var d := Vector2.RIGHT.rotated(i * PI * .5)
		draw_line(point + d * 4., point + d * 10., g.INK, 3.8, true)
		draw_line(point + d * 4., point + d * 10., g.WHITE, 1.8, true)
	draw_circle(point, 1.674, g.AMBER, true, -1., true)
	if f.target == null:
		return
	var jet := f.target
	var p := camera.unproject_position(jet.p)
	var w := clampf(4941. / (f.p.z - jet.p.z + 9.), 32., 109.)
	var tint := g.JADE if f.lock >= f.LOCK and not f.rack else g.AMBER
	_bracket(p, Vector2(w, w * .619), tint)
	var ratio := jet.hp / float(jet.SHIELD if jet.ace else jet.PLATING)
	g.bar(p + Vector2(-18., w * .619 + 6.), 36., ratio, tint)


func _bracket(p: Vector2, r: Vector2, tone: Color) -> void:
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			var q := p + Vector2(x, y) * r
			var shape := PackedVector2Array([q - Vector2(x * 12., 0.), q, q - Vector2(0., y * 11.)])
			draw_polyline(shape, g.INK, 3.1, true)
			draw_polyline(shape, tone, 1.73, true)


func _threat(jet: MailInterceptor) -> void:
	var projected := camera.unproject_position(jet.p)
	var p := (projected - Vector2.DOWN * 52.).clamp(Vector2(28., 94.), size - Vector2(28., 71.))
	var tone := g.AMBER if jet.ace else g.SALMON
	var path := PackedVector2Array([p + Vector2(-9, -5), p + Vector2(0, 2), p + Vector2(9, -5)])
	draw_polyline(path, g.INK, 6., true)
	draw_polyline(path, tone, 3., true)
	if jet.ace:
		g.text(tr(&"MAIL__LEAD"), p - Vector2.DOWN * 11., 14, g.AMBER)


func _warning(f: MailFlight) -> void:
	var safe := f.roll.active() or MailChart.xy(f.p - f.danger).length() > f.DANGER
	var tone := g.JADE if safe else g.SALMON
	var p := Vector2(size.x * .5, 92.)
	var hint := tr(&"MAIL__BREAK") if safe else _tips[&"MAIL__EVADE"]
	if f.lead and not safe:
		hint = tr(&"MAIL__DODGE")
		tone = g.AMBER
	if not safe and f.roll.age < f.roll.RELOAD:
		hint = tr(&"MAIL__MOVE")
	g.text(hint, p, 17, tone)
	g.bar(p + Vector2(-62., 9.), 124., f.salvo / float(f.SALVO), tone)


func _coaching(f: MailFlight) -> void:
	var tip := ""
	if f.tick < 191:
		tip = _tips[&"MAIL__INTRO"]
	elif f.tick < 354:
		tip = _tips[&"MAIL__AIM"]
	elif f.tick < 552:
		tip = _tips[&"MAIL__MISSILE"]
	elif f.tick < 699:
		tip = _tips[&"MAIL__HUD"]
	if not tip.is_empty():
		g.text(tip, Vector2(size.x * .5, size.y - 32.), 16, g.WHITE)
