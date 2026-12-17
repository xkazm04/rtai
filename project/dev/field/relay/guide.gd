class_name RelayGuide02
extends RelayDashboard02
## Short prompts occupy the space above the integrity bar. The timing cue stays near
## the sight even when the real barrier has dipped out of view during a high tag.

var receipt := RelayReceipt02.new()
var _pad: bool
var _tips: Dictionary[StringName,String] = {}


func _draw() -> void:
	super._draw()
	if _tips.is_empty() or InputDevice.shared().pad != _pad:
		_bind_tips()
	_approach()
	_feedback()
	_hint()
	_brackets()
	_rewind()
	receipt.show(self, bold, state.tick, PlayerSettings.shared().reduced_motion)


func _bind_tips() -> void:
	_pad = InputDevice.shared().pad
	for key: StringName in [
		&"RELAY__INTRO",
		&"RELAY__FREE",
		&"RELAY__LEAP",
		&"RELAY__DODGE",
		&"RELAY__JUMP",
		&"RELAY__LEFT",
		&"RELAY__RIGHT",
		&"RELAY__BOOST",
		&"RELAY__SHIELD",
		&"RELAY__PANEL",
		&"RELAY__OPEN",
		&"RELAY__RECENTER",
		&"RELAY__SYNC",
		&"RELAY__NOW",
		&"RELAY__TETHER",
		&"RELAY__FINAL"
	]:
		_tips[key] = ActionLabels.with_keys(tr(key), _pad)
	if _pad:
		_tips[&"RELAY__LEFT"] = tr(&"RELAY__PAD_LEFT")
		_tips[&"RELAY__RIGHT"] = tr(&"RELAY__PAD_RIGHT")


func _hint() -> void:
	var copy := ""
	var tone := WHITE
	if tether:
		copy = _tips[&"RELAY__TETHER"]
	elif state.tick < 153:
		copy = _tips[&"RELAY__INTRO"]
	elif state.tick < 231:
		copy = _tips[&"RELAY__FREE"]
	elif state.meters < 28.:
		copy = _tips[&"RELAY__LEAP"]
	elif state.meters < 39.:
		copy = _tips[&"RELAY__DODGE"]
	elif state.meters < 46.:
		copy = _tips[&"RELAY__BOOST"]
	elif state.meters < 56.:
		copy = _tips[&"RELAY__PANEL"]
	elif state.meters < 66.:
		copy = _tips[&"RELAY__SHIELD"]
	elif state.meters > 308.:
		var need := RelayRoute02.NEED - tags
		if need > 0:
			copy = Loc.t(&"RELAY__GATHER", {"n": need})
			tone = GOLD
		else:
			copy = _tips[&"RELAY__FINAL"]
	if (
		state.panel
		and state.cells >= RelayRun02.LIFT
		and 48. < state.meters
		and state.meters < 308.
	):
		copy = _tips[&"RELAY__PANEL"]
		tone = CELL
	if absf(state.aim.x) > .91 or absf(state.aim.y) > .62:
		copy = _tips[&"RELAY__RECENTER"]
	if state.vent > 0:
		copy = tr(&"RELAY__FADE")
		tone = ALERT
	_render_hint(copy, tone)


func _render_hint(copy: String, tone: Color) -> void:
	if not copy.is_empty():
		var lift := (1. - smoothstep(1.33, 1.59, size.x / maxf(1., size.y))) * 97.
		var p := Vector2(32., size.y - 162. - lift)
		var w := bold.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 35.
		_strip(p, w, 31., WASH)
		_strip(p, 5., 31., tone)
		_label(copy, p + Vector2(w * .5, 21.), 16, tone)


