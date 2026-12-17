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
		draw_line(point + d * 3.4, point + d * 11.6, g.INK, 4.33, true)
		draw_line(point + d * 4., point + d * 10., g.WHITE, 1.8, true)
	draw_circle(point, 3.12, g.INK, true, -1., true)
	draw_circle(point, 1.671, g.AMBER, true, -1., true)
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
			var dx := Vector2(x, .0)
			var dy := Vector2(.0, y)
			var shape := PackedVector2Array([q - dx * 15., q - dx * 4., q - dy * 4., q - dy * 13.])
			draw_polyline(shape, g.INK, 4.28, true)
			draw_polyline(shape, tone, 1.96, true)
			if tone == g.JADE:
				var tip := q - (dx + dy) * 6.
				draw_line(tip - dx * 4., tip - dy * 4., g.INK, 4.2, true)
				draw_line(tip - dx * 4., tip - dy * 4., tone, 2.4, true)


func _threat(jet: MailInterceptor) -> void:
	var projected := camera.unproject_position(jet.p)
	var close := 1. - smoothstep(21., 59., camera.global_position.distance_to(jet.p))
	var clearance := 52. + close * (82. if jet.ace else 37.)
	var lo := Vector2(32., 136. if jet.ace else 112.)
	var hi := size - Vector2(32., 87.)
	var p := (projected - Vector2.DOWN * clearance).clamp(lo, hi)
	var tone := g.AMBER if jet.ace else g.SALMON
	# A clamped marker should point out through the appropriate edge.
	var direction := p.direction_to(projected)
	if direction.is_zero_approx():
		direction = Vector2.DOWN
	var across := direction.orthogonal() * 9.
	var tail := p - direction * 5.
	var path := PackedVector2Array([tail - across, p + direction * 2., tail + across])
	draw_polyline(path, g.INK, 6., true)
	draw_polyline(path, tone, 3., true)
	if jet.ace:
		var label := p - Vector2.DOWN * 13.
		g.callsign(tr(&"MAIL__LEAD"), label)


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
	g.annunciator(hint, p, tone, f.salvo / float(f.SALVO))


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
