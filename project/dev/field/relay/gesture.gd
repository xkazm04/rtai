class_name RelayGesture02
extends RefCounted
## A rigid tool with sprung support and a slower free hand. The next command
## is never blocked by a previous pose returning to neutral.

var support := Transform3D.IDENTITY
var feedback: float
var released: float
var open: float
var squeeze: float
var sight: float
var pull: float
var arc: float
var turn_reel: float
var seat: float
var winding: float
var slide: float
var burst: float
var lock: float
var flex: float
var spool: float
var stagger: float
var dock: Vector2
var _fire_tick := -100
var _pull := Spring.new()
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
	if d.cooldown == RelayRun02.PULSE:
		_impulse(d)
	if d.rewind.success_tick == d.tick:
		_tilt.rate.z -= .083
		_port.rate.x += .193
	_actuate(d, calm)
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
	_reel(d, calm)


func _reel(d: RelayRun02, calm: bool) -> void:
	# The ordinary rewind has time for one full turn. A successful shortcut
	# compresses only the remaining animation. The next pulse is never gated.
	if d.vent > 0:
		winding = 1. - d.vent / float(RelayRun02.VENT)
	elif winding > .0:
		# The feed motor has finished. The hand still needs to catch the
		# loose reel. Leave roughly twelve frames for that motion.
		winding = minf(1., winding + .048)
		if winding >= 1.:
			winding = 0.
	var t := winding
	var flight := clampf((t - .233) / .47, .0, 1.)
	arc = maxf(.0, sin(PI * flight))
	turn_reel = TAU * smoothstep(.0, 1., flight)
	pull = smoothstep(.037, .239, t) * (1. - smoothstep(.733, .924, t))
	seat = sin(PI * clampf((t - .744) / .23, .0, 1.))
	var spread := smoothstep(.186, .317, t) * (1. - smoothstep(.599, .731, t))
	open = spread if t > 0. else stagger * .447
	if calm:
		pull *= .56
		arc *= .37
		open *= .47
		turn_reel = 0.
		seat *= .24
		slide *= .48


func _actuate(d: RelayRun02, calm: bool) -> void:
	var age := d.tick - _fire_tick
	var held := d.focus != null and d.vent == 0
	var weight := 1. - smoothstep(3., 11., age)
	var contact := 1. - smoothstep(4., 17., age) if d.struck else .0
	var target := Vector3(weight, .74 if held else .0, contact)
	var stage := _pull.step(target, .32, .49)
	squeeze = clampf(stage.x, 0., 1.24)
	sight = clampf(stage.y, 0., 1.)
	lock = clampf(stage.z, 0., 1.)
	slide = sin(minf(age / 9., 1.) * PI) * weight
	burst = move_toward(burst, .0, .033)
	if calm:
		sight *= .31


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
	if d.tick - _fire_tick <= RelayRun02.PULSE + 1:
		burst = minf(1., burst + .71)
	_fire_tick = d.tick
	var gain := 1.34 if d.rewind.amplified or d.moved else 1.
	gain *= 1. + .17 * burst
	var side := 1. if d.pulses % 2 else -.86
	_tray.rate += Vector3(.006 * side, .018, .054) * gain
	_tilt.rate += Vector3(.064, -.021, .067 * side) * gain
	_port.rate.y -= .066 * gain
	feedback = 1.68 * gain


func _pose(d: RelayRun02, cycle: float, gate: float, calm: bool) -> void:
	var sway := .014 * cycle - .0027 * d.slide - _turn.x * .53
	var lift := .008 * (cycle * cycle * 2. - 1.) - _turn.y * .52 - d.rise * .003
	var lead := .012 * (4.85 - d.speed)
	var tension := d.link.progress / float(RelayRetrieval02.TICKS)
	var goal := Vector3(sway, lift - gate * .031, .016 * tension + lead)
	goal += Vector3(-.016, .009, -.019) * sight
	goal += Vector3(-.018, -.028, .004) * gate
	if d.link.drawing:
		goal += Vector3(.006 * sin(d.tick * 1.41), .004 * cos(d.tick * .84), -.014)
	var tilt := Vector3(-lift * .82, -sway * 1.36, gate * .371 + cycle * .024 - d.slide * .0057)
	var pos := _tray.step(goal, .132, .634)
	var angles := _tilt.step(tilt, .112, .591)
	if calm:
		pos *= .12
		angles *= .15
		flex *= .35
		released *= .6
	support = Transform3D(Basis.from_euler(angles), pos)
