class_name MailCoach
extends RefCounted
## An input hint and a timing strip for the optional score stunt. Never
## obscure an urgent course hint or the central aiming triangle.

var _pad: bool
var _roll: String
var _tap: String


func draw(panel: MailGauges, f: MailFlight) -> void:
	var spin := f.roll
	if _roll.is_empty() or _pad != InputDevice.shared().pad:
		_pad = InputDevice.shared().pad
		_roll = ActionLabels.with_keys(tr(&"MAIL__TRICK"), _pad)
		_tap = ActionLabels.with_keys(tr(&"MAIL__SPIN"), _pad)
	if spin.receipt > 0 and f.hurt == 0:
		var copy := tr(&"MAIL__WRONG")
		if spin.won:
			copy = Loc.t(&"MAIL__SWEET", {"n": spin.BONUS})
		_banner(panel, copy, panel.JADE if spin.won else panel.WHITE)
		return
	if spin.denied > 0:
		_banner(panel, tr(&"MAIL__EMPTY"), panel.OJ)
		return
	if f.tick < 738 or f.index == spin.gate or f.energy < spin.COST or spin.age < spin.DURATION:
		return
	var ticks := arrival(f)
	if ticks > 91. or ticks < spin.OPEN + 1:
		return
	var hot := spin.timed(ticks)
	var tone := panel.JADE if hot else panel.WHITE
	_banner(panel, _tap if hot else _roll, tone)
	var start := Vector2(23., panel.panel.size.y - 119.)
	var width := 238. / 91.
	panel.bar(start, 238., 6., panel.INK)
	panel.bar(
		start + Vector2.RIGHT * width * (90. - spin.CLOSE),
		width * (spin.CLOSE - spin.OPEN),
		6.,
		panel.JADE
	)
	panel.bar(
		start + Vector2.RIGHT * width * (91. - ticks) - Vector2.DOWN * 3., 4., 12., panel.WHITE
	)


## Hold the current throttle through the crossing. Include the charge spent
## launching this roll and any remaining time in the express slipstream.
func arrival(f: MailFlight) -> int:
	var pos := f.p
	var target := MailChart.target(f.index).z
	if pos.z - target > f.BURN * 1.52:
		return 92
	var speed := f.speed
	var charge := f.energy - f.roll.COST
	for t: int in range(1, 92):
		var burn := not f.brake and (f.heat > t or (f.throttle_held and charge > f.IGNITION))
		if burn and f.heat <= t:
			charge -= f.DRAIN
		speed = f.next_speed(speed, burn, t)
		pos += Vector3.FORWARD * speed / 60.
		if pos.z <= target:
			return t
	return 92


func _banner(g: MailGauges, copy: String, tone: Color) -> void:
	var p := Vector2(31., g.panel.size.y - 151.)
	var width := maxf(240., g.type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24.)
	g.bar(p, width, 38., g.DARK)
	g.bar(p, 5., 34., tone)
	g.text(copy, p + Vector2(width * .5, 22.), 15, tone, false)
