class_name SilentWatch06
extends RefCounted
## One shared alarm. Breaking contact in time clears it, but a third report
## closes the docks. A sound can redirect a porter without revealing the runner.
const HIDE_TICKS: int = 63
const CHIME_RANGE: float = 14.2
const AUDIBLE: float = 9.4
const COOLDOWN: int = 369

var dispatch := SilentDispatch06.new()
var guards: Array[SilentWarden06] = []
var peak: float = 0.
var danger: int = 0
var reports: int = 0
var lost: bool = false
var onsets: int = 0
var escapes: int = 0
var steps: int = 0
var calls: int = 0
var shouts: int = 0
var disabled: int = 0
var echo := Vector2.ZERO
var echo_age: int = 0
var charge: int = 0
var caught: bool = false
var visible: bool = false
var hidden_for: int = 0
var relief: int = 0
var _foot: int = 0
var _prev: bool = false


func prepare(roof: SilentDeck06) -> void:
	guards.clear()
	dispatch.reset()
	peak = 0.
	danger = 0
	disabled = 0
	echo_age = 0
	visible = false
	_prev = false
	hidden_for = 0
	relief = 0
	_foot = 0
	for i: int in roof.patrols.size():
		guards.append(SilentWarden06.new(roof.patrols[i], i))


func divert(roof: SilentDeck06, point: Vector2, reach: float = 9.4, only: int = -1) -> void:
	echo = point
	echo_age = 102
	var orbit: int = 0
	for i: int in guards.size():
		if only != -1 and only != i:
			continue
		var actor: SilentWarden06 = guards[i]
		if actor.scrapped or point.distance_to(actor.at) > reach:
			continue
		var goal: Vector2 = point
		if orbit > 0:
			# Check the approaches rather than crowding one point.
			for turn: int in 6:
				var spread: Vector2 = Vector2.from_angle(orbit * 2.83 + turn * 1.04)
				var choice := point + spread * 1.384
				if roof.accessible(choice):
					goal = choice
					break
		if actor.listen(roof, goal, true):
			orbit += 1
			calls += 1


func throw_beacon(roof: SilentDeck06, at: Vector2, aim: Vector2) -> bool:
	if charge > 0:
		return false
	var p: Vector2 = aim
	if not p.is_finite():
		p = suggest(roof, at)
	if not roof.accessible(p) or p.distance_to(at) > CHIME_RANGE:
		return false
	divert(roof, p, AUDIBLE, dispatch.choose(guards, p, AUDIBLE))
	shouts += 1
	charge = COOLDOWN
	return true


func advance(roof: SilentDeck06, m: SilentMotion06, patrol: bool = true) -> void:
	steps += 1
	echo_age = maxi(0, echo_age - 1)
	charge = maxi(0, charge - 1)
	disabled = maxi(0, disabled - 1)
	_foot = maxi(0, _foot - 1)
	var heard: bool = m.loud and _foot == 0
	if heard:
		_foot = 48
	visible = false
	peak = 0.
	for g: SilentWarden06 in guards:
		if g.scrapped:
			continue
		if heard and g.at.distance_to(m.at) < 5.92:
			@warning_ignore("return_value_discarded")
			g.listen(roof, m.at)
		g.advance(roof, m.at, disabled > 0, patrol)
		visible = visible or g.sees
		peak = maxf(peak, g.certainty)
		if g.sees and g.at.distance_to(m.at) < .834:
			caught = true
	if disabled == 0:
		dispatch.observe(roof, guards, m.at)
	if visible and not _prev:
		onsets += 1
	_prev = visible
	_alarm()


func _alarm() -> void:
	relief = 0 if visible else maxi(0, relief - 1)
	if caught:
		lost = true
	elif danger == 0 and peak >= 1.:
		reports += 1
		danger = 162
		hidden_for = 0
		lost = reports >= 3
	elif danger > 0:
		if visible:
			hidden_for = 0
			danger -= 1
			lost = danger <= 0
		else:
			hidden_for += 1
			if hidden_for >= HIDE_TICKS:
				relief = 99
				danger = 0
				escapes += 1


func suggest(roof: SilentDeck06, source: Vector2) -> Vector2:
	var chosen: SilentWarden06 = guards[0]
	for g: SilentWarden06 in guards:
		if g.scrapped:
			continue
		if chosen.scrapped or g.at.distance_to(source) < chosen.at.distance_to(source):
			chosen = g
	var dir: Vector2 = source.direction_to(chosen.at)
	for i: int in 10:
		var p: Vector2 = chosen.at + dir.rotated(i * 2.351) * 5.38
		if p.distance_to(source) < CHIME_RANGE and roof.accessible(p):
			return p
	return chosen.at


func report() -> Dictionary:
	return {
		"reports": reports,
		"escapes": escapes,
		"beacons": shouts,
		"investigations": calls,
		"calls": dispatch.relays,
		"repeat_lures": dispatch.repeats
	}


## Only fields which can affect a stationary runner over the next patrol.
## Pending echoes, statistics and old decoys cannot fire another chime.
func projection() -> SilentWatch06:
	var lens := SilentWatch06.new()
	lens.danger = danger
	lens.reports = reports
	lens.peak = peak
	lens.disabled = disabled
	lens.hidden_for = hidden_for
	lens.visible = visible
	lens.dispatch.shared_for = dispatch.shared_for
	for unit: SilentWarden06 in guards:
		lens.guards.append(unit.projection())
	return lens