func _approach() -> void:
	var gate := state.course.closest_gate()
	if not gate or not gate.collides(state.eye.x, state.jump):
		return
	var t := (gate.marker - state.meters) / state.speed
	if t > 1.3:
		return
	var jump := gate.side == 0.
	var key := &"RELAY__LEFT" if gate.side > 0. else &"RELAY__RIGHT"
	var prompt := _tips[&"RELAY__JUMP"] if jump else _tips[key]
	if jump and t > .78:
		prompt = tr(&"RELAY__HOP")
	var hot := jump and t < .72
	var color := CELL if hot else GOLD
	var center := size * .5 + Vector2.DOWN * 98.
	var width := bold.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 32.
	var p := center - Vector2(width * .5, 18.)
	_strip(p, width, 32., WASH)
	_strip(p + Vector2(-6, 32), width, 4., EMPTY)
	_strip(p + Vector2(-6, 32), width * (1. - t / 1.3) + 1., 4., color)
	_label(prompt, center + Vector2.DOWN * 4., 18, color)


func _feedback() -> void:
	if chain > 1 and state.chain_age > 48:
		var chain_text := Loc.t(&"RELAY__CHAIN", {"n": chain})
		var w := bold.get_string_size(chain_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24.
		var end := Vector2(size.x * .5 - w * .5, 68.)
		_strip(end, w, 28., WASH)
		_strip(end + Vector2(-5.6, 28), w * (state.chain_age - 48) / 150., 3., CELL)
		_label(chain_text, end + Vector2(w * .5, 19.), 15, CELL)
	var age := RelayRun02.PULSE - state.cooldown
	if (
		state.struck
		and state.struck.kind == &"boost"
		and age >= RelayCurrent02.CONTACT
		and age < RelayRun02.PULSE
	):
		var p := size * .5 - Vector2(0, 68 + age)
		_strip(p - Vector2(69, 19), 144, 27., WASH)
		var copy := tr(&"RELAY__COOL")
		if state.restored > 0:
			copy = Loc.t(&"RELAY__FIXED", {"n": state.restored})
		_label(copy, p, 16, CELL)


func _brackets() -> void:
	if (
		state.panel
		and not state.panel.passed
		and not state.focus
		and state.cells >= RelayRun02.LIFT
	):
		var center := size * .5 + Vector2.UP * 65.
		_strip(center - Vector2(62, 21), 128, 28, WASH)
		_label(_tips[&"RELAY__OPEN"], center, 16, CELL)
	var target := state.focus
	if not target or target.layers < 1 or target.kind == &"post":
		return
	var p := size * .5 + Vector2.DOWN * 46.
	if target.kind == &"boost":
		draw_line(p - Vector2(7, 0), p + Vector2(7, 0), CELL, 4., true)
		draw_line(p - Vector2(0, 7), p + Vector2(0, 7), CELL, 4., true)
		return
	for i: int in target.layers:
		var c := p + Vector2((i - (target.layers - 1) * .5) * 12., 0)
		draw_circle(c, 5., INK, true, -1., true)
		draw_circle(c, 3., GOLD, true, -1., true)


func _rewind() -> void:
	var bank := state.rewind
	if bank.armed or (bank.success_tick >= 0 and state.tick - bank.success_tick < 36):
		var at := size - Vector2(96, 187)
		_strip(at - Vector2(71, 18), 146, 26., WASH)
		_label(tr(&"RELAY__POWER"), at, 15, GOLD)
	if state.vent <= 0 or bank.locked:
		return
	var prompt := _tips[&"RELAY__NOW"] if bank.aligned(state.vent) else _tips[&"RELAY__SYNC"]
	var mid := Vector2(size.x * .5, size.y * .5 - 125.)
	var start := mid - Vector2(123, 0)
	var unit := 246. / RelayRun02.VENT
	var pad := int(bank.START - bank.END)
	_strip(mid - Vector2(130., 29), 270., 46., WASH)
	_label(prompt, mid + Vector2.UP * 8., 16, CELL if bank.aligned(state.vent) else WHITE)
	_strip(start, 246., 9., EMPTY)
	_strip(start + Vector2.RIGHT * unit * (RelayRun02.VENT - bank.START), pad * unit, 9., CELL)
	var point := start + Vector2.RIGHT * unit * (RelayRun02.VENT - state.vent)
	draw_line(point - Vector2.DOWN * 4., point + Vector2.DOWN * 12., INK, 5.)
	draw_line(point - Vector2.DOWN * 4., point + Vector2.DOWN * 12., WHITE, 3.)
