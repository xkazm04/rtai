class_name RelayGesture02
extends RefCounted
## A rigid tool with sprung support and a slower free hand. The next command
## is never blocked by a previous pose returning to neutral.

var support := Transform3D.IDENTITY
var feedback: float
var released: float
var flex: float
var spool: float
var stagger: float
var dock: Vector2
var _turn: Vector2
var _port := Spring.new()
var _tray := Spring.new()
var _tilt := Spring.new()
var _last := -1


class Spring:
	extends RefCounted
	var value: Vector3
	var rate: Vector3

	func step(goal: Vector3, stiffness: float, damping: float) -> Vector3:
		rate = rate * damping + (goal - value) * stiffness
		value += rate
		return value


func advance(d: RelayRun02, turn: Vector2, calm: bool, hurt_enabled: bool) -> void:
	if _last == d.tick:
		return
	_last = d.tick
	_turn = _turn.lerp(turn.limit_length(.087), .28)
	var phase := d.meters * 2.581
	var cycle := sin(phase) * (1. - smoothstep(.0, .32, d.jump))
	var gate := sin(d.vent * PI / RelayRun02.VENT)
	var snap := d.rewind.success_tick == d.tick
	var firing := d.cooldown == RelayRun02.PULSE
	if firing:
		_impulse(d)
	if snap:
		_tilt.rate.z -= .083
		_port.rate.x += .193
	_stumble(d, hurt_enabled and not calm)
	if d.landing == 10:
		_tray.rate.y -= .023
		_tilt.rate.x -= .033
	@warning_ignore("return_value_discarded")
	_port.step(Vector3(gate, gate * .37 + (.062 if d.link.drawing else .0), 0), .159, .57)
	released = clampf(_port.value.x, .0, 1.08)
	spool = fposmod(spool + feedback * .24 + gate * .27 + .018, TAU)
	flex = _port.value.y + d.slide * .006
	feedback = clampf(feedback * .71, .0, 1.45)
	_pose(d, cycle, gate, calm)
	_offer(d.link, calm)


func _offer(link: RelayRetrieval02, calm: bool) -> void:
	if not link.live:
		dock = Vector2.ZERO
		return
	var t := link.progress / float(RelayRetrieval02.TICKS)
	var reach := smoothstep(.081, .67, t)
	var spread := .93 - .641 * smoothstep(.73, .94, t)
	if not link.drawing:
		reach *= .591
	if calm:
		reach *= .59
	dock = dock.lerp(Vector2(reach, spread), .318)


func _stumble(d: RelayRun02, enabled: bool) -> void:
	stagger = 0.
	if not enabled or d.hurt <= 0:
		return
	var t := 36 - d.hurt
	stagger = (1. - smoothstep(0., 25., t)) * (.68 + .32 * cos(t * .388))
	var side := 1. if d.bumps % 2 == 0 else -1.
	if t == 0:
		_tilt.rate += Vector3(-.037, -.045 * side, .129 * side)
		_tray.rate += Vector3(.021 * side, -.043, .029)
		_port.rate += Vector3(.46, .049, .0)
	elif t == 5:
		_tilt.rate += Vector3(.034, .021 * side, -.089 * side)
		_tray.rate.y += .027


func _impulse(d: RelayRun02) -> void:
	var gain := 1.48 if d.rewind.amplified or d.moved else 1.
	var side := 1. if d.pulses % 2 else -.86
	_tray.rate += Vector3(.004 * side, .009, .021) * gain
	_tilt.rate += Vector3(.048, -.021, .034 * side) * gain
	_port.rate.y -= .066 * gain
	feedback = 1.68 * gain


func _pose(d: RelayRun02, cycle: float, gate: float, calm: bool) -> void:
	var sway := .014 * cycle - .0027 * d.slide - _turn.x * .53
	var lift := .008 * (cycle * cycle * 2. - 1.) - _turn.y * .52 - d.rise * .003
	var lead := .012 * (4.85 - d.speed)
	var tension := d.link.progress / float(RelayRetrieval02.TICKS)
	var goal := Vector3(sway, lift - gate * .043, .016 * tension + lead)
	if d.link.drawing:
		goal += Vector3(.006 * sin(d.tick * 1.41), .004 * cos(d.tick * .84), -.014)
	var tilt := Vector3(-lift * .82, -sway * 1.36, gate * .291 + cycle * .024 - d.slide * .0057)
	var pos := _tray.step(goal, .132, .634)
	var angles := _tilt.step(tilt, .112, .591)
	if calm:
		pos *= .12
		angles *= .15
		flex *= .35
		released *= .6
	support = Transform3D(Basis.from_euler(angles), pos)
