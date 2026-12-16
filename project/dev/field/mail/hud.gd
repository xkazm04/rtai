class_name MailHud
extends Control
## The triangle is the projected crossing point if the player levels the
## controls now. This keeps corrections readable on a digital keyboard.

var flight: MailFlight
var camera: Camera3D
var coach_enabled: bool
var g := MailGauges.new()
var _dispatch := MailDispatch.new()
var _coach := MailCoach.new()
var _pad: bool
var _tips: Dictionary[StringName,String] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.setup(self)
	_bind()


func _bind() -> void:
	_pad = InputDevice.shared().pad
	for key: StringName in [&"MAIL__INTRO", &"MAIL__THRUST", &"MAIL__BRAKE", &"MAIL__PRESS"]:
		_tips[key] = ActionLabels.with_keys(tr(key), _pad)


func _draw() -> void:
	if InputDevice.shared().pad != _pad:
		_bind()
	var f := flight
	if (
		f.hurt > 0
		and not PlayerSettings.shared().reduced_motion
		and PlayerSettings.shared().hit_reaction
	):
		var tint := Color(g.SALMON, f.hurt * .008)
		draw_rect(Rect2(Vector2.ZERO, size), tint)
		draw_rect(Rect2(Vector2.ZERO, size), Color(tint, tint.a * 3.), false, 32.)
	g.corner(f)
	g.bank(f)
	g.altimeter(f)
	g.pitch(f, camera.unproject_position(f.p + Vector3.UP * 2.15).y - 14.)
	_limits(f)
	_sight(f)
	_hint(f)
	_receipt(f)
	_dispatch.draw(g, f)
	var points := str(f.score) + "  " + tr(&"MAIL__PTS")
	g.text(points, Vector2(82., 130.), 18, g.WHITE)


func _sight(f: MailFlight) -> void:
	if f.index >= MailChart.STOPS.size():
		return
	var target := MailChart.target(f.index)
	var dist := f.p.z - target.z
	var lead := _release(f, dist)
	var ghost := Vector3(f.p.x + lead.x, f.p.y + lead.y, target.z)
	var amber := MailChart.near(f.index, ghost)
	var fraction := MailChart.offset(f.index, ghost).length() / MailChart.aperture(f.index, ghost)
	var point := camera.unproject_position(ghost).clamp(Vector2(62, 48), size - Vector2(95, 57))
	var base := camera.unproject_position(MailChart.choice(f.index, ghost))
	var tone := g.WHITE
	if fraction < 1.:
		tone = g.OJ if amber else g.JADE
		if MailChart.below(f.index, ghost):
			tone = MailDispatch.LILAC
	if fraction > 1. and dist < 32.:
		tone = g.SALMON
	var line := PackedVector2Array(
		[
			point + Vector2(0, -14),
			point + Vector2(12, 10),
			point + Vector2(-12, 10),
			point + Vector2(0, -14)
		]
	)
	draw_polyline(line, g.HAZE, 5., true)
	draw_polyline(line, tone, 2.25, true)
	if fraction < .425:
		draw_circle(point, 3., tone, true, -1., true)
	if fraction >= 1.:
		var guide := point.direction_to(base)
		var pin := point + guide * 24.
		_pointer(pin, guide, tone)


func _release(f: MailFlight, dist: float) -> Vector2:
	# Velocity is decremented before each movement tick. Sum the full steps
	# and the fraction of the last one, up to the crossing or a complete stop.
	var accel := 1.96 if f.brake else 1.53
	var speed := f.velocity.length()
	var steps := minf(60. * dist / f.speed, speed / accel)
	var n := floorf(steps)
	var travel := n * (speed - accel * .5 * (n + 1.))
	travel += (steps - n) * maxf(0., speed - accel * (n + 1.))
	return f.velocity.normalized() * travel / 60.


func _pointer(pin: Vector2, guide: Vector2, tone: Color) -> void:
	var head := pin + guide * 16.
	if guide.is_zero_approx():
		return
	var a := head - guide.rotated(.57) * 8.
	var b := head - guide.rotated(-.57) * 8.
	var path := PackedVector2Array([pin, head, a, head, b])
	draw_polyline(path, g.INK, 5., true)
	draw_polyline(path, tone, 2.4, true)


func _limits(f: MailFlight) -> void:
	if f.index >= MailChart.STOPS.size():
		return
	var limits := MailChart.rails(f.index, f.p)
	var left := f.p.x - limits.position.x < 7.
	var right := limits.end.x - f.p.x < 7.
	if left or right:
		var at := Vector2(54. if left else size.x - 135., size.y * .46)
		_pointer(at, Vector2.RIGHT if left else Vector2.LEFT, g.OJ)
	var low := f.p.y - limits.position.y < 4.
	var high := limits.end.y - f.p.y < 4.
	if low or high:
		var pos := Vector2(size.x * .5, size.y - 52. if low else 52.)
		_pointer(pos, Vector2.UP if low else Vector2.DOWN, g.OJ)


func _hint(f: MailFlight) -> void:
	var copy := ""
	var tone := g.WHITE
	if f.tick < 122:
		copy = _tips[&"MAIL__INTRO"]
	elif f.tick < 219:
		copy = tr(&"MAIL__AIM")
	elif f.tick < 321:
		copy = _tips[&"MAIL__THRUST"]
	elif f.tick < 446:
		copy = tr(&"MAIL__ALT")
	elif f.tick < 598:
		copy = _tips[&"MAIL__BRAKE"]
	elif f.tick < 738:
		copy = tr(&"MAIL__CENTER")
	if f.index == MailChart.STOPS.size() - 1:
		copy = tr(&"MAIL__LAST")
		tone = g.JADE
	elif f.DEADLINE - f.tick < (-MailChart.STOPS[-1].z + f.p.z) * 60. / f.CRUISE + 79.:
		copy = _tips[&"MAIL__PRESS"]
		tone = g.OJ
	elif f.hull == 1:
		copy = tr(&"MAIL__CRITICAL")
		tone = g.SALMON
	elif f.hurt > 0:
		copy = _tips[&"MAIL__BRAKE"]
	if copy.is_empty():
		if coach_enabled:
			_coach.draw(g, f)
		return
	var w := g.type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 38.
	var p := Vector2(31., size.y - 146.)
	g.bar(p, w, 33., g.DARK)
	g.bar(p, 5., 33., tone)
	g.text(copy, p + Vector2(w * .5, 22.), 16, tone, false)


func _receipt(f: MailFlight) -> void:
	if f.flash < 4:
		return
	var label := tr(&"MAIL__ACK")
	var tone := g.WHITE
	match f.grade:
		&"center":
			label = tr(&"MAIL__BULL")
		&"gold":
			label = tr(&"MAIL__GOLD")
			tone = g.OJ
		&"repair":
			label = tr(&"MAIL__REPAIR")
			tone = g.JADE
		&"edge":
			label = tr(&"MAIL__DAMAGE")
			tone = g.SALMON
		&"miss":
			label = tr(&"MAIL__MISSING")
			tone = g.SALMON
	var rise := smoothstep(42., 54., f.flash) * 8.
	var p := Vector2(size.x * .326, 65. + rise)
	g.text(label, p, 22, tone)
	if f.chain > 1:
		g.text(Loc.t(&"MAIL__RUN", {"n": f.chain}), p + Vector2.DOWN * 25., 17, g.JADE)
